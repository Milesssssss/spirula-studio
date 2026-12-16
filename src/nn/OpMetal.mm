#include "nn/OpMetal.h"

#include "nn/core/Error.h"
#include "nn/core/Log.h"
#include "nn/vk/Context.h"
#include "nn/vk/MetalInterop.h"

#include "core/Env.h"

#import <MetalPerformanceShadersGraph/MetalPerformanceShadersGraph.h>

#include <cmath>
#include <cstdio>
#include <cstring>
#include <list>
#include <string>
#include <unordered_map>
#include <vector>

namespace nn {

namespace {

// On by default: measured faster at parity on every model that uses these ops
// (src/nn/README.md has the table).
constexpr bool kMetalDefault = true;
// Below this on either output axis the hand-off costs more than the GEMM.
constexpr int64_t kMinGemmEdge = 128;

int g_metal_override = -1;   // -1: $SS_NN_METAL; 0/1: set_metal_enabled()
bool g_fp16 = false;
MetalCounts g_counts;

int env_request() {
    const char* e = spirula::env("NN_METAL");
    if (!e || !e[0]) return -1;
    return std::strcmp(e, "0") != 0 ? 1 : 0;
}

bool requested() {
    if (g_metal_override >= 0) return g_metal_override != 0;
    const int r = env_request();
    return r < 0 ? kMetalDefault : r != 0;
}

struct Graph {
    uint64_t             generation = 0;
    MPSGraphExecutable*  exe = nil;
    std::vector<int>     order;   // exe.feedTensors[i] is our input order[i]
};

// LRU over shapes. One model needs a few dozen executables; a model whose
// shapes keep changing would otherwise grow this without bound.
constexpr size_t kMaxGraphs = 256;

struct Cache {
    std::list<std::string> order;   // most recent first
    std::unordered_map<std::string, std::pair<Graph, std::list<std::string>::iterator>> map;
};

// Never destroyed: MPSGraph's own statics can die first at exit, and an
// executable released after them aborts the process. metal_shutdown() empties it.
Cache& cache() {
    static Cache* c = new Cache;
    return *c;
}

// The executable for `key`, or a fresh empty slot to compile into.
Graph& cached(const std::string& key) {
    Cache& c = cache();
    auto it = c.map.find(key);
    if (it != c.map.end()) {
        c.order.splice(c.order.begin(), c.order, it->second.second);
        return it->second.first;
    }
    if (c.map.size() >= kMaxGraphs) {
        c.map.erase(c.order.back());
        c.order.pop_back();
        ++g_counts.evictions;
    }
    c.order.push_front(key);
    return c.map.emplace(key, std::make_pair(Graph{}, c.order.begin())).first->second.first;
}

// The totals at exit, for SS_NN_LOG=2 runs of any model.
struct ExitReport {
    ~ExitReport() {
        if (g_counts.attention + g_counts.gemm + g_counts.conv == 0) return;
        NN_LOG_INFO("[nn] metal: %llu attention, %llu gemm, %llu conv, %llu compiles, %llu evictions\n",
                    (unsigned long long)g_counts.attention, (unsigned long long)g_counts.gemm,
                    (unsigned long long)g_counts.conv, (unsigned long long)g_counts.compiles,
                    (unsigned long long)g_counts.evictions);
    }
} g_exit_report;

// Custom Metal compute kernels for RoMa-style 5x5 depthwise + 1x1 pointwise chains
// in fp16 with fp32 accumulation, avoiding MPSGraph's 50 MB NHWC bandwidth wall.
static const char* const kRefinerMsl = R"MSL(
#include <metal_stdlib>
#include <metal_simdgroup_matrix>
using namespace metal;

struct DwPw32PC { uint H, W, in_f32, out_f32, has_db, has_pb; };
struct Dw5PC    { uint H, W, C, in_f32, has_db; };
struct PwPC     { uint M, C, out_f32, has_pb; };

struct DwPw32Scratch {
    union {
        half4 tileIn[8 * 20 * 8];
        float outTmp[4 * 16 * 32];
    } u;
    half4 dwOut4[64 * 8];
    half4 pwW4[256];
    float pwB[32];
};

kernel void dw5x5_pw_c32_fused(
    device const void*   srcRaw [[buffer(0)]],
    device void*         dstRaw [[buffer(1)]],
    device const float*  dwW    [[buffer(2)]],
    device const float4* dwB4   [[buffer(3)]],
    device const half4*  pwW4   [[buffer(4)]],
    device const float*  pwB    [[buffer(5)]],
    constant DwPw32PC&   pc     [[buffer(6)]],
    uint2                gid    [[threadgroup_position_in_grid]],
    uint                 tid    [[thread_index_in_threadgroup]],
    uint                 sgid   [[simdgroup_index_in_threadgroup]],
    uint                 lane   [[thread_index_in_simdgroup]])
{
    threadgroup DwPw32Scratch sm;
    const uint x0 = gid.x * 16u;
    const uint y0 = gid.y * 4u;
    device const float4* srcF = reinterpret_cast<device const float4*>(srcRaw);
    device const half4*  srcH = reinterpret_cast<device const half4*>(srcRaw);

    for (uint idx = tid; idx < 256u; idx += 128u) sm.pwW4[idx] = pwW4[idx];
    if (tid < 32u) sm.pwB[tid] = pc.has_pb ? pwB[tid] : 0.0f;
    for (uint idx = tid; idx < 1280u; idx += 128u) {
        uint c4 = idx & 7u;
        uint p = idx >> 3;
        uint ly = p / 20u;
        uint lx = p % 20u;
        int sy = int(y0) - 2 + int(ly);
        int sx = int(x0) - 2 + int(lx);
        half4 v = half4(0.0h);
        if (sy >= 0 && sy < int(pc.H) && sx >= 0 && sx < int(pc.W)) {
            uint off = (uint(sy) * pc.W + uint(sx)) * 8u + c4;
            v = pc.in_f32 ? half4(srcF[off]) : srcH[off];
        }
        sm.u.tileIn[idx] = v;
    }
    threadgroup_barrier(mem_flags::mem_threadgroup);

    uint c4 = tid & 7u;
    uint tx = tid >> 3;
    uint c = c4 * 4u;
    float4 b = pc.has_db ? dwB4[c4] : float4(0.0f);
    float4 a0 = b, a1 = b, a2 = b, a3 = b;
    for (uint ky = 0u; ky < 5u; ++ky) {
        for (uint kx = 0u; kx < 5u; ++kx) {
            uint tap = ky * 5u + kx;
            float4 w = float4(dwW[c * 25u + tap], dwW[(c + 1u) * 25u + tap],
                              dwW[(c + 2u) * 25u + tap], dwW[(c + 3u) * 25u + tap]);
            a0 = fma(float4(sm.u.tileIn[((0u + ky) * 20u + (tx + kx)) * 8u + c4]), w, a0);
            a1 = fma(float4(sm.u.tileIn[((1u + ky) * 20u + (tx + kx)) * 8u + c4]), w, a1);
            a2 = fma(float4(sm.u.tileIn[((2u + ky) * 20u + (tx + kx)) * 8u + c4]), w, a2);
            a3 = fma(float4(sm.u.tileIn[((3u + ky) * 20u + (tx + kx)) * 8u + c4]), w, a3);
        }
    }
    sm.dwOut4[(0u * 16u + tx) * 8u + c4] = half4(max(a0, 0.0f));
    sm.dwOut4[(1u * 16u + tx) * 8u + c4] = half4(max(a1, 0.0f));
    sm.dwOut4[(2u * 16u + tx) * 8u + c4] = half4(max(a2, 0.0f));
    sm.dwOut4[(3u * 16u + tx) * 8u + c4] = half4(max(a3, 0.0f));
    threadgroup_barrier(mem_flags::mem_threadgroup);

    simdgroup_float8x8 acc[2][4];
    #pragma unroll
    for (int r = 0; r < 2; ++r)
        #pragma unroll
        for (int j = 0; j < 4; ++j)
            acc[r][j] = make_filled_simdgroup_matrix<float, 8, 8>(0.0f);

    threadgroup const half* dBase = reinterpret_cast<threadgroup const half*>(sm.dwOut4) + sgid * 512u;
    threadgroup const half* wBase = reinterpret_cast<threadgroup const half*>(sm.pwW4);
    #pragma unroll
    for (uint kk = 0u; kk < 32u; kk += 8u) {
        simdgroup_half8x8 ma[2], mb[4];
        simdgroup_load(ma[0], dBase + kk, 32u, ulong2(0), false);
        simdgroup_load(ma[1], dBase + 256u + kk, 32u, ulong2(0), false);
        #pragma unroll
        for (int j = 0; j < 4; ++j)
            simdgroup_load(mb[j], wBase + uint(j) * 256u + kk, 32u, ulong2(0), true);
        #pragma unroll
        for (int r = 0; r < 2; ++r)
            #pragma unroll
            for (int j = 0; j < 4; ++j)
                simdgroup_multiply_accumulate(acc[r][j], ma[r], mb[j], acc[r][j]);
    }
    #pragma unroll
    for (int r = 0; r < 2; ++r)
        #pragma unroll
        for (int j = 0; j < 4; ++j)
            simdgroup_store(acc[r][j], sm.u.outTmp + sgid * 512u + uint(r) * 256u + uint(j) * 8u, 32u);
    simdgroup_barrier(mem_flags::mem_threadgroup);

    uint oy = y0 + sgid;
    if (oy < pc.H) {
        float pb = sm.pwB[lane];
        device float* dstF = reinterpret_cast<device float*>(dstRaw);
        device half*  dstH = reinterpret_cast<device half*>(dstRaw);
        for (uint px = 0u; px < 16u; ++px) {
            uint ox = x0 + px;
            if (ox < pc.W) {
                float v = sm.u.outTmp[sgid * 512u + px * 32u + lane] + pb;
                uint off = (oy * pc.W + ox) * 32u + lane;
                if (pc.out_f32) dstF[off] = v;
                else dstH[off] = half(v);
            }
        }
    }
}

kernel void dw5x5_relu_nhwc(
    device const void*   srcRaw [[buffer(0)]],
    device half4*        dstH   [[buffer(1)]],
    device const float*  dwW    [[buffer(2)]],
    device const float4* dwB4   [[buffer(3)]],
    constant Dw5PC&      pc     [[buffer(4)]],
    uint2                gid    [[threadgroup_position_in_grid]],
    uint2                ttid   [[thread_position_in_threadgroup]],
    uint2                tsize  [[threads_per_threadgroup]])
{
    uint c4 = ttid.x;
    uint x = gid.x * tsize.y + ttid.y;
    uint y0 = gid.y * 4u;
    uint C4 = pc.C >> 2;
    if (c4 >= C4 || x >= pc.W || y0 >= pc.H) return;
    device const float4* srcF = reinterpret_cast<device const float4*>(srcRaw);
    device const half4*  srcH = reinterpret_cast<device const half4*>(srcRaw);

    uint c = c4 * 4u;
    float4 b = pc.has_db ? dwB4[c4] : float4(0.0f);
    float4 a0 = b, a1 = b, a2 = b, a3 = b;
    for (int kx = 0; kx < 5; ++kx) {
        int sx = int(x) + kx - 2;
        if (sx < 0 || sx >= int(pc.W)) continue;
        float4 p[8];
        #pragma unroll
        for (int r = 0; r < 8; ++r) {
            int sy = int(y0) - 2 + r;
            if (sy >= 0 && sy < int(pc.H)) {
                uint off = (uint(sy) * pc.W + uint(sx)) * C4 + c4;
                p[r] = pc.in_f32 ? srcF[off] : float4(srcH[off]);
            } else {
                p[r] = float4(0.0f);
            }
        }
        #pragma unroll
        for (uint ky = 0u; ky < 5u; ++ky) {
            uint tap = ky * 5u + uint(kx);
            float4 w = float4(dwW[c * 25u + tap], dwW[(c + 1u) * 25u + tap],
                              dwW[(c + 2u) * 25u + tap], dwW[(c + 3u) * 25u + tap]);
            a0 = fma(p[ky + 0u], w, a0);
            a1 = fma(p[ky + 1u], w, a1);
            a2 = fma(p[ky + 2u], w, a2);
            a3 = fma(p[ky + 3u], w, a3);
        }
    }
    dstH[(y0 * pc.W + x) * C4 + c4] = half4(max(a0, 0.0f));
    if (y0 + 1u < pc.H) dstH[((y0 + 1u) * pc.W + x) * C4 + c4] = half4(max(a1, 0.0f));
    if (y0 + 2u < pc.H) dstH[((y0 + 2u) * pc.W + x) * C4 + c4] = half4(max(a2, 0.0f));
    if (y0 + 3u < pc.H) dstH[((y0 + 3u) * pc.W + x) * C4 + c4] = half4(max(a3, 0.0f));
}

struct PwScratch {
    union {
        struct {
            half4 sA4[64 * 8];
            half4 sB4[64 * 8];
        } ab;
        float sBuf[64 * 68];
    } u;
    float sBias[64];
};

kernel void pw_gemm_f16(
    device const half4*  src4   [[buffer(0)]],
    device void*         dstRaw [[buffer(1)]],
    device const half4*  pwW4   [[buffer(2)]],
    device const float*  pwB    [[buffer(3)]],
    constant PwPC&       pc     [[buffer(4)]],
    uint2                gid    [[threadgroup_position_in_grid]],
    uint                 tid    [[thread_index_in_threadgroup]],
    uint                 sgid   [[simdgroup_index_in_threadgroup]])
{
    threadgroup PwScratch sm;
    const uint n0 = gid.x * 64u;
    const uint m0 = gid.y * 64u;
    const uint sgy = sgid >> 1;
    const uint sgx = sgid & 1u;
    const uint C4 = pc.C >> 2;

    if (tid < 64u) sm.sBias[tid] = pc.has_pb ? pwB[n0 + tid] : 0.0f;

    simdgroup_float8x8 acc[4][4];
    #pragma unroll
    for (int r = 0; r < 4; ++r)
        #pragma unroll
        for (int c = 0; c < 4; ++c)
            acc[r][c] = make_filled_simdgroup_matrix<float, 8, 8>(0.0f);

    threadgroup const half* sA = reinterpret_cast<threadgroup const half*>(sm.u.ab.sA4);
    threadgroup const half* sB = reinterpret_cast<threadgroup const half*>(sm.u.ab.sB4);
    for (uint k0 = 0u; k0 < pc.C; k0 += 32u) {
        uint k4 = k0 >> 2;
        #pragma unroll
        for (uint p = 0u; p < 4u; ++p) {
            uint e = tid + p * 128u;
            uint row = e >> 3;
            uint kc = e & 7u;
            uint mi = m0 + row;
            sm.u.ab.sA4[e] = (mi < pc.M) ? src4[mi * C4 + k4 + kc] : half4(0.0h);
            uint ni = n0 + row;
            sm.u.ab.sB4[e] = pwW4[ni * C4 + k4 + kc];
        }
        threadgroup_barrier(mem_flags::mem_threadgroup);

        #pragma unroll
        for (uint kk = 0u; kk < 32u; kk += 8u) {
            simdgroup_half8x8 ma[4], mb[4];
            #pragma unroll
            for (int r = 0; r < 4; ++r)
                simdgroup_load(ma[r], sA + (sgy * 32u + uint(r) * 8u) * 32u + kk, 32u, ulong2(0), false);
            #pragma unroll
            for (int c = 0; c < 4; ++c)
                simdgroup_load(mb[c], sB + (sgx * 32u + uint(c) * 8u) * 32u + kk, 32u, ulong2(0), true);
            #pragma unroll
            for (int r = 0; r < 4; ++r)
                #pragma unroll
                for (int c = 0; c < 4; ++c)
                    simdgroup_multiply_accumulate(acc[r][c], ma[r], mb[c], acc[r][c]);
        }
        threadgroup_barrier(mem_flags::mem_threadgroup);
    }

    #pragma unroll
    for (int r = 0; r < 4; ++r)
        #pragma unroll
        for (int c = 0; c < 4; ++c)
            simdgroup_store(acc[r][c],
                            sm.u.sBuf + (sgy * 32u + uint(r) * 8u) * 68u + (sgx * 32u + uint(c) * 8u),
                            68u);
    threadgroup_barrier(mem_flags::mem_threadgroup);

    uint myRow = tid >> 1;
    uint myHalf = tid & 1u;
    uint mi = m0 + myRow;
    if (mi < pc.M) {
        uint cOff = myHalf * 32u;
        device float4* dstF = reinterpret_cast<device float4*>(dstRaw);
        device half4*  dstH = reinterpret_cast<device half4*>(dstRaw);
        threadgroup const float* rp = sm.u.sBuf + myRow * 68u + cOff;
        threadgroup const float* bp = sm.sBias + cOff;
        uint base4 = mi * C4 + ((n0 + cOff) >> 2);
        #pragma unroll
        for (uint j = 0u; j < 8u; ++j) {
            float4 v = float4(rp[j * 4u + 0u] + bp[j * 4u + 0u],
                              rp[j * 4u + 1u] + bp[j * 4u + 1u],
                              rp[j * 4u + 2u] + bp[j * 4u + 2u],
                              rp[j * 4u + 3u] + bp[j * 4u + 3u]);
            if (pc.out_f32) dstF[base4 + j] = v;
            else dstH[base4 + j] = half4(v);
        }
    }
}
)MSL";

struct RefinerMetalState {
    uint64_t generation = 0;
    bool tried = false, ok = false;
    id<MTLComputePipelineState> pso_c32 = nil;
    id<MTLComputePipelineState> pso_dw = nil;
    id<MTLComputePipelineState> pso_pw = nil;
    id<MTLBuffer> scratch = nil;
    id<MTLBuffer> dummy = nil;
};

RefinerMetalState& refiner_metal() {
    static RefinerMetalState s;
    const uint64_t gen = vk::Context::generation();
    if (s.tried && s.generation == gen) return s;
    s = RefinerMetalState{};
    s.generation = gen;
    s.tried = true;
    id<MTLDevice> dev = vk::metal::device();
    if (!dev) return s;
    NSError* err = nil;
    MTLCompileOptions* opts = [MTLCompileOptions new];
    if (@available(macOS 15.0, *)) opts.mathMode = MTLMathModeFast;
    id<MTLLibrary> lib = [dev newLibraryWithSource:[NSString stringWithUTF8String:kRefinerMsl]
                                           options:opts
                                             error:&err];
    if (!lib) {
        NN_LOG_WARN("metal: refiner MSL compile failed: %s\n",
                    err ? err.localizedDescription.UTF8String : "unknown");
        return s;
    }
    auto make_pso = [&](NSString* name) -> id<MTLComputePipelineState> {
        id<MTLFunction> fn = [lib newFunctionWithName:name];
        if (!fn) return nil;
        NSError* pe = nil;
        return [dev newComputePipelineStateWithFunction:fn error:&pe];
    };
    s.pso_c32 = make_pso(@"dw5x5_pw_c32_fused");
    s.pso_dw = make_pso(@"dw5x5_relu_nhwc");
    s.pso_pw = make_pso(@"pw_gemm_f16");
    s.dummy = [dev newBufferWithLength:256 options:MTLResourceStorageModePrivate];
    s.ok = s.pso_c32 && s.pso_dw && s.pso_pw && s.dummy;
    return s;
}

bool run_refiner_metal_native(const Tensor& out, const Tensor& in,
                              const DepthwisePointwiseBlock* blocks, int count,
                              int64_t H, int64_t W, int64_t C) {
    RefinerMetalState& st = refiner_metal();
    if (!st.ok) return false;
    const int64_t n = H * W * C, dw_n = C * 25, pw_n = C * C;
    const vk::metal::Range r_in = vk::metal::resolve(in.ptr, (uint64_t)n * 4, "dwpw in");
    const vk::metal::Range r_out = vk::metal::resolve(out.ptr, (uint64_t)n * 4, "dwpw out");
    if ((r_in.offset & 15) != 0 || (r_out.offset & 15) != 0) return false;
    const NSUInteger need = (NSUInteger)((uint64_t)n * 2);
    if (!st.scratch || st.scratch.length < need) {
        st.scratch = [vk::metal::device() newBufferWithLength:need
                                                     options:MTLResourceStorageModePrivate];
        if (!st.scratch) return false;
    }
    struct BlockRanges {
        vk::metal::Range dw, db, pw, pb;
        bool has_db = false, has_pb = false;
    };
    std::vector<BlockRanges> br((size_t)count);
    for (int i = 0; i < count; ++i) {
        const auto& b = blocks[i];
        br[(size_t)i].dw = vk::metal::resolve(b.dw_weight.ptr, (uint64_t)dw_n * 4, "dwpw dw");
        br[(size_t)i].pw = vk::metal::resolve(b.pw_weight.ptr, (uint64_t)pw_n * 2, "dwpw pw");
        if ((br[(size_t)i].pw.offset & 15) != 0) return false;
        if (b.dw_bias.valid()) {
            br[(size_t)i].db = vk::metal::resolve(b.dw_bias.ptr, (uint64_t)C * 4, "dwpw db");
            if ((br[(size_t)i].db.offset & 15) != 0) return false;
            br[(size_t)i].has_db = true;
        }
        if (b.pw_bias.valid()) {
            br[(size_t)i].pb = vk::metal::resolve(b.pw_bias.ptr, (uint64_t)C * 4, "dwpw pb");
            br[(size_t)i].has_pb = true;
        }
    }
    MPSCommandBuffer* cb = vk::metal::section(2.0 * count * H * W * C * (25.0 + C));
    id<MTLComputeCommandEncoder> enc = [cb computeCommandEncoder];
    if (!enc) return false;
    if (C == 32) {
        struct DwPw32PC { uint32_t H, W, in_f32, out_f32, has_db, has_pb; };
        [enc setComputePipelineState:st.pso_c32];
        const MTLSize grid = MTLSizeMake((NSUInteger)((W + 15) / 16), (NSUInteger)((H + 3) / 4), 1);
        const MTLSize tg = MTLSizeMake(128, 1, 1);
        // Ensure final block reads from scratch (`A`) so writing f32 to `out` never aliases.
        bool write_out_buf = (count & 1) != 0;
        id<MTLBuffer> cur_buf = r_in.buffer;
        NSUInteger cur_off = r_in.offset;
        for (int i = 0; i < count; ++i) {
            const bool first = (i == 0), last = (i + 1 == count);
            id<MTLBuffer> dst_buf = last ? r_out.buffer : (write_out_buf ? r_out.buffer : st.scratch);
            NSUInteger dst_off = last ? r_out.offset : (write_out_buf ? r_out.offset : 0);
            DwPw32PC pc{(uint32_t)H, (uint32_t)W, first ? 1u : 0u, last ? 1u : 0u,
                        br[(size_t)i].has_db ? 1u : 0u, br[(size_t)i].has_pb ? 1u : 0u};
            [enc setBuffer:cur_buf offset:cur_off atIndex:0];
            [enc setBuffer:dst_buf offset:dst_off atIndex:1];
            [enc setBuffer:br[(size_t)i].dw.buffer offset:br[(size_t)i].dw.offset atIndex:2];
            [enc setBuffer:br[(size_t)i].has_db ? br[(size_t)i].db.buffer : st.dummy
                    offset:br[(size_t)i].has_db ? br[(size_t)i].db.offset : 0 atIndex:3];
            [enc setBuffer:br[(size_t)i].pw.buffer offset:br[(size_t)i].pw.offset atIndex:4];
            [enc setBuffer:br[(size_t)i].has_pb ? br[(size_t)i].pb.buffer : st.dummy
                    offset:br[(size_t)i].has_pb ? br[(size_t)i].pb.offset : 0 atIndex:5];
            [enc setBytes:&pc length:sizeof pc atIndex:6];
            [enc dispatchThreadgroups:grid threadsPerThreadgroup:tg];
            if (!last) [enc memoryBarrierWithScope:MTLBarrierScopeBuffers];
            cur_buf = dst_buf;
            cur_off = dst_off;
            write_out_buf = !write_out_buf;
        }
    } else {
        struct Dw5PC { uint32_t H, W, C, in_f32, has_db; };
        struct PwPC  { uint32_t M, C, out_f32, has_pb; };
        const NSUInteger c4 = (NSUInteger)(C / 4);
        const NSUInteger dw_ty = 128 / c4;
        const MTLSize dw_grid = MTLSizeMake((NSUInteger)((W + (int64_t)dw_ty - 1) / (int64_t)dw_ty),
                                            (NSUInteger)((H + 3) / 4), 1);
        const MTLSize dw_tg = MTLSizeMake(c4, dw_ty, 1);
        const uint32_t M = (uint32_t)(H * W);
        const MTLSize pw_grid = MTLSizeMake((NSUInteger)(C / 64), (NSUInteger)((M + 63) / 64), 1);
        const MTLSize pw_tg = MTLSizeMake(128, 1, 1);
        for (int i = 0; i < count; ++i) {
            const bool first = (i == 0), last = (i + 1 == count);
            Dw5PC dpc{(uint32_t)H, (uint32_t)W, (uint32_t)C, first ? 1u : 0u,
                      br[(size_t)i].has_db ? 1u : 0u};
            [enc setComputePipelineState:st.pso_dw];
            [enc setBuffer:first ? r_in.buffer : r_out.buffer
                    offset:first ? r_in.offset : r_out.offset atIndex:0];
            [enc setBuffer:st.scratch offset:0 atIndex:1];
            [enc setBuffer:br[(size_t)i].dw.buffer offset:br[(size_t)i].dw.offset atIndex:2];
            [enc setBuffer:br[(size_t)i].has_db ? br[(size_t)i].db.buffer : st.dummy
                    offset:br[(size_t)i].has_db ? br[(size_t)i].db.offset : 0 atIndex:3];
            [enc setBytes:&dpc length:sizeof dpc atIndex:4];
            [enc dispatchThreadgroups:dw_grid threadsPerThreadgroup:dw_tg];
            [enc memoryBarrierWithScope:MTLBarrierScopeBuffers];

            PwPC ppc{M, (uint32_t)C, last ? 1u : 0u, br[(size_t)i].has_pb ? 1u : 0u};
            [enc setComputePipelineState:st.pso_pw];
            [enc setBuffer:st.scratch offset:0 atIndex:0];
            [enc setBuffer:r_out.buffer offset:r_out.offset atIndex:1];
            [enc setBuffer:br[(size_t)i].pw.buffer offset:br[(size_t)i].pw.offset atIndex:2];
            [enc setBuffer:br[(size_t)i].has_pb ? br[(size_t)i].pb.buffer : st.dummy
                    offset:br[(size_t)i].has_pb ? br[(size_t)i].pb.offset : 0 atIndex:3];
            [enc setBytes:&ppc length:sizeof ppc atIndex:4];
            [enc dispatchThreadgroups:pw_grid threadsPerThreadgroup:pw_tg];
            if (!last) [enc memoryBarrierWithScope:MTLBarrierScopeBuffers];
        }
    }
    [enc endEncoding];
    g_counts.conv += (uint64_t)count;
    g_counts.gemm += (uint64_t)count;
    return true;
}

// n = -1 leaves the length to each encode.
MPSGraphTensor* input(MPSGraph* g, NSMutableArray<MPSGraphTensor*>* ins,
                      NSMutableDictionary<MPSGraphTensor*, MPSGraphShapedType*>* feeds,
                      int64_t n, MPSDataType t) {
    MPSGraphTensor* p = [g placeholderWithShape:@[@(n)] dataType:t name:nil];
    feeds[p] = [[MPSGraphShapedType alloc] initWithShape:@[@(n)] dataType:t];
    [ins addObject:p];
    return p;
}

Graph compile(MPSGraph* g, NSArray<MPSGraphTensor*>* ins,
              NSDictionary<MPSGraphTensor*, MPSGraphShapedType*>* feeds, MPSGraphTensor* y) {
    Graph r;
    r.generation = vk::Context::generation();
    MPSGraphDevice* dev = [MPSGraphDevice deviceWithMTLDevice:vk::metal::device()];
    r.exe = [g compileWithDevice:dev feeds:feeds targetTensors:@[y] targetOperations:nil
            compilationDescriptor:nil];
    NN_CHECK(r.exe && r.exe.feedTensors.count == ins.count, "metal: graph compile failed");
    ++g_counts.compiles;
    for (MPSGraphTensor* f in r.exe.feedTensors) {
        const NSUInteger i = [ins indexOfObjectIdenticalTo:f];
        NN_CHECK(i != NSNotFound, "metal: compiled graph has a feed it was not given");
        r.order.push_back((int)i);
    }
    return r;
}

MPSDataType mps_type(DType t) {
    return t == DType::F16 ? MPSDataTypeFloat16 : MPSDataTypeFloat32;
}

// A tensor's bytes as a 1-D NDArray over the MTLBuffer behind them.
MPSGraphTensorData* wrap(const Tensor& t, int64_t n, const char* what) {
    const vk::metal::Range r = vk::metal::resolve(t.ptr, (uint64_t)n * dtype_size(t.dtype), what);
    MPSNDArrayDescriptor* d = [MPSNDArrayDescriptor descriptorWithDataType:mps_type(t.dtype)
                                                                     shape:@[@(n)]];
    MPSNDArray* a = nil;
    if (@available(macOS 15.0, *))
        a = [[MPSNDArray alloc] initWithBuffer:r.buffer offset:r.offset descriptor:d];
    NN_CHECK(a, "metal: no NDArray over %s", what);
    return [[MPSGraphTensorData alloc] initWithMPSNDArray:a];
}

bool overlaps(const Tensor& a, int64_t an, const Tensor& b, int64_t bn) {
    if (!a.valid() || !b.valid()) return false;
    const uint64_t a1 = a.ptr + (uint64_t)an * dtype_size(a.dtype);
    const uint64_t b1 = b.ptr + (uint64_t)bn * dtype_size(b.dtype);
    return a.ptr < b1 && b.ptr < a1;
}

// MPSGraph says nothing about a result aliasing an input, so an in-place op
// (the residual FFN) writes a graph-owned result and copies it out.
void run(const Graph& g, const std::vector<MPSGraphTensorData*>& ins, const Tensor& out,
         int64_t out_n, bool in_place, double work) {
    NSMutableArray<MPSGraphTensorData*>* feed = [NSMutableArray arrayWithCapacity:ins.size()];
    for (int i : g.order) [feed addObject:ins[(size_t)i]];
    MPSGraphTensorData* res = in_place ? nil : wrap(out, out_n, "output");
    const vk::metal::Range r = vk::metal::resolve(out.ptr, (uint64_t)out_n * 4, "output");
    std::string err;
    @try {
        MPSCommandBuffer* cb = vk::metal::section(work);
        if (!in_place) {
            [g.exe encodeToCommandBuffer:cb inputsArray:feed resultsArray:@[res]
                     executionDescriptor:nil];
        } else {
            NSArray<MPSGraphTensorData*>* tmp = [g.exe encodeToCommandBuffer:cb inputsArray:feed
                                                                resultsArray:nil
                                                         executionDescriptor:nil];
            [tmp[0].mpsndarray exportDataWithCommandBuffer:cb toBuffer:r.buffer
                                       destinationDataType:MPSDataTypeFloat32 offset:r.offset
                                                rowStrides:nil];
        }
    } @catch (NSException* e) {
        err = e.reason ? e.reason.UTF8String : "unknown";
    }
    NN_CHECK(err.empty(), "metal: MPSGraph encode failed: %s", err.c_str());
}

MPSGraphTensor* activate(MPSGraph* g, MPSGraphTensor* y, Act act,
                         MPSDataType dt = MPSDataTypeFloat32) {
    auto c = [&](double v) { return [g constantWithScalar:v dataType:dt]; };
    switch (act) {
        case Act::None: return y;
        case Act::Relu: return [g reLUWithTensor:y name:nil];
        case Act::Sigmoid: return [g sigmoidWithTensor:y name:nil];
        case Act::Tanh: return [g tanhWithTensor:y name:nil];
        case Act::Exp: return [g exponentWithTensor:y name:nil];
        case Act::Silu:
            return [g multiplicationWithPrimaryTensor:y
                                      secondaryTensor:[g sigmoidWithTensor:y name:nil] name:nil];
        case Act::GeluErf: {
            MPSGraphTensor* e = [g erfWithTensor:[g multiplicationWithPrimaryTensor:y
                                                                     secondaryTensor:c(0.70710678118654752)
                                                                                name:nil]
                                           name:nil];
            MPSGraphTensor* h = [g multiplicationWithPrimaryTensor:y secondaryTensor:c(0.5) name:nil];
            return [g multiplicationWithPrimaryTensor:h
                                      secondaryTensor:[g additionWithPrimaryTensor:e
                                                                   secondaryTensor:c(1.0) name:nil]
                                                 name:nil];
        }
        case Act::GeluTanh: {
            MPSGraphTensor* y3 = [g multiplicationWithPrimaryTensor:
                                        [g multiplicationWithPrimaryTensor:y secondaryTensor:y name:nil]
                                                    secondaryTensor:y name:nil];
            MPSGraphTensor* in = [g multiplicationWithPrimaryTensor:
                                        [g additionWithPrimaryTensor:y
                                                     secondaryTensor:[g multiplicationWithPrimaryTensor:y3
                                                                                        secondaryTensor:c(0.044715)
                                                                                                   name:nil]
                                                                name:nil]
                                                    secondaryTensor:c(0.7978845608028654) name:nil];
            MPSGraphTensor* h = [g multiplicationWithPrimaryTensor:y secondaryTensor:c(0.5) name:nil];
            return [g multiplicationWithPrimaryTensor:h
                                      secondaryTensor:[g additionWithPrimaryTensor:[g tanhWithTensor:in name:nil]
                                                                   secondaryTensor:c(1.0) name:nil]
                                                 name:nil];
        }
        default: return nil;
    }
}

bool act_supported(Act a) {
    switch (a) {
        case Act::None: case Act::Relu: case Act::Sigmoid: case Act::Tanh: case Act::Exp:
        case Act::Silu: case Act::GeluErf: case Act::GeluTanh: return true;
        default: return false;
    }
}

bool usable() { return requested() && vk::metal::available(); }

}  // namespace

