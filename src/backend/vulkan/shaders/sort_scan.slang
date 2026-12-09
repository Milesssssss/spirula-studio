// Device sort / scan / stream-compaction kernels behind
// backend/common/SortScan.h (Vulkan backend). See the design notes in
// src/backend/vulkan/README.md.
//
// Radix sort: classic 3-phase LSD — per-partition histogram, spine
// (per-digit exclusive scan across partitions + cross-digit base scan),
// rank-and-scatter — 8 bits per pass with begin_bit/end_bit masking, stable,
// 32-bit or 64-bit keys (keys are compared UNSIGNED within the masked bit
// range; every call site sorts non-negative keys). No device-scope atomics:
// per-digit totals fall out of the spine scans.
//
// Subgroup-size handling: ballot-based ranking uses uint4 masks (lanes up to
// 128) and never assumes a width; the host asserts subgroup size >= 8 so the
// per-subgroup scratch bound (MAX_NSG) holds.

#include "int64_compat.slang"
#include "int8_compat.slang"

// ---------------------------------------------------------------------------
// shared configuration (host mirrors: backend/vulkan/SortScanVulkan.cpp)
// ---------------------------------------------------------------------------

#define SORT_WG 256         // threads per sort workgroup (== RADIX)
#define SORT_ELEMS 4        // keys per thread
#define SORT_PART 1024      // SORT_WG * SORT_ELEMS
#define RADIX 256

#define SCAN_WG 256         // threads per scan workgroup
#define SCAN_ELEMS 8        // elements per thread
#define SCAN_BLOCK 2048     // SCAN_WG * SCAN_ELEMS

// ---------------------------------------------------------------------------
// subgroup ballot helpers (uint4 masks, subgroup width <= 128)
// ---------------------------------------------------------------------------

uint popcount4(uint4 v) {
    return countbits(v.x) + countbits(v.y) + countbits(v.z) + countbits(v.w);
}

// Bits [0, lane) set.
uint4 lane_lt_mask(uint lane) {
    uint word = lane >> 5;
    uint bit = lane & 31;
    uint4 m = uint4(0);
    [ForceUnroll]
    for (uint w = 0; w < 4; w++) {
        if (w < word) m[w] = 0xffffffffu;
        else if (w == word) m[w] = (bit == 0) ? 0u : (0xffffffffu >> (32 - bit));
    }
    return m;
}

uint lsb4(uint4 m) {
    if (m.x != 0) return firstbitlow(m.x);
    if (m.y != 0) return 32 + firstbitlow(m.y);
    if (m.z != 0) return 64 + firstbitlow(m.z);
    if (m.w != 0) return 96 + firstbitlow(m.w);
    return 0xffffffffu;
}

// Mask of active lanes whose `digit` equals this lane's, restricted to
// `valid` lanes. All lanes must call this (uniform control flow).
uint4 match_digit(uint digit, bool valid) {
    uint4 mask = WaveActiveBallot(valid);
    [ForceUnroll]
    for (uint b = 0; b < 8; b++) {
        bool bit = ((digit >> b) & 1u) != 0;
        uint4 bal = WaveActiveBallot(bit);
        mask &= bit ? bal : ~bal;
    }
    return mask;
}

// ---------------------------------------------------------------------------
// radix sort: histogram
// ---------------------------------------------------------------------------

struct HistParams {
    uint32_t* keys;      // u32 or u64 elements depending on entry (cast)
    uint32_t* part_hist; // [RADIX][num_parts], digit-major
    uint32_t n;
    uint32_t shift;
    uint32_t digit_mask;
    uint32_t num_parts;
    uint32_t parts_per_row;  // grid fold: part = wg.y * parts_per_row + wg.x
};

groupshared uint _hist_local[RADIX];

