// Apple Silicon Metal simdgroup_matrix exact brute-force descriptor matcher.
// Exactness: uint8 in [0,255] is exact in half, and sum_{k<256} a_k*b_k <=
// 16,646,400 < 2^24 is exact in fp32 accumulation (bit-identical to int32).
#include "sfm/feature/MetalMatcher.h"

#include <Metal/Metal.h>

#include <algorithm>
#include <cmath>
#include <cstring>
#include <mutex>
#include <stdexcept>
#include <string>
#include <unordered_map>

#include "sfm/feature/Matcher.h"

namespace sfm {
namespace {

constexpr uint32_t kTileM = 64;
constexpr uint64_t kColBudgetBytes = 64ull << 20;
constexpr float kQuantHalfRange = 0.4f;
constexpr float kQuantSteps = 127.0f;

static const char* kMetalMatchSource = R"MSL(
#include <metal_stdlib>
#include <metal_simdgroup_matrix>
using namespace metal;

struct MatchPC {
    uint dQ;
    uint nQuery;
    uint dT;
    uint nTrain;
    uint outA;
    uint outB;
    uint numWG;
    uint colBase;
    uint descWords;
};

kernel void descriptor_norms(
    device const uint* desc [[buffer(0)]],
    device uint* norm       [[buffer(1)]],
    constant MatchPC& pc    [[buffer(4)]],
    uint tid                [[thread_position_in_grid]])
{
    if (tid >= pc.nQuery) return;
    uint idx = pc.dQ + tid;
    uint base = idx * pc.descWords;
    uint s = 0;
    for (uint k = 0; k < pc.descWords; ++k) {
        uint w = desc[base + k];
        uint b0 = w & 0xffu;
        uint b1 = (w >> 8) & 0xffu;
        uint b2 = (w >> 16) & 0xffu;
        uint b3 = (w >> 24) & 0xffu;
        s += b0 * b0 + b1 * b1 + b2 * b2 + b3 * b3;
    }
    norm[idx] = s;
}

constexpr constant uint kDotStride = 68;

struct MatchScratch {
    float sBuf[64 * kDotStride];
    int sNormA[64];
    int sNormB[64];
    uint sColHalf[128];
    uint sRowB1[128];
    uint sRowB2[128];
    uint sRowIdx[128];
};

template <bool WITH_COLS>
inline void match_sg_impl(
    device const uint* desc,
    device const uint* norm,
    device uint4* result,
    device uint* colPartial,
    constant MatchPC& pc,
    threadgroup MatchScratch& sm,
    uint gid,
    uint tid,
    uint sgid)
{
    // Reuse 17.5 KiB threadgroup scratch: sA/sB (64x64 half each = 16 KiB) during
    // K-loop, then sBuf (64x68 float = 17.4 KiB) for dot products.
    threadgroup float* sBuf = sm.sBuf;
    threadgroup half* sA = reinterpret_cast<threadgroup half*>(sBuf);
    threadgroup half* sB = sA + 64 * 64;
    threadgroup int* sNormA = sm.sNormA;
    threadgroup int* sNormB = sm.sNormB;
    threadgroup uint* sColHalf = sm.sColHalf;
    threadgroup uint* sRowB1 = sm.sRowB1;
    threadgroup uint* sRowB2 = sm.sRowB2;
    threadgroup uint* sRowIdx = sm.sRowIdx;

    const uint q0 = gid * 64u;
    const uint sgy = sgid >> 1;  // 0..1 -> 32 queries
    const uint sgx = sgid & 1u;  // 0..1 -> 32 trains

    if (tid < 64u) {
        uint qi = q0 + tid;
        sNormA[tid] = (qi < pc.nQuery) ? int(norm[pc.dQ + qi]) : 0;
    }

    // 128 threads = 64 rows x 2 column halves (32 cols each).
    const uint myRow = tid >> 1;
    const uint myHalf = tid & 1u;
    const bool rowOk = (q0 + myRow) < pc.nQuery;
    threadgroup_barrier(mem_flags::mem_threadgroup);
    const int myNormQ = sNormA[myRow];

    uint best1 = 0xffffffffu, best2 = 0xffffffffu, bestIdx = 0xffffffffu;
    const uint dw = pc.descWords;  // 32 or 64

    for (uint t0 = 0; t0 < pc.nTrain; t0 += 64u) {
        const uint cnt = min(64u, pc.nTrain - t0);
        if (tid < 64u) {
            uint ti = t0 + tid;
            sNormB[tid] = (ti < pc.nTrain) ? int(norm[pc.dT + ti]) : 0;
        }

        simdgroup_float8x8 acc[4][4];
        #pragma unroll
        for (int r = 0; r < 4; ++r)
            #pragma unroll
            for (int c = 0; c < 4; ++c)
                acc[r][c] = make_filled_simdgroup_matrix<float, 8, 8>(0.0f);

        // BK = 64 dims = 16 uint words per step (2 steps for 128-D, 4 for 256-D).
        for (uint k0 = 0; k0 < dw; k0 += 16u) {
            // 128 threads x 8 uint words = 1024 words = 64 rows x 16 words (64 halves).
            #pragma unroll
            for (uint p = 0; p < 8u; ++p) {
                uint e = tid + p * 128u;
                uint row = e >> 4;
                uint kw = e & 15u;
                uint qi = q0 + row;
                uint wa = (qi < pc.nQuery) ? desc[(pc.dQ + qi) * dw + k0 + kw] : 0u;
                *reinterpret_cast<threadgroup half4*>(sA + row * 64u + kw * 4u) =
                    half4(as_type<uchar4>(wa));

                uint ti = t0 + row;
                uint wb = (ti < pc.nTrain) ? desc[(pc.dT + ti) * dw + k0 + kw] : 0u;
                *reinterpret_cast<threadgroup half4*>(sB + row * 64u + kw * 4u) =
                    half4(as_type<uchar4>(wb));
            }
            threadgroup_barrier(mem_flags::mem_threadgroup);

            #pragma unroll
            for (uint kk = 0; kk < 64u; kk += 8u) {
                simdgroup_half8x8 ma[4], mb[4];
                #pragma unroll
                for (int r = 0; r < 4; ++r)
                    simdgroup_load(ma[r], sA + (sgy * 32u + uint(r) * 8u) * 64u + kk, 64u,
                                   ulong2(0), false);
                #pragma unroll
                for (int c = 0; c < 4; ++c)
                    simdgroup_load(mb[c], sB + (sgx * 32u + uint(c) * 8u) * 64u + kk, 64u,
                                   ulong2(0), true);
                #pragma unroll
                for (int r = 0; r < 4; ++r)
                    #pragma unroll
                    for (int c = 0; c < 4; ++c)
                        simdgroup_multiply_accumulate(acc[r][c], ma[r], mb[c], acc[r][c]);
            }
            threadgroup_barrier(mem_flags::mem_threadgroup);
        }

        // Write 64x64 exact float dot products into padded sBuf.
        #pragma unroll
        for (int r = 0; r < 4; ++r)
            #pragma unroll
            for (int c = 0; c < 4; ++c)
                simdgroup_store(acc[r][c],
                                sBuf + (sgy * 32u + uint(r) * 8u) * kDotStride +
                                    (sgx * 32u + uint(c) * 8u),
                                kDotStride);
        threadgroup_barrier(mem_flags::mem_threadgroup);

        // Row top-2 update (2 threads per row, 32 contiguous cols each).
        if (rowOk) {
            uint cStart = myHalf * 32u;
            uint cEnd = min(cStart + 32u, cnt);
            threadgroup const float* rowPtr = sBuf + myRow * kDotStride;
            for (uint c = cStart; c < cEnd; ++c) {
                int dot_i = int(rowPtr[c]);
                uint d2 = uint(myNormQ + sNormB[c] - 2 * dot_i);
                uint j = t0 + c;
                if (d2 < best1) { best2 = best1; best1 = d2; bestIdx = j; }
                else if (d2 < best2) { best2 = d2; }
            }
        }

        // Atomic-free column argmin (2 threads per col, 32 rows each).
        if (WITH_COLS) {
            uint col = tid >> 1;
            uint rStart = (tid & 1u) * 32u;
            uint rEnd = min(rStart + 32u, min(64u, pc.nQuery - q0));
            uint cmin = 0xffffffffu;
            if (col < cnt) {
                int nt = sNormB[col];
                for (uint r = rStart; r < rEnd; ++r) {
                    int dot_i = int(sBuf[r * kDotStride + col]);
                    uint d2 = uint(sNormA[r] + nt - 2 * dot_i);
                    cmin = min(cmin, (d2 << 6) | r);
                }
            }
            sColHalf[tid] = cmin;
            threadgroup_barrier(mem_flags::mem_threadgroup);
            if (tid < cnt) {
                colPartial[pc.colBase + gid * pc.nTrain + t0 + tid] =
                    min(sColHalf[tid * 2u], sColHalf[tid * 2u + 1u]);
            }
        }
        threadgroup_barrier(mem_flags::mem_threadgroup);
    }

    // Merge the 2 halves of each row once at kernel end.
    sRowB1[tid] = best1;
    sRowB2[tid] = best2;
    sRowIdx[tid] = bestIdx;
    threadgroup_barrier(mem_flags::mem_threadgroup);

    if (tid < 64u && (q0 + tid) < pc.nQuery) {
        uint b1 = sRowB1[tid * 2u];
        uint b2 = sRowB2[tid * 2u];
        uint bi = sRowIdx[tid * 2u];
        uint d1 = sRowB1[tid * 2u + 1u];
        uint d2 = sRowB2[tid * 2u + 1u];
        uint i1 = sRowIdx[tid * 2u + 1u];
        if (d1 < b1 || (d1 == b1 && i1 < bi)) {
            b2 = min(b1, d2);
            b1 = d1;
            bi = i1;
        } else if (d1 < b2) {
            b2 = d1;
        }
        result[pc.outA + q0 + tid] = uint4(bi, b1, b2, 0u);
    }
}

kernel void match_pair_sg(
    device const uint* desc [[buffer(0)]],
    device const uint* norm [[buffer(1)]],
    device uint4* result    [[buffer(2)]],
    device uint* colPartial [[buffer(3)]],
    constant MatchPC& pc    [[buffer(4)]],
    uint gid                [[threadgroup_position_in_grid]],
    uint tid                [[thread_index_in_threadgroup]],
    uint sgid               [[simdgroup_index_in_threadgroup]])
{
    threadgroup MatchScratch sm;
    match_sg_impl<true>(desc, norm, result, colPartial, pc, sm, gid, tid, sgid);
}

kernel void match_rows_sg(
    device const uint* desc [[buffer(0)]],
    device const uint* norm [[buffer(1)]],
    device uint4* result    [[buffer(2)]],
    device uint* colPartial [[buffer(3)]],
    constant MatchPC& pc    [[buffer(4)]],
    uint gid                [[threadgroup_position_in_grid]],
    uint tid                [[thread_index_in_threadgroup]],
    uint sgid               [[simdgroup_index_in_threadgroup]])
{
    threadgroup MatchScratch sm;
    match_sg_impl<false>(desc, norm, result, colPartial, pc, sm, gid, tid, sgid);
}

kernel void reduce_cols(
    device uint4* result          [[buffer(2)]],
    device const uint* colPartial [[buffer(3)]],
    constant MatchPC& pc          [[buffer(4)]],
    uint j                        [[thread_position_in_grid]])
{
    if (j >= pc.nTrain) return;
    uint bestD2 = 0xffffffffu, bestIdx = 0xffffffffu;
    for (uint w = 0; w < pc.numWG; ++w) {
        uint packed = colPartial[pc.colBase + w * pc.nTrain + j];
        if (packed == 0xffffffffu) continue;
        uint d2 = packed >> 6;
        uint gi = w * 64u + (packed & 63u);
        if (d2 < bestD2 || (d2 == bestD2 && gi < bestIdx)) {
            bestD2 = d2;
            bestIdx = gi;
        }
    }
    result[pc.outB + j] = uint4(bestIdx, bestD2, 0xffffffffu, 0u);
}
)MSL";

struct SharedMetalPipelines {
    id<MTLDevice> dev = nil;
    id<MTLCommandQueue> queue = nil;
    id<MTLComputePipelineState> pNorms = nil;
    id<MTLComputePipelineState> pPair = nil;
    id<MTLComputePipelineState> pRows = nil;
    id<MTLComputePipelineState> pReduce = nil;
    bool ok = false;
};

SharedMetalPipelines& sharedMetal() {
    static std::mutex mtx;
    static SharedMetalPipelines s;
    static bool tried = false;
    std::lock_guard<std::mutex> lk(mtx);
    if (tried) return s;
    tried = true;
    @autoreleasepool {
        id<MTLDevice> dev = MTLCreateSystemDefaultDevice();
        if (!dev) return s;
        // simdgroup_matrix requires Apple7+ (M1 and later).
        if (![dev supportsFamily:MTLGPUFamilyApple7]) return s;
        id<MTLCommandQueue> queue = [dev newCommandQueue];
        if (!queue) return s;
        NSError* err = nil;
        MTLCompileOptions* opts = [[MTLCompileOptions alloc] init];
        if (@available(macOS 15.0, *)) {
            opts.mathMode = MTLMathModeSafe;
        } else {
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
            opts.fastMathEnabled = NO;
#pragma clang diagnostic pop
        }
        NSString* src = [NSString stringWithUTF8String:kMetalMatchSource];
        id<MTLLibrary> lib = [dev newLibraryWithSource:src options:opts error:&err];
        if (!lib) {
            if (err) std::fprintf(stderr, "[sfm/metal] compile error: %s\n",
                                  [[err localizedDescription] UTF8String]);
            return s;
        }
        auto makePipe = [&](const char* name) -> id<MTLComputePipelineState> {
            id<MTLFunction> fn = [lib newFunctionWithName:[NSString stringWithUTF8String:name]];
            if (!fn) return nil;
            id<MTLComputePipelineState> p = [dev newComputePipelineStateWithFunction:fn error:&err];
            if (!p && err) std::fprintf(stderr, "[sfm/metal] pipeline error (%s): %s\n", name,
                                        [[err localizedDescription] UTF8String]);
            return p;
        };
        s.dev = dev;
        s.queue = queue;
        s.pNorms = makePipe("descriptor_norms");
        s.pPair = makePipe("match_pair_sg");
        s.pRows = makePipe("match_rows_sg");
        s.pReduce = makePipe("reduce_cols");
        s.ok = s.pNorms && s.pPair && s.pRows && s.pReduce;
    }
    return s;
}

struct MatchPC {
    uint32_t dQ, nQuery, dT, nTrain;
    uint32_t outA, outB, numWG, colBase;
    uint32_t descWords;
};

inline uint8_t quantizeFloat(float v) {
    const float q = v * (kQuantSteps / kQuantHalfRange) + 128.0f;
    return (uint8_t)std::lround(std::min(255.0f, std::max(0.0f, q)));
}

inline float similarityFromD2(uint32_t d2) {
    const float k = kQuantHalfRange / kQuantSteps;
    return 1.0f - 0.5f * (float)d2 * k * k;
}

}  // namespace

