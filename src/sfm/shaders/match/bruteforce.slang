// Brute-force descriptor matching (src/sfm/README.md, matching stage).
//
// Exact squared Euclidean distance via ||q - t||^2 = ||q||^2 + ||t||^2 - 2*(q.t).
// Both paths are bit-exact for uint8 descriptors up to 256-D:
//   - DP4A path: 2D K-tiled register-blocked dot4add_u8packed.
//   - NO_DOT4 path: unpack uint8 -> float4 once per shared tile, then 2D
//     register-blocked float4 FMA (max dot = 256*255^2 = 16,646,400 < 2^24,
//     so IEEE-754 fp32 accumulation is bit-identical to exact int32).
// Both paths eliminate groupshared InterlockedMin via an atomic-free reduction.

#ifdef NO_DOT4
uint udot4add(uint a, uint b, uint acc) {
    [unroll] for (uint s = 0; s < 32u; s += 8u)
        acc += ((a >> s) & 0xffu) * ((b >> s) & 0xffu);
    return acc;
}
#else
uint udot4add(uint a, uint b, uint acc) { return dot4add_u8packed(a, b, acc); }
#endif

#ifndef DESC_WORDS
#define DESC_WORDS 32
#endif

static const int DW = DESC_WORDS;
static const uint TQ = 64;   // queries per workgroup for match_pair (6-bit col pack)
static const uint TQR = 64;  // queries per workgroup for match_rows (16x16 x 4x4 tile)
static const uint BN = 64;   // trains per tile (16 threads x 4 trains each)

[[vk::push_constant]] cbuffer PC {
    uint dQ;       // first descriptor index of image A
    uint nQuery;   // features in A
    uint dT;       // first descriptor index of image B
    uint nTrain;   // features in B
    uint _f0, _f1, _f2, _f3;
    uint outA;     // uint4 index where A-side results start
    uint outB;     // uint4 index where B-side results start
    uint numWG;    // workgroups the match dispatch used (for reduce_cols)
    uint colBase;  // this pair's colPartial region
};

[[vk::binding(0)]] StructuredBuffer<uint>    desc;
[[vk::binding(1)]] RWStructuredBuffer<uint>  norm;
[[vk::binding(2)]] RWStructuredBuffer<uint4> result;
[[vk::binding(3)]] RWStructuredBuffer<uint>  colPartial;

[shader("compute")] [numthreads(64, 1, 1)]
void descriptor_norms(uint3 tid : SV_DispatchThreadID) {
    uint d = tid.x;
    if (d >= nQuery) return;
    uint idx = dQ + d;
    uint base = idx * uint(DW);
    uint s = 0;
    [unroll] for (int k = 0; k < DW; k++) {
        uint w = desc[base + uint(k)];
        s = udot4add(w, w, s);
    }
    norm[idx] = s;
}

#ifdef NO_DOT4
// 4 float4s per tile step (= 16 dims = 4 uint words). Total shmem: 8 KiB.
static const uint BK = 4;
groupshared float4 sAf[TQ][BK];
groupshared float4 sBf[BN][BK];
#else
// 8 uint words per tile step (= 32 dims), padded +1 to avoid bank conflicts.
static const uint BK = 8;
groupshared uint sA[TQ][BK + 1];
groupshared uint sB[BN][BK + 1];
#endif

groupshared int sNormA[TQ];
groupshared int sNormB[BN];
// Atomic-free column reduction scratch (64 cols x 16 row-threads = 4 KiB).
groupshared uint sColRed[BN][16];
// Final row top-2 merge scratch (64 rows x 16 col-threads).
groupshared uint sRowB1[TQ][16];
groupshared uint sRowB2[TQ][16];
groupshared uint sRowIdx[TQ][16];

float4 unpackU8x4(uint w) {
    return float4(float(w & 0xffu), float((w >> 8) & 0xffu),
                  float((w >> 16) & 0xffu), float((w >> 24) & 0xffu));
}