bool metal_enabled() { return usable(); }

void set_metal_enabled(bool on) { g_metal_override = on ? 1 : 0; }

std::string metal_status() {
    const int e = env_request();
    std::string asked = g_metal_override >= 0 ? "set_metal_enabled"
                        : e < 0             ? "default"
                                            : std::string("SS_NN_METAL=") + (e ? "1" : "0");
    if (!requested()) return "off (" + asked + ")";
    if (!vk::metal::available()) return "off: " + vk::metal::reason() + " (" + asked + ")";
    return "on (" + asked + ")" + (g_fp16 ? ", fp16 tier" : ", fp32");
}

MetalCounts metal_counts() {
    MetalCounts c = g_counts;
    const vk::metal::Stats s = vk::metal::stats();
    c.sections = s.sections;
    c.rotations = s.rotations;
    return c;
}

void metal_shutdown() {
    @autoreleasepool {
        Cache& c = cache();
        c.map.clear();
        c.order.clear();
    }
}

Fp16Scope::Fp16Scope(bool on) : prev_(g_fp16) { g_fp16 = g_fp16 || on; }
Fp16Scope::~Fp16Scope() { g_fp16 = prev_; }
bool fp16_active() { return g_fp16; }

bool metal_attention(const Tensor& out, const Tensor& q, const Tensor& k, const Tensor& v,
                     int64_t nq, int64_t nk, const AttnOpts& o) {
    const int64_t dim = (int64_t)o.n_heads * o.head_dim;
    auto packed = [&](int64_t s) { return s == 0 || s == dim; };
    const bool is_packed = packed(o.q_stride) && packed(o.k_stride) && packed(o.v_stride);
    const bool is_fused_qkv =
        !is_packed && nq == nk && o.q_stride == 3 * dim && o.k_stride == 3 * dim &&
        o.v_stride == 3 * dim && k.ptr == q.ptr + (uint64_t)dim * 4 &&
        v.ptr == q.ptr + (uint64_t)(2 * dim) * 4;
    // MPS's SDPA (macOS 26.6) aborts the process at head dim 96 ("exceeds available
    // stack space") and is wrong at 256 (rel L2 0.24 on 100 tokens; nn_ops_test).
    const bool pow2 = o.head_dim >= 16 && o.head_dim <= 128 && (o.head_dim & (o.head_dim - 1)) == 0;
    // A single score (B*H*nq*nk == 1) aborts MPSGraph's compiler ("MLIR pass
    // manager failed"), uncatchably; the probe in nn_ops_test --probe-attn maps the rest.
    if (!pow2 || (int64_t)o.batch * o.n_heads * nq * nk == 1) return false;
    if (o.bias_mode != AttnBias::None || (!is_packed && !is_fused_qkv) || !packed(o.out_stride) ||
        q.dtype != DType::F32 || k.dtype != DType::F32 || v.dtype != DType::F32 ||
        out.dtype != DType::F32 || !usable())
        return false;
    @autoreleasepool {
        const float scale = o.scale > 0.0f ? o.scale : 1.0f / std::sqrt((float)o.head_dim);
        const bool half = g_fp16;
        const int64_t B = o.batch, H = o.n_heads, D = o.head_dim;
        char key[160];
        std::snprintf(key, sizeof key, "attn %lld %lld %lld %lld %lld %a %d %d", (long long)B,
                      (long long)nq, (long long)nk, (long long)H, (long long)D, scale, half,
                      is_fused_qkv ? 1 : 0);
        Graph& gr = cached(key);
        if (!gr.exe || gr.generation != vk::Context::generation()) {
            MPSGraph* g = [MPSGraph new];
            NSMutableArray<MPSGraphTensor*>* ins = [NSMutableArray array];
            NSMutableDictionary<MPSGraphTensor*, MPSGraphShapedType*>* feeds =
                [NSMutableDictionary dictionary];
            MPSGraphTensor* tq = nil;
            MPSGraphTensor* tk = nil;
            MPSGraphTensor* tv = nil;
            if (is_fused_qkv) {
                MPSGraphTensor* qkv = input(g, ins, feeds, B * nq * 3 * dim, MPSDataTypeFloat32);
                qkv = [g reshapeTensor:qkv withShape:@[@(B), @(nq), @3, @(H), @(D)] name:nil];
                if (half) qkv = [g castTensor:qkv toType:MPSDataTypeFloat16 name:nil];
                auto part = [&](NSInteger idx) {
                    MPSGraphTensor* s = [g sliceTensor:qkv dimension:2 start:idx length:1 name:nil];
                    s = [g reshapeTensor:s withShape:@[@(B), @(nq), @(H), @(D)] name:nil];
                    return [g transposeTensor:s dimension:1 withDimension:2 name:nil];
                };
                tq = part(0);
                tk = part(1);
                tv = part(2);
            } else {
                auto heads = [&](int64_t n) {
                    MPSGraphTensor* t = input(g, ins, feeds, B * n * dim, MPSDataTypeFloat32);
                    t = [g reshapeTensor:t withShape:@[@(B), @(n), @(H), @(D)] name:nil];
                    t = [g transposeTensor:t dimension:1 withDimension:2 name:nil];
                    return half ? [g castTensor:t toType:MPSDataTypeFloat16 name:nil] : t;
                };
                tq = heads(nq);
                tk = heads(nk);
                tv = heads(nk);
            }
            MPSGraphTensor* y = nil;
            if (@available(macOS 15.0, *))
                y = [g scaledDotProductAttentionWithQueryTensor:tq keyTensor:tk valueTensor:tv
                                                          scale:scale name:nil];
            if (half) y = [g castTensor:y toType:MPSDataTypeFloat32 name:nil];
            y = [g transposeTensor:y dimension:1 withDimension:2 name:nil];
            y = [g reshapeTensor:y withShape:@[@(B * nq * dim)] name:nil];
            gr = compile(g, ins, feeds, y);
        }
        std::vector<MPSGraphTensorData*> ins;
        bool in_place = false;
        if (is_fused_qkv) {
            ins.push_back(wrap(q, B * nq * 3 * dim, "attention qkv"));
            in_place = overlaps(out, B * nq * dim, q, B * nq * 3 * dim);
        } else {
            ins = {wrap(q, B * nq * dim, "attention q"), wrap(k, B * nk * dim, "attention k"),
                   wrap(v, B * nk * dim, "attention v")};
            in_place = overlaps(out, B * nq * dim, q, B * nq * dim) ||
                       overlaps(out, B * nq * dim, k, B * nk * dim) ||
                       overlaps(out, B * nq * dim, v, B * nk * dim);
        }
        run(gr, ins, out, B * nq * dim, in_place, 4.0 * B * H * (double)nq * nk * D);
        ++g_counts.attention;
    }
    return true;
}