struct MetalMatcherBackend::Impl {
    MatchOptions opt;
    SharedMetalPipelines* mtl = nullptr;
    id<MTLBuffer> bDesc = nil;
    id<MTLBuffer> bNorm = nil;
    id<MTLBuffer> bResult = nil;
    id<MTLBuffer> bCol = nil;

    struct ResidentEntry {
        uint32_t offset = 0;
        const void* ptr = nullptr;
        uint32_t count = 0;
    };
    std::unordered_map<uint32_t, ResidentEntry> resident;
    std::vector<uint32_t> stamp;
    uint32_t epoch = 0;
    std::pair<uint32_t, uint32_t> normDirty{0, 0};

    bool setup = false;
    int descWords = 0;
    uint32_t used = 0, descCap = 0, resultCap = 0;
    uint64_t colWords = 0, colSlots = 1;
    uint64_t setupMaxCount = 0;

    int descBytes() const { return descWords * 4; }

    bool isResident(uint32_t img, const FeatureSet& f) const {
        auto it = resident.find(img);
        return it != resident.end() && it->second.ptr == f.descData() &&
               it->second.count == f.count();
    }

    void checkDescriptors(const FeatureSet& f) {
        if (f.count() == 0) return;
        if (descWords == 0 && (f.dim == 128 || f.dim == 256)) descWords = (int)f.dim / 4;
        if (f.dim != 128 && f.dim != 256)
            throw std::runtime_error(
                "brute-force matcher expects 128-D or 256-D descriptors, got " +
                std::to_string(f.dim));
        if ((int)f.dim != descWords * 4)
            throw std::runtime_error("brute-force matcher cannot mix descriptor widths");
        if (f.dtype != DType::U8 && f.dtype != DType::F32)
            throw std::runtime_error("brute-force matcher expects uint8 or f32 descriptors");
    }