// KEY_LOAD(params, idx) yields the uint digit source.
#define DEF_HIST(NAME, KTYPE)                                              \
[shader("compute")]                                                        \
[numthreads(SORT_WG, 1, 1)]                                                \
void NAME(uint3 wg: SV_GroupID, uint tid: SV_GroupThreadID,                \
          uniform HistParams p) {                                          \
    uint part = wg.y * p.parts_per_row + wg.x;                             \
    if (part >= p.num_parts) return;                                       \
    for (uint i = tid; i < RADIX; i += SORT_WG) _hist_local[i] = 0;        \
    GroupMemoryBarrierWithGroupSync();                                     \
    KTYPE* keys = (KTYPE*)p.keys;                                          \
    gindex_t base = gindex_t(part) * SORT_PART;                            \
    for (uint e = 0; e < SORT_ELEMS; e++) {                                \
        gindex_t idx = base + e * SORT_WG + tid;                           \
        if (idx < gindex_t(p.n)) {                                         \
            uint d = u64key_digit(elem_at(keys, idx)[0], p.shift,          \
                                  p.digit_mask);                           \
            InterlockedAdd(_hist_local[d], 1u);                            \
        }                                                                  \
    }                                                                      \
    GroupMemoryBarrierWithGroupSync();                                     \
    for (uint d = tid; d < RADIX; d += SORT_WG)                            \
        p.part_hist[d * p.num_parts + part] = _hist_local[d];              \
}

DEF_HIST(sort_hist_u32, uint32_t)
DEF_HIST(sort_hist_u64, u64key_t)

// ---------------------------------------------------------------------------
// radix sort: spine
// ---------------------------------------------------------------------------

struct SpineLocalParams {
    uint32_t* part_hist;   // in: counts; out: per-digit exclusive prefixes
    uint32_t* digit_total; // [RADIX] out
    uint32_t num_parts;
};

groupshared uint _spinel_wtmp[33];

// One workgroup per digit: exclusive scan of part_hist[d][*] in place,
// total to digit_total[d].
[shader("compute")]
[numthreads(SORT_WG, 1, 1)]
void sort_spine_local(uint3 wg: SV_GroupID, uint tid: SV_GroupThreadID,
                      uniform SpineLocalParams p) {
    uint d = wg.x;
    uint running = 0;
    uint wsize = WaveGetLaneCount();
    uint nwaves = SORT_WG / wsize;
    uint wave = tid / wsize;
    uint lane = tid % wsize;
    for (uint chunk = 0; chunk < p.num_parts; chunk += SORT_WG) {
        uint idx = chunk + tid;
        uint v = idx < p.num_parts ? p.part_hist[d * p.num_parts + idx] : 0u;
        uint w_excl = WavePrefixSum(v);
        if (lane == wsize - 1u) _spinel_wtmp[wave] = w_excl + v;
        GroupMemoryBarrierWithGroupSync();
        if (nwaves <= wsize) {
            if (wave == 0u) {
                uint x = lane < nwaves ? _spinel_wtmp[lane] : 0u;
                uint pr = WavePrefixSum(x);
                if (lane < nwaves) _spinel_wtmp[lane] = pr;
                if (lane == nwaves - 1u) _spinel_wtmp[32] = pr + x;
            }
        } else if (tid == 0u) {
            uint s = 0u;
            for (uint w = 0u; w < nwaves; w++) {
                uint x = _spinel_wtmp[w];
                _spinel_wtmp[w] = s;
                s += x;
            }
            _spinel_wtmp[32] = s;
        }
        GroupMemoryBarrierWithGroupSync();
        if (idx < p.num_parts)
            p.part_hist[d * p.num_parts + idx] = running + _spinel_wtmp[wave] + w_excl;
        running += _spinel_wtmp[32];
        GroupMemoryBarrierWithGroupSync();
    }
    if (tid == 0) p.digit_total[d] = running;
}

struct SpineGlobalParams {
    uint32_t* digit_total;  // [RADIX] in
    uint32_t* global_base;  // [RADIX] out (exclusive scan)
};

groupshared uint _spineg_wtmp[33];

// Single workgroup: exclusive scan of the 256 digit totals.
[shader("compute")]
[numthreads(RADIX, 1, 1)]
void sort_spine_global(uint tid: SV_GroupThreadID,
                       uniform SpineGlobalParams p) {
    uint v = p.digit_total[tid];
    uint wsize = WaveGetLaneCount();
    uint nwaves = RADIX / wsize;
    uint wave = tid / wsize;
    uint lane = tid % wsize;
    uint w_excl = WavePrefixSum(v);
    if (lane == wsize - 1u) _spineg_wtmp[wave] = w_excl + v;
    GroupMemoryBarrierWithGroupSync();
    if (nwaves <= wsize) {
        if (wave == 0u) {
            uint x = lane < nwaves ? _spineg_wtmp[lane] : 0u;
            uint pr = WavePrefixSum(x);
            if (lane < nwaves) _spineg_wtmp[lane] = pr;
        }
    } else if (tid == 0u) {
        uint s = 0u;
        for (uint w = 0u; w < nwaves; w++) {
            uint x = _spineg_wtmp[w];
            _spineg_wtmp[w] = s;
            s += x;
        }
    }
    GroupMemoryBarrierWithGroupSync();
    p.global_base[tid] = _spineg_wtmp[wave] + w_excl;
}