bool metal_gemm(const Tensor& out, const Tensor& x, const Tensor& w_in, const Tensor& bias,
                const Tensor& residual, Act act, float alpha, int64_t x_row_stride,
                float x_scale) {
    const Tensor w = w_in.asMatrix();
    const int64_t M = out.rows(), N = out.cols(), K = w.cols();
    const bool big_enough =
        (M >= kMinGemmEdge && N >= kMinGemmEdge) ||
        (M >= 512 && N >= 16 && K >= 16 && M * N >= kMinGemmEdge * kMinGemmEdge);
    if (!big_enough || x.dtype != DType::F32 ||
        out.dtype != DType::F32 || (x_row_stride > 0 && x_row_stride != K) ||
        (bias.valid() && bias.dtype != DType::F32) ||
        (residual.valid() && residual.dtype != DType::F32) || !act_supported(act) || !usable())
        return false;
    @autoreleasepool {
        const bool half = g_fp16;
        char key[160];
        // M is left dynamic: the readout's row counts follow the keypoint count.
        // x_scale matters only where x is rounded to fp16, as in the Vulkan kernels.
        const float xs = half ? x_scale : 1.0f;
        std::snprintf(key, sizeof key, "gemm %lld %lld %d %d %d %d %a %a %d",
                      (long long)N, (long long)K, (int)w.dtype, bias.valid(), residual.valid(),
                      (int)act, alpha, xs, half);
        Graph& gr = cached(key);
        if (!gr.exe || gr.generation != vk::Context::generation()) {
            MPSGraph* g = [MPSGraph new];
            NSMutableArray<MPSGraphTensor*>* ins = [NSMutableArray array];
            NSMutableDictionary<MPSGraphTensor*, MPSGraphShapedType*>* feeds =
                [NSMutableDictionary dictionary];
            const MPSDataType op = half ? MPSDataTypeFloat16 : MPSDataTypeFloat32;
            MPSGraphTensor* tx = input(g, ins, feeds, -1, MPSDataTypeFloat32);
            MPSGraphTensor* tw = input(g, ins, feeds, N * K, mps_type(w.dtype));
            tx = [g reshapeTensor:tx withShape:@[@-1, @(K)] name:nil];
            tw = [g reshapeTensor:tw withShape:@[@(N), @(K)] name:nil];
            auto scalar = [&](double v) { return [g constantWithScalar:v dataType:MPSDataTypeFloat32]; };
            if (xs != 1.0f) tx = [g multiplicationWithPrimaryTensor:tx secondaryTensor:scalar(xs) name:nil];
            if (op != MPSDataTypeFloat32) tx = [g castTensor:tx toType:op name:nil];
            if (mps_type(w.dtype) != op) tw = [g castTensor:tw toType:op name:nil];
            MPSGraphTensor* y = [g matrixMultiplicationWithPrimaryTensor:tx
                                                         secondaryTensor:[g transposeTensor:tw dimension:0
                                                                                withDimension:1 name:nil]
                                                                    name:nil];
            if (half) y = [g castTensor:y toType:MPSDataTypeFloat32 name:nil];
            if (xs != 1.0f) y = [g multiplicationWithPrimaryTensor:y secondaryTensor:scalar(1.0 / xs) name:nil];
            if (alpha != 1.0f)
                y = [g multiplicationWithPrimaryTensor:y
                                       secondaryTensor:[g constantWithScalar:alpha
                                                                    dataType:MPSDataTypeFloat32]
                                                  name:nil];
            if (bias.valid()) {
                MPSGraphTensor* tb = input(g, ins, feeds, N, MPSDataTypeFloat32);
                y = [g additionWithPrimaryTensor:y
                                 secondaryTensor:[g reshapeTensor:tb withShape:@[@1, @(N)] name:nil]
                                            name:nil];
            }
            if (residual.valid()) {
                MPSGraphTensor* tr = input(g, ins, feeds, -1, MPSDataTypeFloat32);
                y = [g additionWithPrimaryTensor:y
                                 secondaryTensor:[g reshapeTensor:tr withShape:@[@-1, @(N)] name:nil]
                                            name:nil];
            }
            y = activate(g, y, act);
            y = [g reshapeTensor:y withShape:@[@-1] name:nil];
            gr = compile(g, ins, feeds, y);
        }
        std::vector<MPSGraphTensorData*> ins{wrap(x, M * K, "gemm x"), wrap(w, N * K, "gemm w")};
        if (bias.valid()) ins.push_back(wrap(bias, N, "gemm bias"));
        if (residual.valid()) ins.push_back(wrap(residual, M * N, "gemm residual"));
        const bool in_place = overlaps(out, M * N, x, M * K) || overlaps(out, M * N, w, N * K) ||
                              overlaps(out, M * N, bias, N) ||
                              overlaps(out, M * N, residual, M * N);
        run(gr, ins, out, M * N, in_place, 2.0 * M * N * K);
        ++g_counts.gemm;
    }
    return true;
}