    void ensureSetup(const std::vector<const FeatureSet*>& feats) {
        if (descWords == 0) descWords = 32;
        uint64_t total = 0, maxCount = 0;
        for (const FeatureSet* f : feats) {
            total += f->count();
            maxCount = std::max<uint64_t>(maxCount, f->count());
        }
        if (setup) {
            if (maxCount > setupMaxCount)
                throw std::runtime_error(
                    "matcher was sized for a smaller feature set; use a fresh BruteForceMatcher");
            return;
        }
        setupMaxCount = maxCount;
        const uint64_t batchFloor =
            (uint64_t)std::max(1, opt.batch_pairs) * 2 * std::max<uint64_t>(maxCount, 1);
        const uint64_t budget =
            std::max<uint64_t>(opt.descriptor_budget_bytes / (uint64_t)descBytes(), batchFloor);
        descCap = (uint32_t)std::min<uint64_t>(std::max<uint64_t>(total, batchFloor), budget);
        resultCap = (uint32_t)std::max<uint64_t>(
            1, (uint64_t)std::max(1, opt.batch_pairs) * 2 * std::max<uint64_t>(maxCount, 1));
        const uint64_t mc = std::max<uint64_t>(maxCount, 1);
        colWords = ((mc + kTileM - 1) / kTileM) * mc;
        colSlots = std::max<uint64_t>(1, kColBudgetBytes / (colWords * 4));

        // Unified memory shared buffers avoid staging copies on Apple Silicon.
        const MTLResourceOptions sharedOpt = MTLResourceStorageModeShared;
        const MTLResourceOptions privOpt = MTLResourceStorageModePrivate;
        bDesc = [mtl->dev newBufferWithLength:(NSUInteger)descCap * (NSUInteger)descBytes()
                                      options:sharedOpt];
        bNorm = [mtl->dev newBufferWithLength:(NSUInteger)descCap * 4u options:privOpt];
        bResult = [mtl->dev newBufferWithLength:(NSUInteger)resultCap * 16u options:sharedOpt];
        bCol = [mtl->dev newBufferWithLength:(NSUInteger)(colWords * 4u * colSlots) options:privOpt];
        if (!bDesc || !bNorm || !bResult || !bCol)
            throw std::runtime_error("Metal matcher buffer allocation failed");
        setup = true;
    }