// ---------------------------------------------------------------------------
// radix sort: local SRAM sort + coalesced scatter (stable)
// ---------------------------------------------------------------------------

struct DownsweepParams {
    uint32_t* keys_in;   // cast to the entry's key type
    uint32_t* keys_out;
    uint32_t* vals_in;
    uint32_t* vals_out;
    uint32_t* part_offsets;  // [RADIX][num_parts] per-digit exclusive prefix
    uint32_t* global_base;   // [RADIX]
    uint32_t n;
    uint32_t shift;
    uint32_t digit_mask;
    uint32_t num_parts;
    uint32_t parts_per_row;
};

// Reused across phases (< 10.5 KB total -> 3 WGs/core on 32 KB GPUs):
// 1) per-subgroup histogram (8x256 u32, or 4x8-bit packed for subgroup < 32),
// 2) planar sorted keys (1024 u64 = 2048 u32), 3) sorted values (1024 u32).
groupshared uint _ds_buf[2 * SORT_PART];
groupshared uint _ds_cursor[RADIX];
groupshared uint _ds_delta[RADIX];
groupshared uint _ds_wtmp[33];

[ForceInline] void _ds_store_u32(uint s, uint32_t k) { _ds_buf[s] = k; }
[ForceInline] uint32_t _ds_load_u32(uint s) { return _ds_buf[s]; }
#ifndef SS_EMULATE_INT64
[ForceInline] void _ds_store_u64(uint s, u64key_t k) {
    _ds_buf[s] = uint(k);
    _ds_buf[SORT_PART + s] = uint(k >> 32);
}
[ForceInline] u64key_t _ds_load_u64(uint s) {
    return uint64_t(_ds_buf[s]) | (uint64_t(_ds_buf[SORT_PART + s]) << 32);
}
#else
[ForceInline] void _ds_store_u64(uint s, u64key_t k) {
    _ds_buf[s] = k.x;
    _ds_buf[SORT_PART + s] = k.y;
}
[ForceInline] u64key_t _ds_load_u64(uint s) {
    return uint2(_ds_buf[s], _ds_buf[SORT_PART + s]);
}
#endif