bool metal_conv2d(const Tensor& out, const Tensor& in, const Tensor& w_in, int kh, int kw,
                  const ConvOpts& o) {
    const int64_t Hi = in.shape[0], Wi = in.shape[1], Ci = in.shape[2];
    const int64_t Ho = out.shape[0], Wo = out.shape[1], Co = out.shape[2];
    if (o.pad_replicate || kh <= 0 || kw <= 0 || o.stride_x <= 0 || o.stride_y <= 0 ||
        o.pad_x < 0 || o.pad_y < 0 || Hi <= 0 || Wi <= 0 || Ho <= 0 || Wo <= 0 || Ci <= 0 ||
        Co <= 0)
        return false;
    if ((Hi + 2 * o.pad_y - kh) / o.stride_y + 1 != Ho ||
        (Wi + 2 * o.pad_x - kw) / o.stride_x + 1 != Wo)
        return false;
    if (in.dtype != DType::F32 || out.dtype != DType::F32 ||
        (w_in.dtype != DType::F32 && w_in.dtype != DType::F16) ||
        (o.bias.valid() && o.bias.dtype != DType::F32) ||
        (o.residual.valid() && o.residual.dtype != DType::F32) || !act_supported(o.act) ||
        !usable())
        return false;
    const Tensor w = w_in.asMatrix();
    const int64_t in_n = Hi * Wi * Ci, w_n = Co * Ci * kh * kw, out_n = Ho * Wo * Co;
    @autoreleasepool {
        const bool half = g_fp16;
        char key[200];
        std::snprintf(key, sizeof key, "conv %lld %lld %lld %lld %d %d %d %d %d %d %d %d %d %d %d",
                      (long long)Hi, (long long)Wi, (long long)Ci, (long long)Co, kh, kw,
                      o.stride_y, o.stride_x, o.pad_y, o.pad_x, (int)w.dtype, o.bias.valid(),
                      o.residual.valid(), (int)o.act, half);
        Graph& gr = cached(key);
        if (!gr.exe || gr.generation != vk::Context::generation()) {
            MPSGraph* g = [MPSGraph new];
            NSMutableArray<MPSGraphTensor*>* ins = [NSMutableArray array];
            NSMutableDictionary<MPSGraphTensor*, MPSGraphShapedType*>* feeds =
                [NSMutableDictionary dictionary];
            const MPSDataType op = half ? MPSDataTypeFloat16 : MPSDataTypeFloat32;
            MPSGraphTensor* tx = input(g, ins, feeds, in_n, MPSDataTypeFloat32);
            MPSGraphTensor* tw = input(g, ins, feeds, w_n, mps_type(w.dtype));
            tx = [g reshapeTensor:tx withShape:@[@1, @(Hi), @(Wi), @(Ci)] name:nil];
            tw = [g reshapeTensor:tw withShape:@[@(Co), @(Ci), @(kh), @(kw)] name:nil];
            if (op != MPSDataTypeFloat32) tx = [g castTensor:tx toType:op name:nil];
            if (mps_type(w.dtype) != op) tw = [g castTensor:tw toType:op name:nil];
            MPSGraphConvolution2DOpDescriptor* desc = [MPSGraphConvolution2DOpDescriptor
                descriptorWithStrideInX:(NSUInteger)o.stride_x
                              strideInY:(NSUInteger)o.stride_y
                        dilationRateInX:1
                        dilationRateInY:1
                                 groups:1
                            paddingLeft:(NSUInteger)o.pad_x
                           paddingRight:(NSUInteger)o.pad_x
                             paddingTop:(NSUInteger)o.pad_y
                          paddingBottom:(NSUInteger)o.pad_y
                           paddingStyle:MPSGraphPaddingStyleExplicit
                             dataLayout:MPSGraphTensorNamedDataLayoutNHWC
                          weightsLayout:MPSGraphTensorNamedDataLayoutOIHW];
            MPSGraphTensor* y = [g convolution2DWithSourceTensor:tx
                                                   weightsTensor:tw
                                                      descriptor:desc
                                                            name:nil];
            if (half) y = [g castTensor:y toType:MPSDataTypeFloat32 name:nil];
            if (o.bias.valid()) {
                MPSGraphTensor* tb = input(g, ins, feeds, Co, MPSDataTypeFloat32);
                y = [g additionWithPrimaryTensor:y
                                 secondaryTensor:[g reshapeTensor:tb
                                                        withShape:@[@1, @1, @1, @(Co)]
                                                             name:nil]
                                            name:nil];
            }
            if (o.residual.valid()) {
                MPSGraphTensor* tr = input(g, ins, feeds, out_n, MPSDataTypeFloat32);
                y = [g additionWithPrimaryTensor:y
                                 secondaryTensor:[g reshapeTensor:tr
                                                        withShape:@[@1, @(Ho), @(Wo), @(Co)]
                                                             name:nil]
                                            name:nil];
            }
            y = activate(g, y, o.act);
            y = [g reshapeTensor:y withShape:@[@(out_n)] name:nil];
            gr = compile(g, ins, feeds, y);
        }
        std::vector<MPSGraphTensorData*> ins{wrap(in, in_n, "conv x"), wrap(w, w_n, "conv w")};
        if (o.bias.valid()) ins.push_back(wrap(o.bias, Co, "conv bias"));
        if (o.residual.valid()) ins.push_back(wrap(o.residual, out_n, "conv residual"));
        const bool in_place = overlaps(out, out_n, in, in_n) || overlaps(out, out_n, w, w_n) ||
                              overlaps(out, out_n, o.bias, Co) ||
                              overlaps(out, out_n, o.residual, out_n);
        run(gr, ins, out, out_n, in_place, 2.0 * Ho * Wo * Co * Ci * kh * kw);
        ++g_counts.conv;
    }
    return true;
}