    size_t chunkEnd(const std::vector<const FeatureSet*>& feats,
                    const std::vector<std::pair<uint32_t, uint32_t>>& pairs,
                    size_t b, size_t end) {
        const bool cc = opt.cross_check;
        if (stamp.size() < feats.size()) stamp.assign(feats.size(), 0);
        ++epoch;
        uint64_t res = 0, desc = used;
        size_t e = b;
        // Keep per-submit work under ~512M tile ops so Metal stays responsive.
        double work = 0;
        const double maxWork = 512e6 * 128.0;
        for (; e < end; e++) {
            const uint32_t ia = pairs[e].first, ib = pairs[e].second;
            const uint32_t na = feats[ia]->count(), nb = feats[ib]->count();
            const uint64_t addRes = (na && nb) ? (uint64_t)na + (cc ? nb : 0) : 0;
            const double addWork = (double)na * nb * descBytes();
            uint64_t addDesc = 0;
            for (uint32_t img : {ia, ib})
                if (stamp[img] != epoch) {
                    stamp[img] = epoch;
                    if (!isResident(img, *feats[img])) addDesc += feats[img]->count();
                }
            if (e > b && (res + addRes > resultCap || desc + addDesc > descCap ||
                          work + addWork > maxWork))
                break;
            res += addRes;
            desc += addDesc;
            work += addWork;
        }
        return e;
    }