#define DEF_DOWNSWEEP(NAME, KTYPE, STORE_K, LOAD_K)                        \
[shader("compute")]                                                        \
[numthreads(SORT_WG, 1, 1)]                                                \
void NAME(uint3 wg: SV_GroupID, uint tid: SV_GroupThreadID,                \
          uniform DownsweepParams p) {                                     \
    uint part = wg.y * p.parts_per_row + wg.x;                             \
    if (part >= p.num_parts) return;                                       \
    KTYPE* keys_in = (KTYPE*)p.keys_in;                                    \
    KTYPE* keys_out = (KTYPE*)p.keys_out;                                  \
    uint wsize = WaveGetLaneCount();                                       \
    uint lane = WaveGetLaneIndex();                                        \
    uint sg = tid / wsize;                                                 \
    uint nsg = SORT_WG / wsize;                                            \
    uint4 lt = lane_lt_mask(lane);                                         \
    _ds_cursor[tid] = 0u;                                                  \
    for (uint i = tid; i < 2u * SORT_PART; i += SORT_WG) _ds_buf[i] = 0u;  \
    GroupMemoryBarrierWithGroupSync();                                     \
    gindex_t base = gindex_t(part) * SORT_PART;                            \
    KTYPE kreg[SORT_ELEMS];                                                \
    uint ranks[SORT_ELEMS];                                                \
    uint packed_d = 0u;                                                    \
    [ForceUnroll]                                                          \
    for (uint e = 0; e < SORT_ELEMS; e++) {                                \
        gindex_t idx = base + e * SORT_WG + tid;                           \
        bool valid = idx < gindex_t(p.n);                                  \
        KTYPE key = valid ? elem_at(keys_in, idx)[0] : KTYPE(0);           \
        kreg[e] = key;                                                     \
        uint d = valid ? u64key_digit(key, p.shift, p.digit_mask) : 0u;    \
        packed_d |= (d << (e * 8u));                                       \
        uint4 match = match_digit(d, valid);                               \
        uint rank_sg = popcount4(match & lt);                              \
        bool leader = valid && (lsb4(match) == lane);                      \
        uint cnt = popcount4(match);                                       \
        if (nsg <= 8u) {                                                   \
            if (leader) _ds_buf[sg * RADIX + d] = cnt;                     \
        } else if (leader) {                                               \
            InterlockedOr(_ds_buf[(sg >> 2) * RADIX + d],                  \
                          cnt << ((sg & 3u) * 8u));                        \
        }                                                                  \
        GroupMemoryBarrierWithGroupSync();                                 \
        uint r_e = 0u;                                                     \
        if (valid) {                                                       \
            uint prior_sg = 0u;                                            \
            if (nsg <= 8u) {                                               \
                for (uint s = 0u; s < sg; s++)                             \
                    prior_sg += _ds_buf[s * RADIX + d];                    \
            } else {                                                       \
                for (uint s = 0u; s < sg; s++)                             \
                    prior_sg += (_ds_buf[(s >> 2) * RADIX + d] >>          \
                                 ((s & 3u) * 8u)) & 0xffu;                 \
            }                                                              \
            r_e = _ds_cursor[d] + prior_sg + rank_sg;                      \
        }                                                                  \
        ranks[e] = r_e;                                                    \
        GroupMemoryBarrierWithGroupSync();                                 \
        uint total = 0u;                                                   \
        if (nsg <= 8u) {                                                   \
            for (uint s = 0u; s < nsg; s++) {                              \
                total += _ds_buf[s * RADIX + tid];                         \
                if (e + 1u < SORT_ELEMS) _ds_buf[s * RADIX + tid] = 0u;    \
            }                                                              \
        } else {                                                           \
            uint nw = (nsg + 3u) >> 2;                                     \
            for (uint w = 0u; w < nw; w++) {                               \
                uint word = _ds_buf[w * RADIX + tid];                      \
                if (e + 1u < SORT_ELEMS) _ds_buf[w * RADIX + tid] = 0u;    \
                total += (word & 0xffu) + ((word >> 8) & 0xffu) +          \
                         ((word >> 16) & 0xffu) + (word >> 24);            \
            }                                                              \
        }                                                                  \
        _ds_cursor[tid] += total;                                          \
        GroupMemoryBarrierWithGroupSync();                                 \
    }                                                                      \
    uint local_cnt = _ds_cursor[tid];                                      \
    uint w_excl = WavePrefixSum(local_cnt);                                \
    if (lane == wsize - 1u) _ds_wtmp[sg] = w_excl + local_cnt;             \
    GroupMemoryBarrierWithGroupSync();                                     \
    if (nsg <= wsize) {                                                    \
        if (sg == 0u) {                                                    \
            uint x = lane < nsg ? _ds_wtmp[lane] : 0u;                     \
            uint pr = WavePrefixSum(x);                                    \
            if (lane < nsg) _ds_wtmp[lane] = pr;                           \
            if (lane == nsg - 1u) _ds_wtmp[32] = pr + x;                   \
        }                                                                  \
    } else if (tid == 0u) {                                                \
        uint s = 0u;                                                       \
        for (uint w = 0u; w < nsg; w++) {                                  \
            uint x = _ds_wtmp[w];                                          \
            _ds_wtmp[w] = s;                                               \
            s += x;                                                        \
        }                                                                  \
        _ds_wtmp[32] = s;                                                  \
    }                                                                      \
    GroupMemoryBarrierWithGroupSync();                                     \
    uint local_base = _ds_wtmp[sg] + w_excl;                               \
    uint valid_total = _ds_wtmp[32];                                       \
    uint g_base = p.global_base[tid] +                                     \
                  p.part_offsets[tid * p.num_parts + part];                \
    _ds_cursor[tid] = local_base;                                          \
    _ds_delta[tid] = g_base - local_base;                                  \
    GroupMemoryBarrierWithGroupSync();                                     \
    [ForceUnroll]                                                          \
    for (uint e = 0; e < SORT_ELEMS; e++) {                                \
        gindex_t idx = base + e * SORT_WG + tid;                           \
        if (idx < gindex_t(p.n)) {                                         \
            uint d = (packed_d >> (e * 8u)) & 0xffu;                       \
            uint s = _ds_cursor[d] + ranks[e];                             \
            ranks[e] = s;                                                  \
            STORE_K(s, kreg[e]);                                           \
        }                                                                  \
    }                                                                      \
    GroupMemoryBarrierWithGroupSync();                                     \
    uint packed_sd = 0u;                                                   \
    [ForceUnroll]                                                          \
    for (uint e = 0; e < SORT_ELEMS; e++) {                                \
        uint s = e * SORT_WG + tid;                                        \
        if (s < valid_total) {                                             \
            KTYPE k = LOAD_K(s);                                           \
            uint d = u64key_digit(k, p.shift, p.digit_mask);               \
            packed_sd |= (d << (e * 8u));                                  \
            uint pos = _ds_delta[d] + s;                                   \
            elem_at(keys_out, gindex_t(pos))[0] = k;                       \
        }                                                                  \
    }                                                                      \
    GroupMemoryBarrierWithGroupSync();                                     \
    [ForceUnroll]                                                          \
    for (uint e = 0; e < SORT_ELEMS; e++) {                                \
        gindex_t idx = base + e * SORT_WG + tid;                           \
        if (idx < gindex_t(p.n))                                           \
            _ds_buf[ranks[e]] = elem_at(p.vals_in, idx)[0];                \
    }                                                                      \
    GroupMemoryBarrierWithGroupSync();                                     \
    [ForceUnroll]                                                          \
    for (uint e = 0; e < SORT_ELEMS; e++) {                                \
        uint s = e * SORT_WG + tid;                                        \
        if (s < valid_total) {                                             \
            uint d = (packed_sd >> (e * 8u)) & 0xffu;                      \
            uint pos = _ds_delta[d] + s;                                   \
            elem_at(p.vals_out, gindex_t(pos))[0] = _ds_buf[s];            \
        }                                                                  \
    }                                                                      \
}