bool metal_conv2d_depthwise(const Tensor& out, const Tensor& in, const Tensor& w_in, int kh, int kw,
                            const ConvOpts& o) {
    const int64_t Hi = in.shape[0], Wi = in.shape[1], C = in.shape[2];
    const int64_t Ho = out.shape[0], Wo = out.shape[1];
    if (out.shape[2] != C || o.pad_replicate || o.residual.valid() || kh <= 0 || kw <= 0 ||
        o.stride_x <= 0 || o.stride_y <= 0 || o.pad_x < 0 || o.pad_y < 0 || Hi <= 0 || Wi <= 0 ||
        Ho <= 0 || Wo <= 0 || C <= 0)
        return false;
    if ((Hi + 2 * o.pad_y - kh) / o.stride_y + 1 != Ho ||
        (Wi + 2 * o.pad_x - kw) / o.stride_x + 1 != Wo)
        return false;
    if (in.dtype != DType::F32 || out.dtype != DType::F32 ||
        (w_in.dtype != DType::F32 && w_in.dtype != DType::F16) ||
        (o.bias.valid() && o.bias.dtype != DType::F32) || !act_supported(o.act) || !usable())
        return false;
    const Tensor w = w_in.asMatrix();
    if (w.rows() != C || w.cols() != (int64_t)kh * kw) return false;
    const int64_t in_n = Hi * Wi * C, w_n = C * kh * kw, out_n = Ho * Wo * C;
    @autoreleasepool {
        const bool half = g_fp16;
        char key[200];
        std::snprintf(key, sizeof key, "dwconv %lld %lld %lld %d %d %d %d %d %d %d %d %d %d",
                      (long long)Hi, (long long)Wi, (long long)C, kh, kw, o.stride_y, o.stride_x,
                      o.pad_y, o.pad_x, (int)w.dtype, o.bias.valid(), (int)o.act, half);
        Graph& gr = cached(key);
        if (!gr.exe || gr.generation != vk::Context::generation()) {
            MPSGraph* g = [MPSGraph new];
            NSMutableArray<MPSGraphTensor*>* ins = [NSMutableArray array];
            NSMutableDictionary<MPSGraphTensor*, MPSGraphShapedType*>* feeds =
                [NSMutableDictionary dictionary];
            const MPSDataType op = half ? MPSDataTypeFloat16 : MPSDataTypeFloat32;
            MPSGraphTensor* tx = input(g, ins, feeds, in_n, MPSDataTypeFloat32);
            MPSGraphTensor* tw = input(g, ins, feeds, w_n, mps_type(w.dtype));
            tx = [g reshapeTensor:tx withShape:@[@1, @(Hi), @(Wi), @(C)] name:nil];
            // Depthwise OIHW uses O = channel multiplier (1), I = C.
            tw = [g reshapeTensor:tw withShape:@[@1, @(C), @(kh), @(kw)] name:nil];
            if (op != MPSDataTypeFloat32) tx = [g castTensor:tx toType:op name:nil];
            if (mps_type(w.dtype) != op) tw = [g castTensor:tw toType:op name:nil];
            MPSGraphDepthwiseConvolution2DOpDescriptor* desc =
                [MPSGraphDepthwiseConvolution2DOpDescriptor
                    descriptorWithStrideInX:(NSUInteger)o.stride_x
                                  strideInY:(NSUInteger)o.stride_y
                            dilationRateInX:1
                            dilationRateInY:1
                                paddingLeft:(NSUInteger)o.pad_x
                               paddingRight:(NSUInteger)o.pad_x
                                 paddingTop:(NSUInteger)o.pad_y
                              paddingBottom:(NSUInteger)o.pad_y
                               paddingStyle:MPSGraphPaddingStyleExplicit
                                 dataLayout:MPSGraphTensorNamedDataLayoutNHWC
                              weightsLayout:MPSGraphTensorNamedDataLayoutOIHW];
            MPSGraphTensor* y = [g depthwiseConvolution2DWithSourceTensor:tx
                                                            weightsTensor:tw
                                                               descriptor:desc
                                                                     name:nil];
            if (half) y = [g castTensor:y toType:MPSDataTypeFloat32 name:nil];
            if (o.bias.valid()) {
                MPSGraphTensor* tb = input(g, ins, feeds, C, MPSDataTypeFloat32);
                y = [g additionWithPrimaryTensor:y
                                 secondaryTensor:[g reshapeTensor:tb
                                                        withShape:@[@1, @1, @1, @(C)]
                                                             name:nil]
                                            name:nil];
            }
            y = activate(g, y, o.act);
            y = [g reshapeTensor:y withShape:@[@(out_n)] name:nil];
            gr = compile(g, ins, feeds, y);
        }
        std::vector<MPSGraphTensorData*> ins{wrap(in, in_n, "dwconv x"),
                                             wrap(w, w_n, "dwconv w")};
        if (o.bias.valid()) ins.push_back(wrap(o.bias, C, "dwconv bias"));
        const bool in_place = overlaps(out, out_n, in, in_n) || overlaps(out, out_n, w, w_n) ||
                              overlaps(out, out_n, o.bias, C);
        run(gr, ins, out, out_n, in_place, 2.0 * Ho * Wo * C * kh * kw);
        ++g_counts.conv;
    }
    return true;
}