    void ensureResident(const std::vector<const FeatureSet*>& feats,
                        const std::vector<std::pair<uint32_t, uint32_t>>& pairs,
                        size_t begin, size_t end) {
        std::vector<uint32_t> need;
        for (size_t k = begin; k < end; k++)
            for (uint32_t img : {pairs[k].first, pairs[k].second})
                if (!isResident(img, *feats[img])) need.push_back(img);
        std::sort(need.begin(), need.end());
        need.erase(std::unique(need.begin(), need.end()), need.end());
        if (need.empty()) return;

        uint32_t want = 0;
        for (uint32_t img : need) want += feats[img]->count();
        if (used + want > descCap) {
            resident.clear();
            used = 0;
            normDirty = {0, 0};
            need.clear();
            for (size_t k = begin; k < end; k++)
                for (uint32_t img : {pairs[k].first, pairs[k].second}) need.push_back(img);
            std::sort(need.begin(), need.end());
            need.erase(std::unique(need.begin(), need.end()), need.end());
            want = 0;
            for (uint32_t img : need) want += feats[img]->count();
            if (want > descCap)
                throw std::runtime_error("descriptor budget too small for one batch of pairs");
        }

        const uint32_t first = used;
        const size_t dsz = (size_t)descBytes();
        uint8_t* dstBase = static_cast<uint8_t*>([bDesc contents]);
        for (uint32_t img : need) {
            const FeatureSet& f = *feats[img];
            resident[img] = {used, f.descData(), f.count()};
            uint8_t* dstImg = dstBase + (size_t)used * dsz;
            used += f.count();
            if (!f.count()) continue;
            if (f.dtype == DType::U8) {
                std::memcpy(dstImg, f.descData(), (size_t)f.count() * dsz);
            } else {
                const float* src = reinterpret_cast<const float*>(f.descData());
                for (uint32_t r = 0; r < f.count(); r++) {
                    const float* row = src + (size_t)r * dsz;
                    double sq = 0;
                    for (size_t i = 0; i < dsz; i++) sq += (double)row[i] * row[i];
                    const float inv = sq > 0 ? (float)(1.0 / std::sqrt(sq)) : 1.0f;
                    uint8_t* dst = dstImg + (size_t)r * dsz;
                    for (size_t i = 0; i < dsz; i++) dst[i] = quantizeFloat(row[i] * inv);
                }
            }
        }
        normDirty = {first, used};
    }