void matchImpl<let WITH_COLS : bool>(uint3 gid, uint3 lid) {
    const uint tx = lid.x;           // [0, 16): owns 4 trains per tile
    const uint ty = lid.y;           // [0, 16): owns 4 queries
    const uint tid = ty * 16u + tx;  // [0, 256)
    const uint q0 = gid.x * TQ;

    if (tid < TQ) {
        uint qi = q0 + tid;
        sNormA[tid] = (qi < nQuery) ? int(norm[dQ + qi]) : 0;
    }

    uint best1[4], best2[4], bestIdx[4];
    int nq[4];
    bool qOk[4];
    [unroll] for (uint r = 0; r < 4; r++) {
        best1[r] = 0xffffffffu;
        best2[r] = 0xffffffffu;
        bestIdx[r] = 0xffffffffu;
        qOk[r] = (q0 + ty * 4u + r) < nQuery;
        nq[r] = 0;
    }
    GroupMemoryBarrierWithGroupSync();
    [unroll] for (uint r = 0; r < 4; r++) nq[r] = sNormA[ty * 4u + r];

    for (uint t0 = 0; t0 < nTrain; t0 += BN) {
        const uint cnt = min(BN, nTrain - t0);
        if (tid < BN) {
            uint ti = t0 + tid;
            sNormB[tid] = (ti < nTrain) ? int(norm[dT + ti]) : 0;
        }

#ifdef NO_DOT4
        float acc[4][4];
        [unroll] for (uint r = 0; r < 4; r++)
            [unroll] for (uint c = 0; c < 4; c++) acc[r][c] = 0.0f;

        for (uint k0 = 0; k0 < uint(DW); k0 += BK) {
            // 256 threads load 64 x 4 = 256 words for A and B (1 word/thread each).
            uint row = tid >> 2;
            uint kw = tid & 3u;
            uint qi = q0 + row;
            uint wa = (qi < nQuery) ? desc[(dQ + qi) * uint(DW) + k0 + kw] : 0u;
            sAf[row][kw] = unpackU8x4(wa);
            uint ti = t0 + row;
            uint wb = (ti < nTrain) ? desc[(dT + ti) * uint(DW) + k0 + kw] : 0u;
            sBf[row][kw] = unpackU8x4(wb);
            GroupMemoryBarrierWithGroupSync();

            [unroll] for (uint k = 0; k < BK; k++) {
                float4 a0 = sAf[ty * 4u + 0u][k];
                float4 a1 = sAf[ty * 4u + 1u][k];
                float4 a2 = sAf[ty * 4u + 2u][k];
                float4 a3 = sAf[ty * 4u + 3u][k];
                float4 b0 = sBf[tx * 4u + 0u][k];
                float4 b1 = sBf[tx * 4u + 1u][k];
                float4 b2 = sBf[tx * 4u + 2u][k];
                float4 b3 = sBf[tx * 4u + 3u][k];
                acc[0][0] += dot(a0, b0); acc[0][1] += dot(a0, b1);
                acc[0][2] += dot(a0, b2); acc[0][3] += dot(a0, b3);
                acc[1][0] += dot(a1, b0); acc[1][1] += dot(a1, b1);
                acc[1][2] += dot(a1, b2); acc[1][3] += dot(a1, b3);
                acc[2][0] += dot(a2, b0); acc[2][1] += dot(a2, b1);
                acc[2][2] += dot(a2, b2); acc[2][3] += dot(a2, b3);
                acc[3][0] += dot(a3, b0); acc[3][1] += dot(a3, b1);
                acc[3][2] += dot(a3, b2); acc[3][3] += dot(a3, b3);
            }
            GroupMemoryBarrierWithGroupSync();
        }
#else
        uint acc[4][4];
        [unroll] for (uint r = 0; r < 4; r++)
            [unroll] for (uint c = 0; c < 4; c++) acc[r][c] = 0u;

        for (uint k0 = 0; k0 < uint(DW); k0 += BK) {
            // 256 threads load 64 x 8 = 512 words for A and B (2 words/thread each).
            [unroll] for (uint p = 0; p < 2u; p++) {
                uint e = tid + p * 256u;
                uint row = e >> 3;
                uint kw = e & 7u;
                uint qi = q0 + row;
                sA[row][kw] = (qi < nQuery) ? desc[(dQ + qi) * uint(DW) + k0 + kw] : 0u;
                uint ti = t0 + row;
                sB[row][kw] = (ti < nTrain) ? desc[(dT + ti) * uint(DW) + k0 + kw] : 0u;
            }
            GroupMemoryBarrierWithGroupSync();

            [unroll] for (uint k = 0; k < BK; k++) {
                uint a0 = sA[ty * 4u + 0u][k];
                uint a1 = sA[ty * 4u + 1u][k];
                uint a2 = sA[ty * 4u + 2u][k];
                uint a3 = sA[ty * 4u + 3u][k];
                uint b0 = sB[tx * 4u + 0u][k];
                uint b1 = sB[tx * 4u + 1u][k];
                uint b2 = sB[tx * 4u + 2u][k];
                uint b3 = sB[tx * 4u + 3u][k];
                acc[0][0] = udot4add(a0, b0, acc[0][0]); acc[0][1] = udot4add(a0, b1, acc[0][1]);
                acc[0][2] = udot4add(a0, b2, acc[0][2]); acc[0][3] = udot4add(a0, b3, acc[0][3]);
                acc[1][0] = udot4add(a1, b0, acc[1][0]); acc[1][1] = udot4add(a1, b1, acc[1][1]);
                acc[1][2] = udot4add(a1, b2, acc[1][2]); acc[1][3] = udot4add(a1, b3, acc[1][3]);
                acc[2][0] = udot4add(a2, b0, acc[2][0]); acc[2][1] = udot4add(a2, b1, acc[2][1]);
                acc[2][2] = udot4add(a2, b2, acc[2][2]); acc[2][3] = udot4add(a2, b3, acc[2][3]);
                acc[3][0] = udot4add(a3, b0, acc[3][0]); acc[3][1] = udot4add(a3, b1, acc[3][1]);
                acc[3][2] = udot4add(a3, b2, acc[3][2]); acc[3][3] = udot4add(a3, b3, acc[3][3]);
            }
            GroupMemoryBarrierWithGroupSync();
        }
#endif

        // Update per-thread row top-2 and per-thread column min (zero atomics).
        uint colMin[4];
        [unroll] for (uint c = 0; c < 4; c++) colMin[c] = 0xffffffffu;

        [unroll] for (uint c = 0; c < 4; c++) {
            uint lc = tx * 4u + c;
            if (lc >= cnt) continue;
            int nt = sNormB[lc];
            uint j = t0 + lc;
            [unroll] for (uint r = 0; r < 4; r++) {
                if (!qOk[r]) continue;
                int dot_i = int(acc[r][c]);
                uint d2 = uint(nq[r] + nt - 2 * dot_i);
                if (d2 < best1[r]) { best2[r] = best1[r]; best1[r] = d2; bestIdx[r] = j; }
                else if (d2 < best2[r]) { best2[r] = d2; }
                if (WITH_COLS) {
                    uint packed = (d2 << 6) | (ty * 4u + r);
                    colMin[c] = min(colMin[c], packed);
                }
            }
        }

        if (WITH_COLS) {
            [unroll] for (uint c = 0; c < 4; c++) sColRed[tx * 4u + c][ty] = colMin[c];
            GroupMemoryBarrierWithGroupSync();
            if (tid < cnt) {
                uint bestCol = 0xffffffffu;
                [unroll] for (uint y = 0; y < 16u; y++) bestCol = min(bestCol, sColRed[tid][y]);
                colPartial[colBase + gid.x * nTrain + t0 + tid] = bestCol;
            }
            GroupMemoryBarrierWithGroupSync();
        } else {
            // Keep sNormB live until every lane finishes this tile.
            GroupMemoryBarrierWithGroupSync();
        }
    }

    // Merge 16 column-partitioned row top-2 results once per workgroup.
    [unroll] for (uint r = 0; r < 4; r++) {
        uint lr = ty * 4u + r;
        sRowB1[lr][tx] = best1[r];
        sRowB2[lr][tx] = best2[r];
        sRowIdx[lr][tx] = bestIdx[r];
    }
    GroupMemoryBarrierWithGroupSync();

    if (tid < TQ && (q0 + tid) < nQuery) {
        uint b1 = 0xffffffffu, b2 = 0xffffffffu, bi = 0xffffffffu;
        [unroll] for (uint x = 0; x < 16u; x++) {
            uint d1 = sRowB1[tid][x];
            uint i1 = sRowIdx[tid][x];
            uint d2 = sRowB2[tid][x];
            if (d1 < b1 || (d1 == b1 && i1 < bi)) {
                b2 = min(b1, d2);
                b1 = d1;
                bi = i1;
            } else if (d1 < b2) {
                b2 = d1;
            }
        }
        result[outA + q0 + tid] = uint4(bi, b1, b2, 0);
    }
}

[shader("compute")] [numthreads(16, 16, 1)]
void match_pair(uint3 gid : SV_GroupID, uint3 lid : SV_GroupThreadID) {
    matchImpl<true>(gid, lid);
}

[shader("compute")] [numthreads(16, 16, 1)]
void match_rows(uint3 gid : SV_GroupID, uint3 lid : SV_GroupThreadID) {
    matchImpl<false>(gid, lid);
}

// Fold the per-workgroup column candidates into the B-side result.
[shader("compute")] [numthreads(64, 1, 1)]
void reduce_cols(uint3 tid : SV_DispatchThreadID) {
    uint j = tid.x;
    if (j >= nTrain) return;

    uint bestD2 = 0xffffffffu, bestIdx = 0xffffffffu;
    for (uint w = 0; w < numWG; w++) {
        uint packed = colPartial[colBase + w * nTrain + j];
        if (packed == 0xffffffffu) continue;
        uint d2 = packed >> 6;
        uint gi = w * TQ + (packed & 63u);
        if (d2 < bestD2 || (d2 == bestD2 && gi < bestIdx)) { bestD2 = d2; bestIdx = gi; }
    }
    result[outB + j] = uint4(bestIdx, bestD2, 0xffffffffu, 0);
}