bool metal_dw_pw_chain(const Tensor& out, const Tensor& in,
                       const DepthwisePointwiseBlock* blocks, int count) {
    if (!blocks || count <= 0 || in.ndim != 3 || out.ndim != 3 || in.dtype != DType::F32 ||
        out.dtype != DType::F32 || !usable())
        return false;
    const int64_t H = in.shape[0], W = in.shape[1], C = in.shape[2];
    if (out.shape[0] != H || out.shape[1] != W || out.shape[2] != C || H <= 0 || W <= 0 || C <= 0)
        return false;
    const int kh = blocks[0].kh, kw = blocks[0].kw;
    const int py = blocks[0].pad_y, px = blocks[0].pad_x;
    const Act dw_act = blocks[0].dw_act, pw_act = blocks[0].pw_act;
    const DType dw_dt = blocks[0].dw_weight.dtype, pw_dt = blocks[0].pw_weight.dtype;
    const bool has_db = blocks[0].dw_bias.valid(), has_pb = blocks[0].pw_bias.valid();
    if (kh <= 0 || kw <= 0 || py < 0 || px < 0 || !act_supported(dw_act) || !act_supported(pw_act))
        return false;
    if ((H + 2 * py - kh) + 1 != H || (W + 2 * px - kw) + 1 != W) return false;
    for (int i = 0; i < count; ++i) {
        const auto& b = blocks[i];
        if (b.kh != kh || b.kw != kw || b.pad_y != py || b.pad_x != px ||
            b.dw_act != dw_act || b.pw_act != pw_act ||
            b.dw_weight.dtype != dw_dt || b.pw_weight.dtype != pw_dt ||
            b.dw_bias.valid() != has_db || b.pw_bias.valid() != has_pb)
            return false;
        if ((dw_dt != DType::F32 && dw_dt != DType::F16) ||
            (pw_dt != DType::F32 && pw_dt != DType::F16) ||
            (has_db && b.dw_bias.dtype != DType::F32) ||
            (has_pb && b.pw_bias.dtype != DType::F32))
            return false;
        const Tensor dw = b.dw_weight.asMatrix(), pw = b.pw_weight.asMatrix();
        if (dw.rows() != C || dw.cols() != (int64_t)kh * kw || pw.rows() != C || pw.cols() != C)
            return false;
    }
    const int64_t n = H * W * C, dw_n = C * kh * kw, pw_n = C * C;
    @autoreleasepool {
        const bool half = g_fp16;
        if (half && kh == 5 && kw == 5 && py == 2 && px == 2 &&
            dw_act == Act::Relu && pw_act == Act::None &&
            dw_dt == DType::F32 && pw_dt == DType::F16 &&
            (C == 32 || C == 128 || C == 512) && !overlaps(out, n, in, n)) {
            if (run_refiner_metal_native(out, in, blocks, count, H, W, C)) return true;
        }
        char key[200];
        std::snprintf(key, sizeof key, "dwpw %lld %lld %lld %d %d %d %d %d %d %d %d %d %d %d %d",
                      (long long)H, (long long)W, (long long)C, count, kh, kw, py, px, (int)dw_dt,
                      (int)pw_dt, has_db, has_pb, (int)dw_act, (int)pw_act, half);
        Graph& gr = cached(key);
        if (!gr.exe || gr.generation != vk::Context::generation()) {
            MPSGraph* g = [MPSGraph new];
            NSMutableArray<MPSGraphTensor*>* ins = [NSMutableArray array];
            NSMutableDictionary<MPSGraphTensor*, MPSGraphShapedType*>* feeds =
                [NSMutableDictionary dictionary];
            const MPSDataType op = half ? MPSDataTypeFloat16 : MPSDataTypeFloat32;
            MPSGraphTensor* tx = input(g, ins, feeds, n, MPSDataTypeFloat32);
            tx = [g reshapeTensor:tx withShape:@[@1, @(H), @(W), @(C)] name:nil];
            if (half) tx = [g castTensor:tx toType:op name:nil];
            MPSGraphDepthwiseConvolution2DOpDescriptor* desc =
                [MPSGraphDepthwiseConvolution2DOpDescriptor
                    descriptorWithStrideInX:1
                                  strideInY:1
                            dilationRateInX:1
                            dilationRateInY:1
                                paddingLeft:(NSUInteger)px
                               paddingRight:(NSUInteger)px
                                 paddingTop:(NSUInteger)py
                              paddingBottom:(NSUInteger)py
                               paddingStyle:MPSGraphPaddingStyleExplicit
                                 dataLayout:MPSGraphTensorNamedDataLayoutNHWC
                              weightsLayout:MPSGraphTensorNamedDataLayoutOIHW];
            for (int i = 0; i < count; ++i) {
                MPSGraphTensor* dw = input(g, ins, feeds, dw_n, mps_type(dw_dt));
                dw = [g reshapeTensor:dw withShape:@[@1, @(C), @(kh), @(kw)] name:nil];
                if (mps_type(dw_dt) != op) dw = [g castTensor:dw toType:op name:nil];
                MPSGraphTensor* y = [g depthwiseConvolution2DWithSourceTensor:tx
                                                                weightsTensor:dw
                                                                   descriptor:desc
                                                                         name:nil];
                if (half) y = [g castTensor:y toType:MPSDataTypeFloat32 name:nil];
                if (has_db) {
                    MPSGraphTensor* db = input(g, ins, feeds, C, MPSDataTypeFloat32);
                    db = [g reshapeTensor:db withShape:@[@1, @1, @1, @(C)] name:nil];
                    y = [g additionWithPrimaryTensor:y secondaryTensor:db name:nil];
                }
                y = activate(g, y, dw_act, MPSDataTypeFloat32);
                if (half) y = [g castTensor:y toType:op name:nil];
                MPSGraphTensor* pw = input(g, ins, feeds, pw_n, mps_type(pw_dt));
                pw = [g reshapeTensor:pw withShape:@[@(C), @(C)] name:nil];
                if (mps_type(pw_dt) != op) pw = [g castTensor:pw toType:op name:nil];
                MPSGraphTensor* flat = [g reshapeTensor:y withShape:@[@(H * W), @(C)] name:nil];
                flat = [g matrixMultiplicationWithPrimaryTensor:flat
                                                secondaryTensor:[g transposeTensor:pw dimension:0
                                                                     withDimension:1 name:nil]
                                                           name:nil];
                if (half) flat = [g castTensor:flat toType:MPSDataTypeFloat32 name:nil];
                if (has_pb) {
                    MPSGraphTensor* pb = input(g, ins, feeds, C, MPSDataTypeFloat32);
                    pb = [g reshapeTensor:pb withShape:@[@1, @(C)] name:nil];
                    flat = [g additionWithPrimaryTensor:flat secondaryTensor:pb name:nil];
                }
                flat = activate(g, flat, pw_act, MPSDataTypeFloat32);
                if (half && i + 1 < count) flat = [g castTensor:flat toType:op name:nil];
                tx = [g reshapeTensor:flat withShape:@[@1, @(H), @(W), @(C)] name:nil];
            }
            tx = [g reshapeTensor:tx withShape:@[@(n)] name:nil];
            gr = compile(g, ins, feeds, tx);
        }
        std::vector<MPSGraphTensorData*> ins;
        ins.reserve((size_t)(1 + count * 4));
        ins.push_back(wrap(in, n, "dwpw in"));
        bool in_place = overlaps(out, n, in, n);
        for (int i = 0; i < count; ++i) {
            const auto& b = blocks[i];
            const Tensor dw = b.dw_weight.asMatrix(), pw = b.pw_weight.asMatrix();
            ins.push_back(wrap(dw, dw_n, "dwpw dw"));
            if (has_db) ins.push_back(wrap(b.dw_bias, C, "dwpw db"));
            ins.push_back(wrap(pw, pw_n, "dwpw pw"));
            if (has_pb) ins.push_back(wrap(b.pw_bias, C, "dwpw pb"));
        }
        run(gr, ins, out, n, in_place, 2.0 * count * H * W * C * ((double)kh * kw + C));
        g_counts.conv += (uint64_t)count;
        g_counts.gemm += (uint64_t)count;
    }
    return true;
}