DEF_DOWNSWEEP(sort_downsweep_u32, uint32_t, _ds_store_u32, _ds_load_u32)
DEF_DOWNSWEEP(sort_downsweep_u64, u64key_t, _ds_store_u64, _ds_load_u64)

// ---------------------------------------------------------------------------
// two-level scans (inclusive_sum / exclusive_sum)
// ---------------------------------------------------------------------------

// Spec constant 0: 1 = inclusive, 0 = exclusive.
[SpecializationConstant]
const int kInclusive = 0;

// int64 scan element. The emulated form is a (lo, hi) = (x, y) uint2 with
// explicit carry; the memory image matches the native int64 buffer layout,
// so the same entry names serve both blob variants. The scan macros add and
// subtract through the acc_add/acc_sub overloads below rather than +/- so
// the pair form can carry. A uint2 rather than a two-field struct: the
// Intel Windows driver (igvk64.dll, observed on Gen9.5 UHD) segfaults in
// vkCreateComputePipelines on this kernel's struct form (groupshared struct
// array + struct loads through buffer pointers), while vector types are
// exercised by every backend kernel and compile everywhere.
#ifndef SS_EMULATE_INT64
typedef int64_t i64acc_t;
int64_t acc_add(int64_t a, int64_t b) { return a + b; }
int64_t acc_sub(int64_t a, int64_t b) { return a - b; }
#else
typedef uint2 i64acc_t;
uint2 acc_add(uint2 a, uint2 b) {
    uint lo = a.x + b.x;
    return uint2(lo, a.y + b.y + (lo < a.x ? 1u : 0u));
}
uint2 acc_sub(uint2 a, uint2 b) {
    return uint2(a.x - b.x, a.y - b.y - (a.x < b.x ? 1u : 0u));
}
#endif
int acc_add(int a, int b) { return a + b; }
int acc_sub(int a, int b) { return a - b; }

struct ScanParams {
    uint32_t* input;       // typed per entry (cast)
    uint32_t* output;
    uint32_t* block_sums;  // [num_blocks]
    uint32_t n;
    uint32_t blocks_per_row;
};

groupshared i64acc_t _scan_tmp_i64[SCAN_WG];
groupshared int _scan_wtmp_i32[33];

// uint8 flag arrays go through int8_compat.slang: packed-word extraction on
// the baseline (allocations are 16-byte rounded, so the word covering byte
// n-1 stays in bounds), native byte loads in the ".int8" variant.
int load_flag_byte(uint32_t* words, uint idx) {
    return int(u8_load(words, idx));
}
// gindex_t overload, per the int8_compat convention: without it the scan
// macros' 64-bit index would narrow to uint at the call.
int load_flag_byte(uint32_t* words, gindex_t idx) {
    return int(u8_load(words, idx));
}