    std::vector<FeatureMatch> reduce(const uint32_t* rA, const uint32_t* rB,
                                     uint32_t na, uint32_t nb) const {
        std::vector<FeatureMatch> out;
        std::vector<float> dist;
        const float r2 = opt.max_ratio * opt.max_ratio;
        for (uint32_t i = 0; i < na; i++) {
            uint32_t j = rA[4 * i + 0];
            uint32_t bestD2 = rA[4 * i + 1], secondD2 = rA[4 * i + 2];
            if (j >= nb) continue;
            if (secondD2 != 0xffffffffu && (float)bestD2 >= r2 * (float)secondD2) continue;
            if (opt.min_similarity > 0 && similarityFromD2(bestD2) < opt.min_similarity) continue;
            if (opt.cross_check && rB[4 * j + 0] != i) continue;
            out.push_back({i, j});
            dist.push_back(std::sqrt((float)bestD2));
        }
        keepClosest(out, dist, opt.max_num_matches);
        return out;
    }

    uint32_t countMatches(const uint32_t* rA, const uint32_t* rB,
                          uint32_t na, uint32_t nb) const {
        uint32_t n = 0;
        const float r2 = opt.max_ratio * opt.max_ratio;
        for (uint32_t i = 0; i < na; i++) {
            uint32_t j = rA[4 * i + 0];
            uint32_t bestD2 = rA[4 * i + 1], secondD2 = rA[4 * i + 2];
            if (j >= nb) continue;
            if (secondD2 != 0xffffffffu && (float)bestD2 >= r2 * (float)secondD2) continue;
            if (opt.min_similarity > 0 && similarityFromD2(bestD2) < opt.min_similarity) continue;
            if (opt.cross_check && rB[4 * j + 0] != i) continue;
            n++;
        }
        if (opt.max_num_matches > 0 && n > opt.max_num_matches) n = opt.max_num_matches;
        return n;
    }