bool metal_transformer_block(const Tensor& out, const Tensor& in,
                             const TransformerBlockParams& p) {
    if (in.dtype != DType::F32 || out.dtype != DType::F32 || !usable() || !act_supported(p.mlp_act))
        return false;
    const int64_t N = in.rows(), D = in.cols(), B = p.batch;
    const int64_t H = p.n_heads, HD = p.head_dim;
    if (B <= 0 || H <= 0 || HD <= 0 || H * HD != D || N <= 0 || N % B != 0) return false;
    const int64_t per = N / B;
    const bool pow2 = HD >= 16 && HD <= 128 && (HD & (HD - 1)) == 0;
    if (!pow2 || B * H * per * per == 1) return false;
    if (p.freqs.valid() && (!p.rope_split_half || p.prefix_tokens < 0 || p.prefix_tokens >= per))
        return false;
    const Tensor qkv_w = p.qkv_w.asMatrix(), proj_w = p.proj_w.asMatrix();
    const Tensor fc1_w = p.fc1_w.asMatrix(), fc2_w = p.fc2_w.asMatrix();
    const int64_t F = fc1_w.rows();
    if (qkv_w.rows() != 3 * D || qkv_w.cols() != D || proj_w.rows() != D || proj_w.cols() != D ||
        fc1_w.cols() != D || fc2_w.rows() != D || fc2_w.cols() != F)
        return false;
    auto ok_w = [](const Tensor& t) { return t.dtype == DType::F32 || t.dtype == DType::F16; };
    auto ok_f = [](const Tensor& t) { return t.valid() && t.dtype == DType::F32; };
    if (!ok_w(qkv_w) || !ok_w(proj_w) || !ok_w(fc1_w) || !ok_w(fc2_w) ||
        !ok_f(p.norm1_w) || !ok_f(p.norm1_b) || !ok_f(p.norm2_w) || !ok_f(p.norm2_b) ||
        !ok_f(p.qkv_b) || !ok_f(p.proj_b) || !ok_f(p.fc1_b) || !ok_f(p.fc2_b))
        return false;
    const bool has_ls = p.ls1_gamma.valid() && p.ls2_gamma.valid();
    if (p.ls1_gamma.valid() != p.ls2_gamma.valid()) return false;
    if (has_ls && (p.ls1_gamma.dtype != DType::F32 || p.ls2_gamma.dtype != DType::F32))
        return false;
    const bool has_rope = p.freqs.valid();
    if (has_rope && p.freqs.dtype != DType::F32) return false;
    const DType wdt = qkv_w.dtype;
    if (proj_w.dtype != wdt || fc1_w.dtype != wdt || fc2_w.dtype != wdt) return false;

    const int64_t count = per - p.prefix_tokens;
    const float scale = 1.0f / std::sqrt((float)HD);
    @autoreleasepool {
        const bool half = g_fp16;
        char key[200];
        std::snprintf(key, sizeof key, "xfmr %lld %lld %lld %lld %lld %d %d %d %d %a %d %d",
                      (long long)B, (long long)per, (long long)H, (long long)HD, (long long)F,
                      p.prefix_tokens, has_rope, has_ls, (int)wdt, p.eps, (int)p.mlp_act, half);
        Graph& gr = cached(key);
        if (!gr.exe || gr.generation != vk::Context::generation()) {
            MPSGraph* g = [MPSGraph new];
            NSMutableArray<MPSGraphTensor*>* ins = [NSMutableArray array];
            NSMutableDictionary<MPSGraphTensor*, MPSGraphShapedType*>* feeds =
                [NSMutableDictionary dictionary];
            const MPSDataType op = half ? MPSDataTypeFloat16 : MPSDataTypeFloat32;

            auto layer_norm = [&](MPSGraphTensor* x, MPSGraphTensor* gw, MPSGraphTensor* gb) {
                MPSGraphTensor* mean = [g meanOfTensor:x axes:@[@2] name:nil];
                MPSGraphTensor* var = [g varianceOfTensor:x meanTensor:mean axes:@[@2] name:nil];
                MPSGraphTensor* w3 = [g reshapeTensor:gw withShape:@[@1, @1, @(D)] name:nil];
                MPSGraphTensor* b3 = [g reshapeTensor:gb withShape:@[@1, @1, @(D)] name:nil];
                return [g normalizationWithTensor:x
                                       meanTensor:mean
                                   varianceTensor:var
                                      gammaTensor:w3
                                       betaTensor:b3
                                          epsilon:p.eps
                                             name:nil];
            };
            auto linear_op = [&](MPSGraphTensor* x2d, int64_t out_c, int64_t in_c, bool to_f32) {
                MPSGraphTensor* w = input(g, ins, feeds, out_c * in_c, mps_type(wdt));
                MPSGraphTensor* b = input(g, ins, feeds, out_c, MPSDataTypeFloat32);
                w = [g reshapeTensor:w withShape:@[@(out_c), @(in_c)] name:nil];
                if (mps_type(wdt) != op) w = [g castTensor:w toType:op name:nil];
                MPSGraphTensor* y = [g matrixMultiplicationWithPrimaryTensor:x2d
                                                             secondaryTensor:[g transposeTensor:w
                                                                                      dimension:0
                                                                                  withDimension:1
                                                                                           name:nil]
                                                                        name:nil];
                if (to_f32) {
                    if (half) y = [g castTensor:y toType:MPSDataTypeFloat32 name:nil];
                    return [g additionWithPrimaryTensor:y
                                        secondaryTensor:[g reshapeTensor:b withShape:@[@1, @(out_c)]
                                                                    name:nil]
                                                   name:nil];
                }
                MPSGraphTensor* bo = half ? [g castTensor:b toType:op name:nil] : b;
                return [g additionWithPrimaryTensor:y
                                    secondaryTensor:[g reshapeTensor:bo withShape:@[@1, @(out_c)]
                                                                name:nil]
                                               name:nil];
            };

            MPSGraphTensor* x = input(g, ins, feeds, N * D, MPSDataTypeFloat32);
            x = [g reshapeTensor:x withShape:@[@(B), @(per), @(D)] name:nil];

            MPSGraphTensor* n1w = input(g, ins, feeds, D, MPSDataTypeFloat32);
            MPSGraphTensor* n1b = input(g, ins, feeds, D, MPSDataTypeFloat32);
            MPSGraphTensor* t1 = layer_norm(x, n1w, n1b);
            MPSGraphTensor* t1_2d = [g reshapeTensor:t1 withShape:@[@(N), @(D)] name:nil];
            if (half) t1_2d = [g castTensor:t1_2d toType:op name:nil];
            // Keep QKV bias in fp32 (and RoPE in fp32), then cast Q/K/V to op for SDPA.
            MPSGraphTensor* qkv = linear_op(t1_2d, 3 * D, D, true);
            qkv = [g reshapeTensor:qkv withShape:@[@(B), @(per), @3, @(H), @(HD)] name:nil];
            auto slice_qkv = [&](NSInteger idx) {
                MPSGraphTensor* s = [g sliceTensor:qkv dimension:2 start:idx length:1 name:nil];
                return [g reshapeTensor:s withShape:@[@(B), @(per), @(H), @(HD)] name:nil];
            };
            MPSGraphTensor* tq = slice_qkv(0);
            MPSGraphTensor* tk = slice_qkv(1);
            MPSGraphTensor* tv = slice_qkv(2);
            if (has_rope) {
                MPSGraphTensor* fr = input(g, ins, feeds, count * HD, MPSDataTypeFloat32);
                fr = [g reshapeTensor:fr withShape:@[@1, @(count), @1, @(HD / 2), @2] name:nil];
                MPSGraphTensor* cs = [g reshapeTensor:[g sliceTensor:fr dimension:4 start:0 length:1 name:nil]
                                            withShape:@[@1, @(count), @1, @(HD / 2)] name:nil];
                MPSGraphTensor* sn = [g reshapeTensor:[g sliceTensor:fr dimension:4 start:1 length:1 name:nil]
                                            withShape:@[@1, @(count), @1, @(HD / 2)] name:nil];
                auto apply_rope = [&](MPSGraphTensor* v) {
                    MPSGraphTensor* body = p.prefix_tokens > 0
                        ? [g sliceTensor:v dimension:1 start:p.prefix_tokens length:count name:nil]
                        : v;
                    MPSGraphTensor* re = [g sliceTensor:body dimension:3 start:0 length:HD / 2 name:nil];
                    MPSGraphTensor* im = [g sliceTensor:body dimension:3 start:HD / 2 length:HD / 2 name:nil];
                    MPSGraphTensor* r0 = [g subtractionWithPrimaryTensor:
                                                [g multiplicationWithPrimaryTensor:re secondaryTensor:cs name:nil]
                                                         secondaryTensor:
                                                [g multiplicationWithPrimaryTensor:im secondaryTensor:sn name:nil]
                                                                    name:nil];
                    MPSGraphTensor* r1 = [g additionWithPrimaryTensor:
                                                [g multiplicationWithPrimaryTensor:re secondaryTensor:sn name:nil]
                                                      secondaryTensor:
                                                [g multiplicationWithPrimaryTensor:im secondaryTensor:cs name:nil]
                                                                 name:nil];
                    MPSGraphTensor* rot = [g concatTensors:@[r0, r1] dimension:3 name:nil];
                    if (p.prefix_tokens > 0) {
                        MPSGraphTensor* pre = [g sliceTensor:v dimension:1 start:0 length:p.prefix_tokens name:nil];
                        rot = [g concatTensors:@[pre, rot] dimension:1 name:nil];
                    }
                    return rot;
                };
                tq = apply_rope(tq);
                tk = apply_rope(tk);
            }
            if (half) {
                tq = [g castTensor:tq toType:op name:nil];
                tk = [g castTensor:tk toType:op name:nil];
                tv = [g castTensor:tv toType:op name:nil];
            }
            tq = [g transposeTensor:tq dimension:1 withDimension:2 name:nil];
            tk = [g transposeTensor:tk dimension:1 withDimension:2 name:nil];
            tv = [g transposeTensor:tv dimension:1 withDimension:2 name:nil];
            MPSGraphTensor* attn = nil;
            if (@available(macOS 15.0, *))
                attn = [g scaledDotProductAttentionWithQueryTensor:tq keyTensor:tk valueTensor:tv
                                                             scale:scale name:nil];
            attn = [g transposeTensor:attn dimension:1 withDimension:2 name:nil];
            attn = [g reshapeTensor:attn withShape:@[@(N), @(D)] name:nil];
            MPSGraphTensor* proj = linear_op(attn, D, D, true);
            proj = [g reshapeTensor:proj withShape:@[@(B), @(per), @(D)] name:nil];
            if (has_ls) {
                MPSGraphTensor* g1 = input(g, ins, feeds, D, MPSDataTypeFloat32);
                proj = [g multiplicationWithPrimaryTensor:proj
                                          secondaryTensor:[g reshapeTensor:g1 withShape:@[@1, @1, @(D)] name:nil]
                                                     name:nil];
            }
            x = [g additionWithPrimaryTensor:x secondaryTensor:proj name:nil];

            MPSGraphTensor* n2w = input(g, ins, feeds, D, MPSDataTypeFloat32);
            MPSGraphTensor* n2b = input(g, ins, feeds, D, MPSDataTypeFloat32);
            MPSGraphTensor* t2 = layer_norm(x, n2w, n2b);
            MPSGraphTensor* t2_2d = [g reshapeTensor:t2 withShape:@[@(N), @(D)] name:nil];
            if (half) t2_2d = [g castTensor:t2_2d toType:op name:nil];
            MPSGraphTensor* hid = linear_op(t2_2d, F, D, true);
            hid = activate(g, hid, p.mlp_act, MPSDataTypeFloat32);
            if (half) hid = [g castTensor:hid toType:op name:nil];
            MPSGraphTensor* mlp = linear_op(hid, D, F, true);
            mlp = [g reshapeTensor:mlp withShape:@[@(B), @(per), @(D)] name:nil];
            if (has_ls) {
                MPSGraphTensor* g2 = input(g, ins, feeds, D, MPSDataTypeFloat32);
                mlp = [g multiplicationWithPrimaryTensor:mlp
                                         secondaryTensor:[g reshapeTensor:g2 withShape:@[@1, @1, @(D)] name:nil]
                                                    name:nil];
            }
            x = [g additionWithPrimaryTensor:x secondaryTensor:mlp name:nil];
            x = [g reshapeTensor:x withShape:@[@(N * D)] name:nil];
            gr = compile(g, ins, feeds, x);
        }
        std::vector<MPSGraphTensorData*> ins;
        ins.reserve(16);
        ins.push_back(wrap(in, N * D, "xfmr in"));
        ins.push_back(wrap(p.norm1_w, D, "xfmr n1w"));
        ins.push_back(wrap(p.norm1_b, D, "xfmr n1b"));
        ins.push_back(wrap(qkv_w, 3 * D * D, "xfmr qkv_w"));
        ins.push_back(wrap(p.qkv_b, 3 * D, "xfmr qkv_b"));
        if (has_rope) ins.push_back(wrap(p.freqs, count * HD, "xfmr freqs"));
        ins.push_back(wrap(proj_w, D * D, "xfmr proj_w"));
        ins.push_back(wrap(p.proj_b, D, "xfmr proj_b"));
        if (has_ls) ins.push_back(wrap(p.ls1_gamma, D, "xfmr ls1"));
        ins.push_back(wrap(p.norm2_w, D, "xfmr n2w"));
        ins.push_back(wrap(p.norm2_b, D, "xfmr n2b"));
        ins.push_back(wrap(fc1_w, F * D, "xfmr fc1_w"));
        ins.push_back(wrap(p.fc1_b, F, "xfmr fc1_b"));
        ins.push_back(wrap(fc2_w, D * F, "xfmr fc2_w"));
        ins.push_back(wrap(p.fc2_b, D, "xfmr fc2_b"));
        if (has_ls) ins.push_back(wrap(p.ls2_gamma, D, "xfmr ls2"));
        const bool in_place = overlaps(out, N * D, in, N * D);
        const double work = 2.0 * N * (4.0 * D * D + 2.0 * D * F) + 4.0 * B * H * (double)per * per * HD;
        run(gr, ins, out, N * D, in_place, work);
        ++g_counts.attention;
        g_counts.gemm += 4;
    }
    return true;
}