// Fast WavePrefixSum block scan for int32 / uint8-flag scans (2 barriers vs 17).
#define DEF_SCAN_BLOCKS_I32(NAME, LOAD)                                    \
[shader("compute")]                                                        \
[numthreads(SCAN_WG, 1, 1)]                                                \
void NAME(uint3 wg: SV_GroupID, uint tid: SV_GroupThreadID,                \
          uniform ScanParams p) {                                          \
    uint block = wg.y * p.blocks_per_row + wg.x;                           \
    if (block * SCAN_BLOCK >= p.n) return;  /* 65535 fold overshoot */     \
    gindex_t base = gindex_t(block) * SCAN_BLOCK + tid * SCAN_ELEMS;       \
    int* output = (int*)p.output;                                          \
    int* block_sums = (int*)p.block_sums;                                  \
    int loaded[SCAN_ELEMS];                                                \
    int v[SCAN_ELEMS];                                                     \
    int thread_total = 0;                                                  \
    [ForceUnroll]                                                          \
    for (uint e = 0; e < SCAN_ELEMS; e++) {                                \
        gindex_t idx = base + e;                                           \
        int x = idx < gindex_t(p.n) ? (LOAD(idx)) : 0;                     \
        loaded[e] = x;                                                     \
        v[e] = thread_total;                                               \
        thread_total += x;                                                 \
    }                                                                      \
    uint wsize = WaveGetLaneCount();                                       \
    uint nwaves = SCAN_WG / wsize;                                         \
    uint wave = tid / wsize;                                               \
    uint lane = tid % wsize;                                               \
    int w_excl = WavePrefixSum(thread_total);                              \
    if (lane == wsize - 1u) _scan_wtmp_i32[wave] = w_excl + thread_total;  \
    GroupMemoryBarrierWithGroupSync();                                     \
    if (nwaves <= wsize) {                                                 \
        if (wave == 0u) {                                                  \
            int x = lane < nwaves ? _scan_wtmp_i32[lane] : 0;              \
            int pr = WavePrefixSum(x);                                     \
            if (lane < nwaves) _scan_wtmp_i32[lane] = pr;                  \
            if (lane == nwaves - 1u) _scan_wtmp_i32[32] = pr + x;          \
        }                                                                  \
    } else if (tid == 0u) {                                                \
        int s = 0;                                                         \
        for (uint w = 0u; w < nwaves; w++) {                               \
            int x = _scan_wtmp_i32[w];                                     \
            _scan_wtmp_i32[w] = s;                                         \
            s += x;                                                        \
        }                                                                  \
        _scan_wtmp_i32[32] = s;                                            \
    }                                                                      \
    GroupMemoryBarrierWithGroupSync();                                     \
    int thread_base = _scan_wtmp_i32[wave] + w_excl;                       \
    [ForceUnroll]                                                          \
    for (uint e = 0; e < SCAN_ELEMS; e++) {                                \
        gindex_t idx = base + e;                                           \
        if (idx < gindex_t(p.n)) {                                         \
            int excl = thread_base + v[e];                                 \
            elem_at(output, idx)[0] = kInclusive != 0                      \
                ? excl + loaded[e] : excl;                                 \
        }                                                                  \
    }                                                                      \
    if (tid == 0u) block_sums[block] = _scan_wtmp_i32[32];                 \
}