    void matchChunk(const std::vector<const FeatureSet*>& feats,
                    const std::vector<std::pair<uint32_t, uint32_t>>& pairs,
                    size_t begin, size_t end,
                    std::vector<std::vector<FeatureMatch>>* out,
                    std::vector<uint32_t>* counts, size_t outBase) {
        ensureResident(feats, pairs, begin, end);
        const bool cc = opt.cross_check;
        struct Slot { uint32_t a, b, na, nb, oa, ob; };
        std::vector<Slot> slots;
        slots.reserve(end - begin);
        uint64_t outCount = 0;
        for (size_t k = begin; k < end; k++) {
            uint32_t ia = pairs[k].first, ib = pairs[k].second;
            uint32_t na = feats[ia]->count(), nb = feats[ib]->count();
            Slot s{ia, ib, na, nb, (uint32_t)outCount, (uint32_t)(outCount + na)};
            if (na == 0 || nb == 0) s.na = s.nb = 0;
            else outCount += (uint64_t)na + (cc ? nb : 0);
            slots.push_back(s);
        }
        if (outCount == 0) return;

        @autoreleasepool {
            id<MTLCommandBuffer> cb = [mtl->queue commandBuffer];
            id<MTLComputeCommandEncoder> enc =
                [cb computeCommandEncoderWithDispatchType:MTLDispatchTypeConcurrent];
            [enc setBuffer:bDesc offset:0 atIndex:0];
            [enc setBuffer:bNorm offset:0 atIndex:1];
            [enc setBuffer:bResult offset:0 atIndex:2];
            [enc setBuffer:bCol offset:0 atIndex:3];

            if (normDirty.first != normDirty.second) {
                MatchPC pc{};
                pc.dQ = normDirty.first;
                pc.nQuery = normDirty.second - normDirty.first;
                pc.descWords = (uint32_t)descWords;
                [enc setComputePipelineState:mtl->pNorms];
                [enc setBytes:&pc length:sizeof(pc) atIndex:4];
                [enc dispatchThreadgroups:MTLSizeMake((pc.nQuery + 63u) / 64u, 1, 1)
                    threadsPerThreadgroup:MTLSizeMake(64, 1, 1)];
                [enc memoryBarrierWithScope:MTLBarrierScopeBuffers];
                normDirty = {0, 0};
            }

            std::vector<MatchPC> inFlight;
            auto fold = [&] {
                if (inFlight.empty()) return;
                [enc memoryBarrierWithScope:MTLBarrierScopeBuffers];
                [enc setComputePipelineState:mtl->pReduce];
                for (const MatchPC& q : inFlight) {
                    [enc setBytes:&q length:sizeof(q) atIndex:4];
                    [enc dispatchThreadgroups:MTLSizeMake((q.nTrain + 63u) / 64u, 1, 1)
                        threadsPerThreadgroup:MTLSizeMake(64, 1, 1)];
                }
                [enc memoryBarrierWithScope:MTLBarrierScopeBuffers];
                inFlight.clear();
            };

            id<MTLComputePipelineState> mainPipe = cc ? mtl->pPair : mtl->pRows;
            [enc setComputePipelineState:mainPipe];
            for (const Slot& s : slots) {
                if (s.na == 0 || s.nb == 0) continue;
                uint32_t numWG = (s.na + kTileM - 1) / kTileM;
                MatchPC pc{};
                pc.dQ = resident[s.a].offset;
                pc.nQuery = s.na;
                pc.dT = resident[s.b].offset;
                pc.nTrain = s.nb;
                pc.outA = s.oa;
                pc.outB = s.ob;
                pc.numWG = numWG;
                pc.descWords = (uint32_t)descWords;
                if (cc) {
                    pc.colBase = (uint32_t)(inFlight.size() * colWords);
                    [enc setBytes:&pc length:sizeof(pc) atIndex:4];
                    [enc dispatchThreadgroups:MTLSizeMake(numWG, 1, 1)
                        threadsPerThreadgroup:MTLSizeMake(128, 1, 1)];
                    inFlight.push_back(pc);
                    if (inFlight.size() == colSlots) {
                        fold();
                        [enc setComputePipelineState:mainPipe];
                    }
                } else {
                    [enc setBytes:&pc length:sizeof(pc) atIndex:4];
                    [enc dispatchThreadgroups:MTLSizeMake(numWG, 1, 1)
                        threadsPerThreadgroup:MTLSizeMake(128, 1, 1)];
                }
            }
            fold();
            [enc endEncoding];
            [cb commit];
            [cb waitUntilCompleted];
            if (cb.status == MTLCommandBufferStatusError)
                throw std::runtime_error("Metal matcher command buffer failed");
        }

        const uint32_t* res = static_cast<const uint32_t*>([bResult contents]);
        for (size_t k = 0; k < slots.size(); k++) {
            const Slot& s = slots[k];
            if (s.na == 0 || s.nb == 0) continue;
            const uint32_t* rA = res + (size_t)s.oa * 4;
            const uint32_t* rB = res + (size_t)s.ob * 4;
            if (out) (*out)[begin - outBase + k] = reduce(rA, rB, s.na, s.nb);
            else (*counts)[begin - outBase + k] = countMatches(rA, rB, s.na, s.nb);
        }
    }
};