bool metal_residual_conv2d(const Tensor& out, const Tensor& in,
                           const Tensor& w1_in, const Tensor& b1,
                           const Tensor& w2_in, const Tensor& b2,
                           const Tensor& add_to) {
    if (in.ndim != 3 || out.ndim != 3 || in.dtype != DType::F32 || out.dtype != DType::F32 ||
        !usable())
        return false;
    const int64_t H = in.shape[0], W = in.shape[1], C = in.shape[2];
    if (out.shape[0] != H || out.shape[1] != W || out.shape[2] != C || H <= 0 || W <= 0 || C <= 0)
        return false;
    if (w1_in.ndim != 4 || w2_in.ndim != 4 || w1_in.shape[0] != C || w1_in.shape[1] != C ||
        w2_in.shape[0] != C || w2_in.shape[1] != C)
        return false;
    const int kh1 = (int)w1_in.shape[2], kw1 = (int)w1_in.shape[3];
    const int kh2 = (int)w2_in.shape[2], kw2 = (int)w2_in.shape[3];
    if ((kh1 & 1) == 0 || (kw1 & 1) == 0 || (kh2 & 1) == 0 || (kw2 & 1) == 0) return false;
    if ((w1_in.dtype != DType::F32 && w1_in.dtype != DType::F16) ||
        (w2_in.dtype != DType::F32 && w2_in.dtype != DType::F16) ||
        (b1.valid() && b1.dtype != DType::F32) || (b2.valid() && b2.dtype != DType::F32) ||
        (add_to.valid() && (add_to.dtype != DType::F32 || add_to.numel() != H * W * C)))
        return false;
    const Tensor w1 = w1_in.asMatrix(), w2 = w2_in.asMatrix();
    const int64_t n = H * W * C, w1_n = C * C * kh1 * kw1, w2_n = C * C * kh2 * kw2;
    @autoreleasepool {
        const bool half = g_fp16;
        char key[200];
        std::snprintf(key, sizeof key, "resconv %lld %lld %lld %d %d %d %d %d %d %d %d %d %d",
                      (long long)H, (long long)W, (long long)C, kh1, kw1, kh2, kw2,
                      (int)w1.dtype, (int)w2.dtype, b1.valid(), b2.valid(), add_to.valid(), half);
        Graph& gr = cached(key);
        if (!gr.exe || gr.generation != vk::Context::generation()) {
            MPSGraph* g = [MPSGraph new];
            NSMutableArray<MPSGraphTensor*>* ins = [NSMutableArray array];
            NSMutableDictionary<MPSGraphTensor*, MPSGraphShapedType*>* feeds =
                [NSMutableDictionary dictionary];
            const MPSDataType op = half ? MPSDataTypeFloat16 : MPSDataTypeFloat32;
            MPSGraphTensor* tx = input(g, ins, feeds, n, MPSDataTypeFloat32);
            tx = [g reshapeTensor:tx withShape:@[@1, @(H), @(W), @(C)] name:nil];
            // DPT rectifies the skip as well as the conv1 input.
            MPSGraphTensor* r = [g reLUWithTensor:tx name:nil];
            auto conv_step = [&](MPSGraphTensor* src, int kh, int kw, DType wdt, int64_t wn,
                                 bool has_b, bool relu_after) {
                MPSGraphTensor* s = half ? [g castTensor:src toType:op name:nil] : src;
                MPSGraphTensor* tw = input(g, ins, feeds, wn, mps_type(wdt));
                tw = [g reshapeTensor:tw withShape:@[@(C), @(C), @(kh), @(kw)] name:nil];
                if (mps_type(wdt) != op) tw = [g castTensor:tw toType:op name:nil];
                MPSGraphConvolution2DOpDescriptor* desc = [MPSGraphConvolution2DOpDescriptor
                    descriptorWithStrideInX:1 strideInY:1 dilationRateInX:1 dilationRateInY:1
                                     groups:1
                                paddingLeft:(NSUInteger)(kw / 2) paddingRight:(NSUInteger)(kw / 2)
                                 paddingTop:(NSUInteger)(kh / 2) paddingBottom:(NSUInteger)(kh / 2)
                               paddingStyle:MPSGraphPaddingStyleExplicit
                                 dataLayout:MPSGraphTensorNamedDataLayoutNHWC
                              weightsLayout:MPSGraphTensorNamedDataLayoutOIHW];
                MPSGraphTensor* y = [g convolution2DWithSourceTensor:s weightsTensor:tw
                                                          descriptor:desc name:nil];
                if (half) y = [g castTensor:y toType:MPSDataTypeFloat32 name:nil];
                if (has_b) {
                    MPSGraphTensor* tb = input(g, ins, feeds, C, MPSDataTypeFloat32);
                    y = [g additionWithPrimaryTensor:y
                                     secondaryTensor:[g reshapeTensor:tb
                                                            withShape:@[@1, @1, @1, @(C)] name:nil]
                                                name:nil];
                }
                if (relu_after) y = [g reLUWithTensor:y name:nil];
                return y;
            };
            MPSGraphTensor* h = conv_step(r, kh1, kw1, w1.dtype, w1_n, b1.valid(), true);
            MPSGraphTensor* y = conv_step(h, kh2, kw2, w2.dtype, w2_n, b2.valid(), false);
            y = [g additionWithPrimaryTensor:y secondaryTensor:r name:nil];
            if (add_to.valid()) {
                MPSGraphTensor* ta = input(g, ins, feeds, n, MPSDataTypeFloat32);
                ta = [g reshapeTensor:ta withShape:@[@1, @(H), @(W), @(C)] name:nil];
                y = [g additionWithPrimaryTensor:y secondaryTensor:ta name:nil];
            }
            y = [g reshapeTensor:y withShape:@[@(n)] name:nil];
            gr = compile(g, ins, feeds, y);
        }
        std::vector<MPSGraphTensorData*> ins{wrap(in, n, "resconv in"), wrap(w1, w1_n, "resconv w1")};
        if (b1.valid()) ins.push_back(wrap(b1, C, "resconv b1"));
        ins.push_back(wrap(w2, w2_n, "resconv w2"));
        if (b2.valid()) ins.push_back(wrap(b2, C, "resconv b2"));
        if (add_to.valid()) ins.push_back(wrap(add_to, n, "resconv add"));
        const bool in_place = overlaps(out, n, in, n) ||
                              (add_to.valid() && overlaps(out, n, add_to, n));
        run(gr, ins, out, n, in_place, 2.0 * H * W * C * C * (kh1 * kw1 + kh2 * kw2));
        g_counts.conv += 2;
    }
    return true;
}

bool metal_resize_bilinear(const Tensor& out, const Tensor& in, bool align_corners) {
    if (in.ndim != 3 || out.ndim != 3 || in.dtype != DType::F32 || out.dtype != DType::F32 ||
        !usable())
        return false;
    const int64_t Hi = in.shape[0], Wi = in.shape[1], C = in.shape[2];
    const int64_t Ho = out.shape[0], Wo = out.shape[1];
    if (out.shape[2] != C || Hi <= 0 || Wi <= 0 || Ho <= 0 || Wo <= 0 || C <= 0) return false;
    // Skip tiny tensors so Metal hand-off never dominates small warps/unit shapes.
    if (Ho * Wo * C < 65536) return false;
    const int64_t in_n = Hi * Wi * C, out_n = Ho * Wo * C;
    @autoreleasepool {
        char key[160];
        std::snprintf(key, sizeof key, "resize %lld %lld %lld %lld %lld %d",
                      (long long)Hi, (long long)Wi, (long long)Ho, (long long)Wo, (long long)C,
                      align_corners ? 1 : 0);
        Graph& gr = cached(key);
        if (!gr.exe || gr.generation != vk::Context::generation()) {
            MPSGraph* g = [MPSGraph new];
            NSMutableArray<MPSGraphTensor*>* ins = [NSMutableArray array];
            NSMutableDictionary<MPSGraphTensor*, MPSGraphShapedType*>* feeds =
                [NSMutableDictionary dictionary];
            MPSGraphTensor* tx = input(g, ins, feeds, in_n, MPSDataTypeFloat32);
            tx = [g reshapeTensor:tx withShape:@[@1, @(Hi), @(Wi), @(C)] name:nil];
            MPSGraphTensor* y = [g resizeTensor:tx
                                           size:@[@(Ho), @(Wo)]
                                           mode:MPSGraphResizeBilinear
                                   centerResult:YES
                                   alignCorners:(align_corners ? YES : NO)
                                         layout:MPSGraphTensorNamedDataLayoutNHWC
                                           name:nil];
            y = [g reshapeTensor:y withShape:@[@(out_n)] name:nil];
            gr = compile(g, ins, feeds, y);
        }
        const std::vector<MPSGraphTensorData*> ins{wrap(in, in_n, "resize in")};
        const bool in_place = overlaps(out, out_n, in, in_n);
        run(gr, ins, out, out_n, in_place, 4.0 * out_n);
        ++g_counts.conv;
    }
    return true;
}

}  // namespace nn