// LOAD(idx) is an expression over `p` yielding T; blocked layout (each
// thread owns SCAN_ELEMS consecutive elements) keeps intra-thread order
// trivial.
#define DEF_SCAN_BLOCKS(NAME, T, TMP, LOAD)                                \
[shader("compute")]                                                        \
[numthreads(SCAN_WG, 1, 1)]                                                \
void NAME(uint3 wg: SV_GroupID, uint tid: SV_GroupThreadID,                \
          uniform ScanParams p) {                                          \
    uint block = wg.y * p.blocks_per_row + wg.x;                           \
    if (block * SCAN_BLOCK >= p.n) return;  /* 65535 fold overshoot */     \
    gindex_t base = gindex_t(block) * SCAN_BLOCK + tid * SCAN_ELEMS;       \
    T* output = (T*)p.output;                                              \
    T* block_sums = (T*)p.block_sums;                                      \
    T loaded[SCAN_ELEMS];                                                  \
    T v[SCAN_ELEMS];                                                       \
    [ForceUnroll]                                                          \
    for (uint e = 0; e < SCAN_ELEMS; e++) {                                \
        gindex_t idx = base + e;                                           \
        loaded[e] = idx < gindex_t(p.n) ? (LOAD(idx)) : T(0);              \
        v[e] = loaded[e];                                                  \
    }                                                                      \
    T thread_total = T(0);                                                 \
    [ForceUnroll]                                                          \
    for (uint e = 0; e < SCAN_ELEMS; e++) {                                \
        T x = v[e];                                                        \
        v[e] = thread_total; /* exclusive within thread */                 \
        thread_total = acc_add(thread_total, x);                           \
    }                                                                      \
    TMP[tid] = thread_total;                                               \
    GroupMemoryBarrierWithGroupSync();                                     \
    [ForceUnroll]                                                          \
    for (uint off = 1; off < SCAN_WG; off <<= 1) {                         \
        T x = tid >= off ? TMP[tid - off] : T(0);                          \
        GroupMemoryBarrierWithGroupSync();                                 \
        TMP[tid] = acc_add(TMP[tid], x);                                   \
        GroupMemoryBarrierWithGroupSync();                                 \
    }                                                                      \
    T thread_base = acc_sub(TMP[tid], thread_total); /* excl across thr */ \
    [ForceUnroll]                                                          \
    for (uint e = 0; e < SCAN_ELEMS; e++) {                                \
        gindex_t idx = base + e;                                           \
        if (idx < gindex_t(p.n)) {                                         \
            T excl = acc_add(thread_base, v[e]);                           \
            elem_at(output, idx)[0] = kInclusive != 0                      \
                ? acc_add(excl, loaded[e]) : excl;                         \
        }                                                                  \
    }                                                                      \
    if (tid == SCAN_WG - 1)                                                \
        block_sums[block] = acc_add(thread_base, thread_total);            \
}

#define LOAD_I32(idx) (elem_at((int*)p.input, idx)[0])
#define LOAD_I64(idx) (elem_at((i64acc_t*)p.input, idx)[0])
#define LOAD_FLAG(idx) (load_flag_byte((uint32_t*)p.input, idx) != 0 ? 1 : 0)

DEF_SCAN_BLOCKS_I32(scan_blocks_i32, LOAD_I32)
DEF_SCAN_BLOCKS(scan_blocks_i64, i64acc_t, _scan_tmp_i64, LOAD_I64)
// bool/uint8 flags scanned into an int32 output (select_flagged).
DEF_SCAN_BLOCKS_I32(scan_blocks_flags, LOAD_FLAG)

struct ScanSpineParams {
    uint32_t* block_sums;  // scanned exclusively in place (cast)
    uint32_t num_blocks;
};

[shader("compute")]
[numthreads(SCAN_WG, 1, 1)]
void scan_spine_i32(uint tid: SV_GroupThreadID, uniform ScanSpineParams p) {
    int* sums = (int*)p.block_sums;
    int running = 0;
    uint wsize = WaveGetLaneCount();
    uint nwaves = SCAN_WG / wsize;
    uint wave = tid / wsize;
    uint lane = tid % wsize;
    for (uint chunk = 0; chunk < p.num_blocks; chunk += SCAN_WG) {
        uint idx = chunk + tid;
        int v = idx < p.num_blocks ? sums[idx] : 0;
        int w_excl = WavePrefixSum(v);
        if (lane == wsize - 1u) _scan_wtmp_i32[wave] = w_excl + v;
        GroupMemoryBarrierWithGroupSync();
        if (nwaves <= wsize) {
            if (wave == 0u) {
                int x = lane < nwaves ? _scan_wtmp_i32[lane] : 0;
                int pr = WavePrefixSum(x);
                if (lane < nwaves) _scan_wtmp_i32[lane] = pr;
                if (lane == nwaves - 1u) _scan_wtmp_i32[32] = pr + x;
            }
        } else if (tid == 0u) {
            int s = 0;
            for (uint w = 0u; w < nwaves; w++) {
                int x = _scan_wtmp_i32[w];
                _scan_wtmp_i32[w] = s;
                s += x;
            }
            _scan_wtmp_i32[32] = s;
        }
        GroupMemoryBarrierWithGroupSync();
        if (idx < p.num_blocks)
            sums[idx] = running + _scan_wtmp_i32[wave] + w_excl;
        running += _scan_wtmp_i32[32];
        GroupMemoryBarrierWithGroupSync();
    }
}