bool MetalMatcherBackend::available() {
    return sharedMetal().ok;
}

MetalMatcherBackend::MetalMatcherBackend(const MatchOptions& opt) : impl_(std::make_unique<Impl>()) {
    impl_->opt = opt;
    impl_->mtl = &sharedMetal();
    if (!impl_->mtl->ok)
        throw std::runtime_error("Metal simdgroup_matrix matcher unavailable on this device");
}

MetalMatcherBackend::~MetalMatcherBackend() = default;

void MetalMatcherBackend::matchBatch(const std::vector<const FeatureSet*>& feats,
                                     const std::vector<std::pair<uint32_t, uint32_t>>& pairs,
                                     size_t begin, size_t end,
                                     std::vector<std::vector<FeatureMatch>>& out) {
    out.assign(end - begin, {});
    if (begin >= end) return;
    for (size_t k = begin; k < end; k++) {
        impl_->checkDescriptors(*feats[pairs[k].first]);
        impl_->checkDescriptors(*feats[pairs[k].second]);
    }
    impl_->ensureSetup(feats);
    for (size_t b = begin; b < end;) {
        size_t e = impl_->chunkEnd(feats, pairs, b, end);
        impl_->matchChunk(feats, pairs, b, e, &out, nullptr, begin);
        b = e;
    }
}

void MetalMatcherBackend::countBatch(const std::vector<const FeatureSet*>& feats,
                                     const std::vector<std::pair<uint32_t, uint32_t>>& pairs,
                                     size_t begin, size_t end,
                                     std::vector<uint32_t>& out) {
    out.assign(end - begin, 0u);
    if (begin >= end) return;
    for (size_t k = begin; k < end; k++) {
        impl_->checkDescriptors(*feats[pairs[k].first]);
        impl_->checkDescriptors(*feats[pairs[k].second]);
    }
    impl_->ensureSetup(feats);
    for (size_t b = begin; b < end;) {
        size_t e = impl_->chunkEnd(feats, pairs, b, end);
        impl_->matchChunk(feats, pairs, b, e, nullptr, &out, begin);
        b = e;
    }
}

}  // namespace sfm