#define DEF_SCAN_SPINE(NAME, T, TMP)                                       \
[shader("compute")]                                                        \
[numthreads(SCAN_WG, 1, 1)]                                                \
void NAME(uint tid: SV_GroupThreadID, uniform ScanSpineParams p) {         \
    T* sums = (T*)p.block_sums;                                            \
    T running = T(0);                                                      \
    for (uint chunk = 0; chunk < p.num_blocks; chunk += SCAN_WG) {         \
        uint idx = chunk + tid;                                            \
        T v = idx < p.num_blocks ? sums[idx] : T(0);                       \
        TMP[tid] = v;                                                      \
        GroupMemoryBarrierWithGroupSync();                                 \
        [ForceUnroll]                                                      \
        for (uint off = 1; off < SCAN_WG; off <<= 1) {                     \
            T x = tid >= off ? TMP[tid - off] : T(0);                      \
            GroupMemoryBarrierWithGroupSync();                             \
            TMP[tid] = acc_add(TMP[tid], x);                               \
            GroupMemoryBarrierWithGroupSync();                             \
        }                                                                  \
        if (idx < p.num_blocks)                                            \
            sums[idx] = acc_add(running, acc_sub(TMP[tid], v));            \
        T chunk_total = TMP[SCAN_WG - 1];                                  \
        GroupMemoryBarrierWithGroupSync();                                 \
        running = acc_add(running, chunk_total);                           \
    }                                                                      \
}

DEF_SCAN_SPINE(scan_spine_i64, i64acc_t, _scan_tmp_i64)

struct ScanAddParams {
    uint32_t* output;
    uint32_t* block_sums;  // exclusive block bases (cast)
    uint32_t n;
    uint32_t blocks_per_row;
};

#define DEF_SCAN_ADD(NAME, T)                                              \
[shader("compute")]                                                        \
[numthreads(SCAN_WG, 1, 1)]                                                \
void NAME(uint3 wg: SV_GroupID, uint tid: SV_GroupThreadID,                \
          uniform ScanAddParams p) {                                       \
    uint block = wg.y * p.blocks_per_row + wg.x;                           \
    if (block * SCAN_BLOCK >= p.n) return;  /* 65535 fold overshoot */     \
    T* output = (T*)p.output;                                              \
    T addend = ((T*)p.block_sums)[block];                                  \
    gindex_t base = gindex_t(block) * SCAN_BLOCK + tid * SCAN_ELEMS;       \
    [ForceUnroll]                                                          \
    for (uint e = 0; e < SCAN_ELEMS; e++) {                                \
        gindex_t idx = base + e;                                           \
        if (idx < gindex_t(p.n)) elem_at(output, idx)[0] =                 \
            acc_add(elem_at(output, idx)[0], addend);                      \
    }                                                                      \
}

DEF_SCAN_ADD(scan_add_i32, int)
DEF_SCAN_ADD(scan_add_i64, i64acc_t)

// ---------------------------------------------------------------------------
// stream compaction (select_flagged)
// ---------------------------------------------------------------------------

struct ScatterFlaggedParams {
    uint32_t* input;
    uint32_t* flags;  // uint8 array read as packed words (see load_flag_byte)
    int* scan;        // exclusive scan of flags
    uint32_t* output;
    uint32_t n;
    uint32_t blocks_per_row;  // SCAN_BLOCK-element blocks, matching the scan
};

[shader("compute")]
[numthreads(SCAN_WG, 1, 1)]
void scatter_flagged_u32(uint3 wg: SV_GroupID, uint tid: SV_GroupThreadID,
                         uniform ScatterFlaggedParams p) {
    uint block = wg.y * p.blocks_per_row + wg.x;
    gindex_t base = gindex_t(block) * SCAN_BLOCK + tid * SCAN_ELEMS;
    [ForceUnroll]
    for (uint e = 0; e < SCAN_ELEMS; e++) {
        gindex_t idx = base + e;
        if (idx < gindex_t(p.n) && load_flag_byte(p.flags, idx) != 0)
            elem_at(p.output, gindex_t(elem_at(p.scan, idx)[0]))[0] =
                elem_at(p.input, idx)[0];
    }
}
