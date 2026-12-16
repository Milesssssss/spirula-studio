// PPISP (9-channel) bilateral-grid samplers (Vulkan backend), mirroring the
// kernels/bilagrid/BilagridPpisp*_kernel.cuh ones (uniform + PATCHED + PACKED).
//
// Per-cell PPISP math comes from the canonical shaders/ppisp.slang
// (apply_exposure + apply_color_correction_ppisp); the backward uses Slang
// autodiff of the composite, which matches the hand-written CUDA chain in
// BilagridPpispMathBwd.cuh analytically (it recomputes the same forward and
// backprops every term) — rounding differs, parity is tolerance-based.
//
// Spec constants (IDs by declaration order — dispatches must pass ALL):
//   0: kValueQuant  1: kPatched  2: kCoordsGrad  3: kPacked  4: kRgbFmt  5: kOutFmt

#include "int64_compat.slang"
#include "bilagrid_common.slang"
#include "rgb_format.slang"

#define CudaDeviceExport ForceInline
#include "shaders/ppisp.slang"
#undef CudaDeviceExport

[SpecializationConstant]
const int kValueQuant = 0;
// Bit 0: 16-bit values; bit 1: per-grid 64-bit bases (bg_widen).
#define kVq ((kValueQuant & 1) != 0)
#define kWide ((kValueQuant & 2) != 0)
[SpecializationConstant]
const int kPatched = 0;
[SpecializationConstant]
const int kCoordsGrad = 0;
[SpecializationConstant]
const int kPacked = 0;
// The image formats (core/PixelFormat.h), fixed per pipeline: read per load
// from the params, they cost the v1 grid kernel ~15%.
[SpecializationConstant]
const int kRgbFmt = 0;
[SpecializationConstant]
const int kOutFmt = 0;

// exposure(ci=0) + color params (ci=1..8: b.x b.y r.x r.y g.x g.y n.x n.y)
[ForceInline]
void _bp_set_param(inout float e, inout ColorPPISPParams cp, int ci,
                   float val) {
    if (ci == 0) e = val;
    else if (ci == 1) cp.b.x = val;
    else if (ci == 2) cp.b.y = val;
    else if (ci == 3) cp.r.x = val;
    else if (ci == 4) cp.r.y = val;
    else if (ci == 5) cp.g.x = val;
    else if (ci == 6) cp.g.y = val;
    else if (ci == 7) cp.n.x = val;
    else cp.n.y = val;
}

[ForceInline]
float _bp_get_param(float e, ColorPPISPParams cp, int ci) {
    if (ci == 0) return e;
    else if (ci == 1) return cp.b.x;
    else if (ci == 2) return cp.b.y;
    else if (ci == 3) return cp.r.x;
    else if (ci == 4) return cp.r.y;
    else if (ci == 5) return cp.g.x;
    else if (ci == 6) return cp.g.y;
    else if (ci == 7) return cp.n.x;
    return cp.n.y;
}

[Differentiable]
[ForceInline]
float3 _bp_transform(float3 rgb, float e, ColorPPISPParams cp) {
    return apply_color_correction_ppisp(apply_exposure(rgb, e), cp);
}

[ForceInline]
void _bp_transform_bwd(float3 rgb, float e, ColorPPISPParams cp, float3 v_out,
                       out float3 v_rgb, out float v_e,
                       out ColorPPISPParams v_cp) {
    var dp_rgb = diffPair(rgb);
    var dp_e = diffPair(e);
    var dp_cp = diffPair(cp);
    bwd_diff(_bp_transform)(dp_rgb, dp_e, dp_cp, v_out);
    v_rgb = dp_rgb.d;
    v_e = dp_e.d;
    v_cp.b = dp_cp.d.b;
    v_cp.r = dp_cp.d.r;
    v_cp.g = dp_cp.d.g;
    v_cp.n = dp_cp.d.n;
}

// ---------------------------------------------------------------------------
// per-pixel-coords sample forward / backward (+ PACKED)
// ---------------------------------------------------------------------------

struct BpSampleParams {
    float* fp32;
    uint* q16;
    float2* vbounds;
    i64mem_t* image_indices;  // kPacked: [nnz]
    float* coords;           // [.,2]
    float* rgb;              // [.,3]
    float* out_or_vout;
    float* v_bilagrid;
    float* v_coords;
    float* v_rgb;
    int N, L, H, W, m, h, w;
    uint total;              // N*m*h*w or nnz
    uint wgs_per_row;
    uint _pad0;
};

[shader("compute")]
[numthreads(256, 1, 1)]
void bilagrid_ppisp_sample_fwd(uint3 wg: SV_GroupID, uint tid: SV_GroupThreadID,
                               uniform BpSampleParams p) {
    uint idx = (wg.y * p.wgs_per_row + wg.x) * 256 + tid;
    if (idx >= p.total) return;
    int g_off = int(idx);
    int ni;
    if (kPacked != 0) {
        ni = int(i64mem_get(p.image_indices[idx]));
    } else {
        int tmp = g_off;
        tmp /= p.w; tmp /= p.h; tmp /= p.m;
        ni = tmp;
    }
    BgReader r = {p.fp32, p.q16, p.vbounds};

    float sr = p.rgb[3 * g_off + 0];
    float sg = p.rgb[3 * g_off + 1];
    float sb = p.rgb[3 * g_off + 2];
    float gx = p.coords[2 * g_off + 0];
    float gy = p.coords[2 * g_off + 1];
    float gz = kC2G_r * sr + kC2G_g * sg + kC2G_b * sb;
    gz = min(max(gz, 0.0f), 1.0f);
    float x = gx * float(p.W - 1);
    float y = gy * float(p.H - 1);
    float z = gz * float(p.L - 1);

    int base = ni * p.L * p.H * p.W * 9;
    BgCells c = bg_cells_clamped(base, p.L, p.H, p.W, 9, x, y, z);

    float exposure = 0.0f;
    ColorPPISPParams cp = {float2(0.0f, 0.0f), float2(0.0f, 0.0f), float2(0.0f, 0.0f), float2(0.0f, 0.0f)};
    [ForceUnroll]
    for (int ci = 0; ci < 9; ci++)
        _bp_set_param(exposure, cp, ci, bg_trilerp(kVq, r, c, ci));

    float3 rgb = _bp_transform(float3(sr, sg, sb), exposure, cp);
    p.out_or_vout[3 * g_off + 0] = bg_finite(rgb.x) ? rgb.x : 0.5f;
    p.out_or_vout[3 * g_off + 1] = bg_finite(rgb.y) ? rgb.y : 0.5f;
    p.out_or_vout[3 * g_off + 2] = bg_finite(rgb.z) ? rgb.z : 0.5f;
}

[shader("compute")]
[numthreads(256, 1, 1)]
void bilagrid_ppisp_sample_bwd(uint3 wg: SV_GroupID, uint tid: SV_GroupThreadID,
                               uniform BpSampleParams p) {
    uint idx = (wg.y * p.wgs_per_row + wg.x) * 256 + tid;
    if (idx >= p.total) return;
    int g_off = int(idx);
    int ni;
    if (kPacked != 0) {
        ni = int(i64mem_get(p.image_indices[idx]));
    } else {
        int tmp = g_off;
        tmp /= p.w; tmp /= p.h; tmp /= p.m;
        ni = tmp;
    }
    BgReader r = {p.fp32, p.q16, p.vbounds};

    float sr = p.rgb[3 * g_off + 0];
    float sg = p.rgb[3 * g_off + 1];
    float sb = p.rgb[3 * g_off + 2];
    float gx = p.coords[2 * g_off + 0];
    float gy = p.coords[2 * g_off + 1];
    float gz_raw = kC2G_r * sr + kC2G_g * sg + kC2G_b * sb;
    float gz = min(max(gz_raw, 0.0f), 1.0f);
    bool gz_in_range = (gz_raw >= 0.0f && gz_raw <= 1.0f);
    float x = gx * float(p.W - 1);
    float y = gy * float(p.H - 1);
    float z = gz * float(p.L - 1);

    int base = ni * p.L * p.H * p.W * 9;
    BgCells c = bg_cells_clamped(base, p.L, p.H, p.W, 9, x, y, z);
    float w8[8];
    bg_corner_weights(c, w8);

    float exposure = 0.0f;
    ColorPPISPParams cp = {float2(0.0f, 0.0f), float2(0.0f, 0.0f), float2(0.0f, 0.0f), float2(0.0f, 0.0f)};
    [ForceUnroll]
    for (int ci = 0; ci < 9; ci++)
        _bp_set_param(exposure, cp, ci, bg_trilerp(kVq, r, c, ci));

    float3 v_out = float3(p.out_or_vout[3 * g_off + 0],
                          p.out_or_vout[3 * g_off + 1],
                          p.out_or_vout[3 * g_off + 2]);
    float3 v_rgb;
    float v_e;
    ColorPPISPParams v_cp;
    _bp_transform_bwd(float3(sr, sg, sb), exposure, cp, v_out, v_rgb, v_e,
                      v_cp);

    [ForceUnroll]
    for (int ci = 0; ci < 9; ci++) {
        float grad_weight = _bp_get_param(v_e, v_cp, ci);
        [ForceUnroll]
        for (int corner = 0; corner < 8; corner++)
            atomic_add_f32(&p.v_bilagrid[c.o[corner] + ci],
                           w8[corner] * grad_weight);
    }

    float d8[8];
    bg_dwdz(c, d8);
    float gx_grad = 0.0f, gy_grad = 0.0f, gz_grad = 0.0f;
    [ForceUnroll]
    for (int corner = 0; corner < 8; corner++) {
        float trilerp = 0.0f;
        [ForceUnroll]
        for (int ci = 0; ci < 9; ci++)
            trilerp += bg_read(kVq, r, c.o[corner] + ci) *
                       _bp_get_param(v_e, v_cp, ci);
        if (kCoordsGrad != 0) {
            float wx = (corner & 1) != 0 ? c.fx : 1.0f - c.fx;
            float wy = (corner & 2) != 0 ? c.fy : 1.0f - c.fy;
            float wz = (corner & 4) != 0 ? c.fz : 1.0f - c.fz;
            float dwdx = ((corner & 1) != 0 ? 1.0f : -1.0f) * wy * wz;
            float dwdy = ((corner & 2) != 0 ? 1.0f : -1.0f) * wx * wz;
            gx_grad += dwdx * float(p.W - 1) * trilerp;
            gy_grad += dwdy * float(p.H - 1) * trilerp;
        }
        gz_grad += d8[corner] * float(p.L - 1) * trilerp;
    }
    if (kCoordsGrad != 0) {
        p.v_coords[2 * g_off + 0] =
            gx_grad * ((float(c.x0) != x && float(c.x1) != x) ? 1.0f : 0.0f);
        p.v_coords[2 * g_off + 1] =
            gy_grad * ((float(c.y0) != y && float(c.y1) != y) ? 1.0f : 0.0f);
    }
    if (!gz_in_range) gz_grad = 0.0f;
    p.v_rgb[3 * g_off + 0] = v_rgb.x + kC2G_r * gz_grad;
    p.v_rgb[3 * g_off + 1] = v_rgb.y + kC2G_g * gz_grad;
    p.v_rgb[3 * g_off + 2] = v_rgb.z + kC2G_b * gz_grad;
}

// ---------------------------------------------------------------------------
// uniform / patched forward
// ---------------------------------------------------------------------------

struct BpUniformParams {
    float* fp32;
    uint* q16;
    float2* vbounds;
    uint* rgb;
    uint* output;
    int* offsets;
    int* grid_indices;
    int N, L, H, W, m, h, w, h0, w0;
    int has_grid_indices;
    uint total;
    uint wgs_per_row;
};

[ForceInline]
void _bp_pix(int idx, BpUniformParams p, out int ni, out int g_id,
             out int g_off3, out float gx, out float gy) {
    int tmp = idx;
    int wi = tmp % p.w; tmp /= p.w;
    int hi = tmp % p.h; tmp /= p.h;
    int mi = 0;
    if (kPatched != 0) { mi = tmp % p.m; tmp /= p.m; }
    ni = tmp;
    if (kPatched != 0) {
        g_id = ni;
        int o = (ni * p.m + mi) * 2;
        gx = float(wi + p.offsets[o + 0]) / float(p.w0 - 1);
        gy = float(hi + p.offsets[o + 1]) / float(p.h0 - 1);
        g_off3 = (((ni * p.m + mi) * p.h + hi) * p.w + wi) * 3;
    } else {
        g_id = p.has_grid_indices != 0 ? p.grid_indices[ni] : ni;
        gx = float(wi) / float(p.w - 1);
        gy = float(hi) / float(p.h - 1);
        g_off3 = ((ni * p.h + hi) * p.w + wi) * 3;
    }
}

[shader("compute")]
[numthreads(256, 1, 1)]
void bilagrid_ppisp_fwd(uint3 wg: SV_GroupID, uint tid: SV_GroupThreadID,
                        uniform BpUniformParams p) {
    uint idx = (wg.y * p.wgs_per_row + wg.x) * 256 + tid;
    // No early return: rgb_store3's float16 pairs need every lane.
    bool active = idx < p.total;
    int ni, g_id, g_off3;
    float gx, gy;
    _bp_pix(int(active ? idx : 0u), p, ni, g_id, g_off3, gx, gy);
    BgReader r = {p.fp32, p.q16, p.vbounds};

    int pix = g_off3 / 3;
    float3 srgb = rgb_load3(p.rgb, pix, uint(kRgbFmt));
    float sr = srgb.x, sg = srgb.y, sb = srgb.z;
    float gz = kC2G_r * sr + kC2G_g * sg + kC2G_b * sb;
    gz = min(max(gz, 0.0f), 1.0f);
    float x = gx * float(p.W - 1);
    float y = gy * float(p.H - 1);
    float z = gz * float(p.L - 1);

    int base = g_id * p.L * p.H * p.W * 9;
    bg_widen(kVq, kWide, r, base, g_id, p.L * p.H * p.W * 9);
    BgCells c = bg_cells_uniform(base, p.L, p.H, p.W, 9, x, y, z);

    float exposure = 0.0f;
    ColorPPISPParams cp = {float2(0.0f, 0.0f), float2(0.0f, 0.0f), float2(0.0f, 0.0f), float2(0.0f, 0.0f)};
    [ForceUnroll]
    for (int ci = 0; ci < 9; ci++)
        _bp_set_param(exposure, cp, ci, bg_trilerp(kVq, r, c, ci));

    float3 rgb = _bp_transform(float3(sr, sg, sb), exposure, cp);
    float3 out_rgb = float3(bg_finite(rgb.x) ? rgb.x : 0.5f,
                            bg_finite(rgb.y) ? rgb.y : 0.5f,
                            bg_finite(rgb.z) ? rgb.z : 0.5f);
    rgb_store3(p.output, idx, out_rgb, uint(kOutFmt), active);
}

// ---------------------------------------------------------------------------
// backward v1: grid-grad kernel (8x8x1, shmem corner preload)
// ---------------------------------------------------------------------------

static const int kBpFootX = kBgV1BlockX + 2;  // 10
static const int kBpFootY = kBgV1BlockY + 2;  // 10
static const int kBpFootZ = 4;
static const int kBpChans = 9;
static const int kBpCells = kBpFootX * kBpFootY * kBpFootZ;

groupshared float _bp_shmem[kBpFootZ * kBpFootY * kBpFootX * kBpChans];

[ForceInline]
int _bp_sh_idx(int lz, int ly, int lx, int ci) {
    return ((lz * kBpFootY + ly) * kBpFootX + lx) * kBpChans + ci;
}

struct BpV1GridParams {
    float* fp32;
    uint* q16;
    float2* vbounds;
    uint* rgb;
    float* v_output;
    float* v_bilagrid;
    int* offsets;
    int* grid_indices;
    int N, L, H, W, m, h, w, h0, w0;
    int mult_x, mult_y, m_batch_stride;
    int has_grid_indices;
    int _pad0;
};

[shader("compute")]
// Flat 64-thread workgroup (X must be a multiple of the pinned subgroup
// size); logical 8x8 decode below matches the CUDA block geometry.
[numthreads(64, 1, 1)]
void bilagrid_ppisp_bwd_v1_grid(uint3 bid: SV_GroupID, uint ltid: SV_GroupThreadID,
                                uniform BpV1GridParams p) {
    uint3 t = uint3(ltid % 8u, ltid / 8u, 0u);
    // Block-uniform decode BEFORE any per-thread early return (the preload
    // barrier below must be reached by all 64 threads).
    // Two-plane dispatch must match backend/vulkan/kernels/Bilagrid.cpp.
    const int layers = (p.L + 1) / 2;
    int block_z_total =
        kPatched != 0 ? p.N * p.m_batch_stride * layers : p.N * layers;
    if (int(bid.z) >= block_z_total) return;

    int idx_block = int(bid.z);
    int zi = 2 * (idx_block % layers); idx_block /= layers;
    int m_batch_i = 0;
    if (kPatched != 0) {
        m_batch_i = idx_block % p.m_batch_stride;
        idx_block /= p.m_batch_stride;
    }
    int ni = idx_block;
    int g_id = kPatched != 0
                   ? ni
                   : (p.has_grid_indices != 0 ? p.grid_indices[ni] : ni);
    int corner_base = g_id * p.L * p.H * p.W * kBpChans;

    // Cooperative preload of the block's corner footprint.
    int base_xi = (int(bid.x) * kBgV1BlockX) / p.mult_x - 1;
    int base_yi = (int(bid.y) * kBgV1BlockY) / p.mult_y - 1;
    int base_zi = zi - 1;
    BgReader r = {p.fp32, p.q16, p.vbounds};
    bg_widen(kVq, kWide, r, corner_base, g_id, p.L * p.H * p.W * kBpChans);

    for (int local = int(ltid); local < kBpCells; local += 64) {
        int lx = local % kBpFootX;
        int ly = (local / kBpFootX) % kBpFootY;
        int lz = local / (kBpFootX * kBpFootY);
        int gxc = min(max(base_xi + lx, 0), p.W - 1);
        int gyc = min(max(base_yi + ly, 0), p.H - 1);
        int gzc = min(max(base_zi + lz, 0), p.L - 1);
        int g_off = corner_base + ((gzc * p.H + gyc) * p.W + gxc) * kBpChans;
        for (int ci = 0; ci < kBpChans; ci++)
            _bp_shmem[_bp_sh_idx(lz, ly, lx, ci)] =
                bg_read(kVq, r, g_off + ci);
    }
    GroupMemoryBarrierWithGroupSync();

    int x_idx = int(bid.x) * kBgV1BlockX + int(t.x);
    int y_idx = int(bid.y) * kBgV1BlockY + int(t.y);
    int xi = x_idx / p.mult_x, xf = x_idx % p.mult_x;
    int yi = y_idx / p.mult_y, yf = y_idx % p.mult_y;
    bool inside = (xi >= 0 && xi < p.W && yi >= 0 && yi < p.H);

    bool slow_path = p.mult_x * p.mult_y == 1 ||
                     (p.mult_x % kBgV1BlockX != 0 ||
                      p.mult_y % kBgV1BlockY != 0);
    if (!inside && slow_path) return;

    float accum[2][kBpChans];
    [ForceUnroll]
    for (int dz = 0; dz < 2; dz++)
    [ForceUnroll]
    for (int ci = 0; ci < kBpChans; ci++) accum[dz][ci] = 0.0f;

    if (inside) {
        int mi_begin = kPatched != 0 ? m_batch_i : 0;
        int mi_end = kPatched != 0 ? p.m : 1;
        int mi_step = kPatched != 0 ? p.m_batch_stride : 1;
        for (int mi = mi_begin; mi < mi_end; mi += mi_step) {
            BgV1Range rng;
            int off_x = 0, off_y = 0;
            if (kPatched != 0) {
                int o = (ni * p.m + mi) * 2;
                off_x = p.offsets[o + 0];
                off_y = p.offsets[o + 1];
                rng = bg_v1_range(xi, yi, xf, yf, p.mult_x, p.mult_y, p.W, p.H,
                                  p.w0, p.h0, off_x, off_y,
                                  min(off_x + p.w, p.w0) - 1,
                                  min(off_y + p.h, p.h0) - 1);
                if (!rng.nonempty && slow_path) continue;
            } else {
                rng = bg_v1_range(xi, yi, xf, yf, p.mult_x, p.mult_y, p.W, p.H,
                                  p.w, p.h, 0, 0, p.w - 1, p.h - 1);
            }

            for (int hi = rng.hi0; hi < rng.hi1; hi++)
            for (int wi = rng.wi0; wi < rng.wi1; wi++) {
                int g_off;
                float x, y;
                if (kPatched != 0) {
                    g_off = (((ni * p.m + mi) * p.h + (hi - off_y)) * p.w +
                             (wi - off_x)) * 3;
                    x = float(wi) / float(p.w0 - 1) * float(p.W - 1);
                    y = float(hi) / float(p.h0 - 1) * float(p.H - 1);
                } else {
                    g_off = ((ni * p.h + hi) * p.w + wi) * 3;
                    x = float(wi) / float(p.w - 1) * float(p.W - 1);
                    y = float(hi) / float(p.h - 1) * float(p.H - 1);
                }
                float sr = rgb_load1(p.rgb, g_off + 0, uint(kRgbFmt));
                float sg = rgb_load1(p.rgb, g_off + 1, uint(kRgbFmt));
                float sb = rgb_load1(p.rgb, g_off + 2, uint(kRgbFmt));
                float z = kC2G_r * sr + kC2G_g * sg + kC2G_b * sb;
                z = min(max(z, 0.0f), 1.0f) * float(p.L - 1);

                BgCells c = bg_cells_uniform(0, p.L, p.H, p.W, kBpChans, x, y,
                                             z);
                if (zi != c.z0 && zi != c.z1 && zi + 1 != c.z0 && zi + 1 != c.z1) continue;

                // Every grid gradient this pixel gives is linear in its
                // incoming one, so a zero one -- a masked pixel, mostly --
                // gives nothing and skips the interpolation below.
                float3 v_out = float3(p.v_output[g_off + 0],
                                      p.v_output[g_off + 1],
                                      p.v_output[g_off + 2]);
                if (all(v_out == float3(0.0f))) continue;

                // Defensive shmem-index clamps (fast-math integer-boundary
                // rationale — see the CUDA kernel).
                int sx0 = max(c.x0 - base_xi, 0);
                int sx1 = min(c.x1 - base_xi, kBpFootX - 1);
                int sy0 = max(c.y0 - base_yi, 0);
                int sy1 = min(c.y1 - base_yi, kBpFootY - 1);
                int sz0 = max(c.z0 - base_zi, 0);
                int sz1 = min(c.z1 - base_zi, kBpFootZ - 1);

                float exposure = 0.0f;
                ColorPPISPParams cp = {float2(0.0f, 0.0f), float2(0.0f, 0.0f), float2(0.0f, 0.0f), float2(0.0f, 0.0f)};
                [ForceUnroll]
                for (int ci = 0; ci < kBpChans; ci++) {
                    float v000 = _bp_shmem[_bp_sh_idx(sz0, sy0, sx0, ci)];
                    float v001 = _bp_shmem[_bp_sh_idx(sz0, sy0, sx1, ci)];
                    float v010 = _bp_shmem[_bp_sh_idx(sz0, sy1, sx0, ci)];
                    float v011 = _bp_shmem[_bp_sh_idx(sz0, sy1, sx1, ci)];
                    float v100 = _bp_shmem[_bp_sh_idx(sz1, sy0, sx0, ci)];
                    float v101 = _bp_shmem[_bp_sh_idx(sz1, sy0, sx1, ci)];
                    float v110 = _bp_shmem[_bp_sh_idx(sz1, sy1, sx0, ci)];
                    float v111 = _bp_shmem[_bp_sh_idx(sz1, sy1, sx1, ci)];
                    float c00 = v000 * (1.0f - c.fx) + v001 * c.fx;
                    float c01 = v010 * (1.0f - c.fx) + v011 * c.fx;
                    float c10 = v100 * (1.0f - c.fx) + v101 * c.fx;
                    float c11 = v110 * (1.0f - c.fx) + v111 * c.fx;
                    float c0 = c00 * (1.0f - c.fy) + c01 * c.fy;
                    float c1 = c10 * (1.0f - c.fy) + c11 * c.fy;
                    _bp_set_param(exposure, cp, ci,
                                  c0 * (1.0f - c.fz) + c1 * c.fz);
                }

                float3 v_rgb;
                float v_e;
                ColorPPISPParams v_cp;
                _bp_transform_bwd(float3(sr, sg, sb), exposure, cp, v_out,
                                  v_rgb, v_e, v_cp);

                [ForceUnroll]
                for (int dz = 0; dz < 2; dz++) {
                    if (zi + dz >= p.L || (zi + dz != c.z0 && zi + dz != c.z1)) continue;
                    float accum_t = bg_v1_accum_t(xi, yi, zi + dz, c);
                    [ForceUnroll]
                    for (int ci = 0; ci < kBpChans; ci++)
                        accum[dz][ci] += accum_t * _bp_get_param(v_e, v_cp, ci);
                }
            }
        }
    }

    [ForceUnroll]
    for (int dz = 0; dz < 2; dz++) {
        if (zi + dz >= p.L) continue;
        int out_idx_start = (((ni * p.L + zi + dz) * p.H + yi) * p.W + xi) * kBpChans;
        [ForceUnroll]
        for (int ci = 0; ci < kBpChans; ci++) {
            if (slow_path) {
                if (bg_finite(accum[dz][ci]) && accum[dz][ci] != 0.0f)
                    atomic_add_f32(&p.v_bilagrid[out_idx_start + ci], accum[dz][ci]);
            } else {
                bg_block_add_64(&p.v_bilagrid[out_idx_start + ci], accum[dz][ci], ltid);
            }
        }
    }
}

// ---------------------------------------------------------------------------
// backward v1: rgb-grad kernel (flat 256)
// ---------------------------------------------------------------------------

struct BpV1RgbParams {
    float* fp32;
    uint* q16;
    float2* vbounds;
    uint* rgb;
    float* v_output;
    float* v_rgb;
    int* offsets;
    int* grid_indices;
    int N, L, H, W, m, h, w, h0, w0;
    int has_grid_indices;
    uint total;
    uint wgs_per_row;
};

[shader("compute")]
[numthreads(256, 1, 1)]
void bilagrid_ppisp_bwd_v1_rgb(uint3 wg: SV_GroupID, uint tid: SV_GroupThreadID,
                               uniform BpV1RgbParams p) {
    uint idx = (wg.y * p.wgs_per_row + wg.x) * 256 + tid;
    if (idx >= p.total) return;

    BpUniformParams u;
    u.fp32 = p.fp32; u.q16 = p.q16; u.vbounds = p.vbounds;
    u.rgb = p.rgb;
    u.offsets = p.offsets; u.grid_indices = p.grid_indices;
    u.N = p.N; u.L = p.L; u.H = p.H; u.W = p.W;
    u.m = p.m; u.h = p.h; u.w = p.w; u.h0 = p.h0; u.w0 = p.w0;
    u.has_grid_indices = p.has_grid_indices;
    u.total = p.total; u.wgs_per_row = p.wgs_per_row;
    int ni, g_id, g_off3;
    float gx, gy;
    _bp_pix(int(idx), u, ni, g_id, g_off3, gx, gy);
    BgReader r = {p.fp32, p.q16, p.vbounds};

    float3 v_out = float3(p.v_output[g_off3 + 0], p.v_output[g_off3 + 1],
                          p.v_output[g_off3 + 2]);

    // The image gradient is linear in the incoming one, so a zero one -- a
    // masked pixel, mostly -- is zero out and skips the corner loads.
    if (all(v_out == float3(0.0f))) {
        p.v_rgb[g_off3 + 0] = 0.0f;
        p.v_rgb[g_off3 + 1] = 0.0f;
        p.v_rgb[g_off3 + 2] = 0.0f;
        return;
    }

    int pix = g_off3 / 3;
    float3 srgb = rgb_load3(p.rgb, pix, uint(kRgbFmt));
    float sr = srgb.x, sg = srgb.y, sb = srgb.z;

    float x = gx * float(p.W - 1);
    float y = gy * float(p.H - 1);
    float gz_raw = kC2G_r * sr + kC2G_g * sg + kC2G_b * sb;
    float gz = min(max(gz_raw, 0.0f), 1.0f);
    bool gz_in_range = (gz_raw >= 0.0f && gz_raw <= 1.0f);
    float z = gz * float(p.L - 1);

    int base = g_id * p.L * p.H * p.W * 9;
    bg_widen(kVq, kWide, r, base, g_id, p.L * p.H * p.W * 9);
    BgCells c = bg_cells_uniform(base, p.L, p.H, p.W, 9, x, y, z);

    float exposure = 0.0f;
    ColorPPISPParams cp = {float2(0.0f, 0.0f), float2(0.0f, 0.0f), float2(0.0f, 0.0f), float2(0.0f, 0.0f)};
    // Keep only xy-interpolated z0/z1 planes (18 floats instead of 72) to avoid register spills.
    float c0_p[9], c1_p[9];
    [ForceUnroll]
    for (int ci = 0; ci < 9; ci++) {
        float c00 = bg_read(kVq, r, c.o[0] + ci) * (1.0f - c.fx) +
                    bg_read(kVq, r, c.o[1] + ci) * c.fx;
        float c01 = bg_read(kVq, r, c.o[2] + ci) * (1.0f - c.fx) +
                    bg_read(kVq, r, c.o[3] + ci) * c.fx;
        float c10 = bg_read(kVq, r, c.o[4] + ci) * (1.0f - c.fx) +
                    bg_read(kVq, r, c.o[5] + ci) * c.fx;
        float c11 = bg_read(kVq, r, c.o[6] + ci) * (1.0f - c.fx) +
                    bg_read(kVq, r, c.o[7] + ci) * c.fx;
        c0_p[ci] = c00 * (1.0f - c.fy) + c01 * c.fy;
        c1_p[ci] = c10 * (1.0f - c.fy) + c11 * c.fy;
        _bp_set_param(exposure, cp, ci, c0_p[ci] * (1.0f - c.fz) + c1_p[ci] * c.fz);
    }

    float3 v_rgb;
    float v_e;
    ColorPPISPParams v_cp;
    _bp_transform_bwd(float3(sr, sg, sb), exposure, cp, v_out, v_rgb, v_e,
                      v_cp);

    float gz_grad = 0.0f;
    [ForceUnroll]
    for (int ci = 0; ci < 9; ci++)
        gz_grad += (c1_p[ci] - c0_p[ci]) * _bp_get_param(v_e, v_cp, ci);
    gz_grad *= float(p.L - 1);
    if (!gz_in_range) gz_grad = 0.0f;
    float vr = v_rgb.x + kC2G_r * gz_grad;
    float vg = v_rgb.y + kC2G_g * gz_grad;
    float vb = v_rgb.z + kC2G_b * gz_grad;
    p.v_rgb[g_off3 + 0] = bg_finite(vr) ? vr : 0.0f;
    p.v_rgb[g_off3 + 1] = bg_finite(vg) ? vg : 0.0f;
    p.v_rgb[g_off3 + 2] = bg_finite(vb) ? vb : 0.0f;
}

// ---------------------------------------------------------------------------
// backward, tile-reduced: v1's per-pixel work once per pixel, then the tile's
// grid gradient summed by one thread a (cell, level) row over a 32-pixel
// chunk, so the cost does not depend on how many levels the tile spans.
// ---------------------------------------------------------------------------

static const int kBptTile = 16;
static const int kBptMaxL = 8;
static const int kBptMaxCells = 3 * 3 * kBptMaxL;

// Tile grid preload + SoA pixel gradients + z-bucket compaction (< 15.5 KB -> 2 WGs/core).
groupshared float _bpt_grid[kBptMaxCells * kBpChans];
groupshared uint _bpt_x0[kBptTile];
groupshared uint _bpt_x1[kBptTile];
groupshared float _bpt_fx[kBptTile];
groupshared uint _bpt_y0[kBptTile];
groupshared uint _bpt_y1[kBptTile];
groupshared float _bpt_fy[kBptTile];
groupshared float _bpt_fz[256];
groupshared float _bpt_gw[kBpChans * 256];
groupshared uint _bpt_z_cnt[kBptMaxL];
groupshared uint _bpt_z_off[kBptMaxL + 1];
groupshared uint _bpt_z_cur[kBptMaxL];
groupshared uint _bpt_z_pix[512];  // pix | (is_z1 << 8)

struct BpTileParams {
    float* fp32;
    uint* q16;
    float2* vbounds;
    uint* rgb;
    float* v_output;
    float* v_bilagrid;
    float* v_rgb;
    int* grid_indices;
    int N, L, H, W, h, w;
    int has_grid_indices;
    int _pad0;
};

[ForceInline]
float _bpt_axis_w(int k, uint k0, uint k1, float f) {
    return (uint(k) == k0 ? 1.0f - f : 0.0f) + (uint(k) == k1 ? f : 0.0f);
}

[shader("compute")]
[numthreads(256, 1, 1)]
void bilagrid_ppisp_bwd_tile(uint3 wg: SV_GroupID, uint tid: SV_GroupThreadID,
                             uniform BpTileParams p) {
    const int ni = int(wg.z);
    const int tx0 = int(wg.x) * kBptTile, ty0 = int(wg.y) * kBptTile;
    const int bx = int(floor(float(tx0) / float(p.w - 1) * float(p.W - 1)));
    const int by = int(floor(float(ty0) / float(p.h - 1) * float(p.H - 1)));
    const int ex = int(floor(float(min(tx0 + kBptTile - 1, p.w - 1)) / float(p.w - 1) * float(p.W - 1)));
    const int ey = int(floor(float(min(ty0 + kBptTile - 1, p.h - 1)) / float(p.h - 1) * float(p.H - 1)));
    const int npx = min(ex - bx + 2, p.W - bx), npy = min(ey - by + 2, p.H - by);
    const int g_id = p.has_grid_indices != 0 ? p.grid_indices[ni] : ni;
    BgReader r = {p.fp32, p.q16, p.vbounds};

    // Preload the tile's grid cells (<= 72 cells) once into _bpt_grid.
    int r_base = g_id * p.L * p.H * p.W * kBpChans;
    bg_widen(kVq, kWide, r, r_base, g_id, p.L * p.H * p.W * kBpChans);
    const int n_grid = npx * npy * p.L * kBpChans;
    for (int i = int(tid); i < n_grid; i += 256) {
        int ci = i % kBpChans, cell = i / kBpChans;
        int l = cell % p.L, pos = cell / p.L;
        int xi = bx + pos % npx, yi = by + pos / npx;
        _bpt_grid[i] = bg_read(kVq, r,
                               r_base + ((l * p.H + yi) * p.W + xi) * kBpChans + ci);
    }
    if (tid < uint(kBptTile)) {
        int wq = min(tx0 + int(tid), p.w - 1);
        float xq = float(wq) / float(p.w - 1) * float(p.W - 1);
        int x0 = int(floor(xq));
        _bpt_x0[tid] = uint(x0 - bx);
        _bpt_x1[tid] = uint(min(x0 + 1, p.W - 1) - bx);
        _bpt_fx[tid] = xq - float(x0);

        int hq = min(ty0 + int(tid), p.h - 1);
        float yq = float(hq) / float(p.h - 1) * float(p.H - 1);
        int y0 = int(floor(yq));
        _bpt_y0[tid] = uint(y0 - by);
        _bpt_y1[tid] = uint(min(y0 + 1, p.H - 1) - by);
        _bpt_fy[tid] = yq - float(y0);
    }
    if (tid < uint(kBptMaxL)) _bpt_z_cnt[tid] = 0u;
    GroupMemoryBarrierWithGroupSync();

    const uint tx = tid & 15u, ty = tid >> 4;
    const int wi = tx0 + int(tx), hi = ty0 + int(ty);
    const bool inside = wi < p.w && hi < p.h;
    const int pix = inside ? ((ni * p.h + hi) * p.w + wi) : 0;
    const int g_off3 = pix * 3;

    uint z0 = 0xffffffffu, z1 = 0xffffffffu;
    float fz = 0.0f;
    if (inside) {
        float3 v_out = float3(p.v_output[g_off3 + 0], p.v_output[g_off3 + 1],
                              p.v_output[g_off3 + 2]);
        float vr = 0.0f, vg = 0.0f, vb = 0.0f;
        if (any(v_out != float3(0.0f))) {
            float3 srgb = rgb_load3(p.rgb, pix, uint(kRgbFmt));
            float gz_raw = kC2G_r * srgb.x + kC2G_g * srgb.y + kC2G_b * srgb.z;
            float gz = min(max(gz_raw, 0.0f), 1.0f);
            bool gz_in_range = (gz_raw >= 0.0f && gz_raw <= 1.0f);
            float z = gz * float(p.L - 1);
            int iz0 = int(floor(z));
            int iz1 = min(iz0 + 1, p.L - 1);
            fz = z - float(iz0);

            int lx0 = int(_bpt_x0[tx]), lx1 = int(_bpt_x1[tx]);
            int ly0 = int(_bpt_y0[ty]), ly1 = int(_bpt_y1[ty]);
            float fx = _bpt_fx[tx], fy = _bpt_fy[ty];
            int o00 = (ly0 * npx + lx0) * p.L;
            int o10 = (ly0 * npx + lx1) * p.L;
            int o01 = (ly1 * npx + lx0) * p.L;
            int o11 = (ly1 * npx + lx1) * p.L;

            float exposure = 0.0f;
            ColorPPISPParams cp = {float2(0.0f, 0.0f), float2(0.0f, 0.0f), float2(0.0f, 0.0f), float2(0.0f, 0.0f)};
            float3 dc0 = float3(0.0f), dc1 = float3(0.0f), dc2 = float3(0.0f);
            [ForceUnroll]
            for (int ci = 0; ci < 9; ci++) {
                float c00 = _bpt_grid[(o00 + iz0) * 9 + ci] * (1.0f - fx) +
                            _bpt_grid[(o10 + iz0) * 9 + ci] * fx;
                float c01 = _bpt_grid[(o01 + iz0) * 9 + ci] * (1.0f - fx) +
                            _bpt_grid[(o11 + iz0) * 9 + ci] * fx;
                float c10 = _bpt_grid[(o00 + iz1) * 9 + ci] * (1.0f - fx) +
                            _bpt_grid[(o10 + iz1) * 9 + ci] * fx;
                float c11 = _bpt_grid[(o01 + iz1) * 9 + ci] * (1.0f - fx) +
                            _bpt_grid[(o11 + iz1) * 9 + ci] * fx;
                float c0 = c00 * (1.0f - fy) + c01 * fy;
                float c1 = c10 * (1.0f - fy) + c11 * fy;
                float dc = c1 - c0;
                if (ci < 3) dc0[ci] = dc;
                else if (ci < 6) dc1[ci - 3] = dc;
                else dc2[ci - 6] = dc;
                _bp_set_param(exposure, cp, ci, c0 * (1.0f - fz) + c1 * fz);
            }

            float3 v_rgb;
            float v_e;
            ColorPPISPParams v_cp;
            _bp_transform_bwd(srgb, exposure, cp, v_out, v_rgb, v_e, v_cp);

            float gz_grad = 0.0f;
            [ForceUnroll]
            for (int ci = 0; ci < 9; ci++) {
                float g = _bp_get_param(v_e, v_cp, ci);
                _bpt_gw[uint(ci) * 256u + tid] = bg_finite(g) ? g : 0.0f;
                if (gz_in_range) {
                    float dc = ci < 3 ? dc0[ci] : (ci < 6 ? dc1[ci - 3] : dc2[ci - 6]);
                    gz_grad += dc * g;
                }
            }
            gz_grad *= float(p.L - 1);
            vr = v_rgb.x + kC2G_r * gz_grad;
            vg = v_rgb.y + kC2G_g * gz_grad;
            vb = v_rgb.z + kC2G_b * gz_grad;
            z0 = uint(iz0);
            z1 = uint(iz1);
            InterlockedAdd(_bpt_z_cnt[z0], 1u);
            if (fz != 0.0f) InterlockedAdd(_bpt_z_cnt[z1], 1u);
        }
        p.v_rgb[g_off3 + 0] = bg_finite(vr) ? vr : 0.0f;
        p.v_rgb[g_off3 + 1] = bg_finite(vg) ? vg : 0.0f;
        p.v_rgb[g_off3 + 2] = bg_finite(vb) ? vb : 0.0f;
    }
    _bpt_fz[tid] = fz;
    GroupMemoryBarrierWithGroupSync();

    if (tid == 0u) {
        uint sum = 0u;
        for (int l = 0; l < p.L; l++) {
            _bpt_z_off[l] = sum;
            _bpt_z_cur[l] = sum;
            sum += _bpt_z_cnt[l];
        }
        _bpt_z_off[p.L] = sum;
    }
    GroupMemoryBarrierWithGroupSync();

    if (_bpt_z_off[p.L] == 0u) return;
    if (z0 != 0xffffffffu) {
        uint pos0;
        InterlockedAdd(_bpt_z_cur[z0], 1u, pos0);
        _bpt_z_pix[pos0] = tid;
        if (fz != 0.0f) {
            uint pos1;
            InterlockedAdd(_bpt_z_cur[z1], 1u, pos1);
            _bpt_z_pix[pos1] = tid | 256u;
        }
    }
    GroupMemoryBarrierWithGroupSync();

    const uint wsize = WaveGetLaneCount();
    const uint nwaves = 256u / wsize;
    const uint wave = tid / wsize;
    const uint lane = tid % wsize;
    const int out_base = ni * p.L * p.H * p.W * kBpChans;

    // Fast path (~90% of tiles): tile sits in one grid cell (npx=2, npy=2).
    if (ex == bx && ey == by && npx == 2 && npy == 2) {
        const int jobs = p.L * 3;
        for (int j0 = 0; j0 < jobs; j0 += int(nwaves)) {
            const int job = j0 + int(wave);
            if (job >= jobs) continue;
            const int l = job % p.L;
            const uint beg = _bpt_z_off[l], end = _bpt_z_off[l + 1];
            if (beg == end) continue;
            const int c0 = (job / p.L) * 3;
            float a00_0 = 0.0f, a00_1 = 0.0f, a00_2 = 0.0f;
            float a10_0 = 0.0f, a10_1 = 0.0f, a10_2 = 0.0f;
            float a01_0 = 0.0f, a01_1 = 0.0f, a01_2 = 0.0f;
            float a11_0 = 0.0f, a11_1 = 0.0f, a11_2 = 0.0f;
            for (uint k = beg + lane; k < end; k += wsize) {
                const uint entry = _bpt_z_pix[k];
                const uint q = entry & 255u;
                const float fzq = _bpt_fz[q];
                const float wz = (entry >= 256u) ? fzq : (1.0f - fzq);
                const float fx = _bpt_fx[q & 15u], fy = _bpt_fy[q >> 4];
                const float wy0 = (1.0f - fy) * wz, wy1 = fy * wz;
                const float w00 = (1.0f - fx) * wy0, w10 = fx * wy0;
                const float w01 = (1.0f - fx) * wy1, w11 = fx * wy1;
                const float g0 = _bpt_gw[uint(c0 + 0) * 256u + q];
                const float g1 = _bpt_gw[uint(c0 + 1) * 256u + q];
                const float g2 = _bpt_gw[uint(c0 + 2) * 256u + q];
                a00_0 += w00 * g0; a00_1 += w00 * g1; a00_2 += w00 * g2;
                a10_0 += w10 * g0; a10_1 += w10 * g1; a10_2 += w10 * g2;
                a01_0 += w01 * g0; a01_1 += w01 * g1; a01_2 += w01 * g2;
                a11_0 += w11 * g0; a11_1 += w11 * g1; a11_2 += w11 * g2;
            }
            const int o00 = out_base + ((l * p.H + by) * p.W + bx) * kBpChans + c0;
            const int o10 = o00 + kBpChans;
            const int o01 = o00 + p.W * kBpChans;
            const int o11 = o01 + kBpChans;
            float t;
            t = WaveActiveSum(a00_0); if (lane == 0u && t != 0.0f && bg_finite(t)) atomic_add_f32(&p.v_bilagrid[o00 + 0], t);
            t = WaveActiveSum(a00_1); if (lane == 0u && t != 0.0f && bg_finite(t)) atomic_add_f32(&p.v_bilagrid[o00 + 1], t);
            t = WaveActiveSum(a00_2); if (lane == 0u && t != 0.0f && bg_finite(t)) atomic_add_f32(&p.v_bilagrid[o00 + 2], t);
            t = WaveActiveSum(a10_0); if (lane == 0u && t != 0.0f && bg_finite(t)) atomic_add_f32(&p.v_bilagrid[o10 + 0], t);
            t = WaveActiveSum(a10_1); if (lane == 0u && t != 0.0f && bg_finite(t)) atomic_add_f32(&p.v_bilagrid[o10 + 1], t);
            t = WaveActiveSum(a10_2); if (lane == 0u && t != 0.0f && bg_finite(t)) atomic_add_f32(&p.v_bilagrid[o10 + 2], t);
            t = WaveActiveSum(a01_0); if (lane == 0u && t != 0.0f && bg_finite(t)) atomic_add_f32(&p.v_bilagrid[o01 + 0], t);
            t = WaveActiveSum(a01_1); if (lane == 0u && t != 0.0f && bg_finite(t)) atomic_add_f32(&p.v_bilagrid[o01 + 1], t);
            t = WaveActiveSum(a01_2); if (lane == 0u && t != 0.0f && bg_finite(t)) atomic_add_f32(&p.v_bilagrid[o01 + 2], t);
            t = WaveActiveSum(a11_0); if (lane == 0u && t != 0.0f && bg_finite(t)) atomic_add_f32(&p.v_bilagrid[o11 + 0], t);
            t = WaveActiveSum(a11_1); if (lane == 0u && t != 0.0f && bg_finite(t)) atomic_add_f32(&p.v_bilagrid[o11 + 1], t);
            t = WaveActiveSum(a11_2); if (lane == 0u && t != 0.0f && bg_finite(t)) atomic_add_f32(&p.v_bilagrid[o11 + 2], t);
        }
        return;
    }

    const int rows = npx * npy * p.L;
    for (int r0 = 0; r0 < rows; r0 += int(nwaves)) {
        const int row = r0 + int(wave);
        if (row >= rows) continue;
        const int l = row % p.L;
        const uint beg = _bpt_z_off[l], end = _bpt_z_off[l + 1];
        if (beg == end) continue;
        const int pos = row / p.L;
        const int kx = pos % npx, ky = pos / npx;
        const int xi = bx + kx, yi = by + ky;
        const int out_row = out_base + ((l * p.H + yi) * p.W + xi) * kBpChans;
        // 3 scalar accumulators at a time avoids any local float[9] stack spill.
        for (int c0 = 0; c0 < kBpChans; c0 += 3) {
            float s0 = 0.0f, s1 = 0.0f, s2 = 0.0f;
            for (uint k = beg + lane; k < end; k += wsize) {
                const uint entry = _bpt_z_pix[k];
                const uint q = entry & 255u;
                const uint qx = q & 15u, qy = q >> 4;
                const float fzq = _bpt_fz[q];
                const float wgt = _bpt_axis_w(kx, _bpt_x0[qx], _bpt_x1[qx], _bpt_fx[qx]) *
                                  _bpt_axis_w(ky, _bpt_y0[qy], _bpt_y1[qy], _bpt_fy[qy]) *
                                  ((entry >= 256u) ? fzq : (1.0f - fzq));
                if (wgt == 0.0f) continue;
                s0 += wgt * _bpt_gw[uint(c0 + 0) * 256u + q];
                s1 += wgt * _bpt_gw[uint(c0 + 1) * 256u + q];
                s2 += wgt * _bpt_gw[uint(c0 + 2) * 256u + q];
            }
            float t;
            t = WaveActiveSum(s0); if (lane == 0u && t != 0.0f && bg_finite(t)) atomic_add_f32(&p.v_bilagrid[out_row + c0 + 0], t);
            t = WaveActiveSum(s1); if (lane == 0u && t != 0.0f && bg_finite(t)) atomic_add_f32(&p.v_bilagrid[out_row + c0 + 1], t);
            t = WaveActiveSum(s2); if (lane == 0u && t != 0.0f && bg_finite(t)) atomic_add_f32(&p.v_bilagrid[out_row + c0 + 2], t);
        }
    }
}

// ---------------------------------------------------------------------------
// backward v2: fused SCATTER (thread per pixel) -- alternative arm to the
// v1 grid+rgb split. Reuses the v1 `_rgb` per-pixel transform-backward and
// additionally scatters w_corner * grad_weight to the 8 corners (atomicAdd),
// so it computes grid-grad and image-grad in one pass. Image-grad is always
// on for RGB PPISP (mirrors the CUDA v2 <NEEDS_IMAGE_GRAD=true>). Uniform
// only (the engine path); supports grid_indices.
// ---------------------------------------------------------------------------

struct BpV2Params {
    float* fp32;
    uint* q16;
    float2* vbounds;
    uint* rgb;
    float* v_output;
    float* v_bilagrid;
    float* v_rgb;
    int* grid_indices;
    int N, L, H, W, h, w;
    int has_grid_indices;
    uint total;
    uint wgs_per_row;
    uint _pad0;
};

[shader("compute")]
[numthreads(256, 1, 1)]
void bilagrid_ppisp_bwd_v2(uint3 wg: SV_GroupID, uint tid: SV_GroupThreadID,
                           uniform BpV2Params p) {
    uint idx = (wg.y * p.wgs_per_row + wg.x) * 256 + tid;
    if (idx >= p.total) return;
    int tmp = int(idx);
    int wi = tmp % p.w; tmp /= p.w;
    int hi = tmp % p.h; tmp /= p.h;
    int ni = tmp;
    int g_id = p.has_grid_indices != 0 ? p.grid_indices[ni] : ni;
    int g_off3 = ((ni * p.h + hi) * p.w + wi) * 3;
    BgReader r = {p.fp32, p.q16, p.vbounds};

    float3 v_out = float3(p.v_output[g_off3 + 0], p.v_output[g_off3 + 1],
                          p.v_output[g_off3 + 2]);

    // The image gradient is linear in the incoming one, so a zero one -- a
    // masked pixel, mostly -- is zero out and skips the corner loads.
    if (all(v_out == float3(0.0f))) {
        p.v_rgb[g_off3 + 0] = 0.0f;
        p.v_rgb[g_off3 + 1] = 0.0f;
        p.v_rgb[g_off3 + 2] = 0.0f;
        return;
    }

    int pix = g_off3 / 3;
    float3 srgb = rgb_load3(p.rgb, pix, uint(kRgbFmt));
    float sr = srgb.x, sg = srgb.y, sb = srgb.z;

    float x = float(wi) / float(p.w - 1) * float(p.W - 1);
    float y = float(hi) / float(p.h - 1) * float(p.H - 1);
    float gz_raw = kC2G_r * sr + kC2G_g * sg + kC2G_b * sb;
    float gz = min(max(gz_raw, 0.0f), 1.0f);
    bool gz_in_range = (gz_raw >= 0.0f && gz_raw <= 1.0f);
    float z = gz * float(p.L - 1);

    // Grid VALUES are read from the g_id slot (`base`); the grid GRADIENT is
    // scattered into the per-batch buffer indexed by ni (`out_base`) -- matches
    // v1's split (reads g_id, writes ni). With grid_indices these differ and
    // the grad buffer is only [C_batch, ...], so scattering to g_id is OOB.
    int base = g_id * p.L * p.H * p.W * 9;
    bg_widen(kVq, kWide, r, base, g_id, p.L * p.H * p.W * 9);
    int out_base = ni * p.L * p.H * p.W * 9;
    BgCells c = bg_cells_uniform(base, p.L, p.H, p.W, 9, x, y, z);
    float w8[8];
    bg_corner_weights(c, w8);

    float exposure = 0.0f;
    ColorPPISPParams cp = {float2(0.0f, 0.0f), float2(0.0f, 0.0f), float2(0.0f, 0.0f), float2(0.0f, 0.0f)};
    [ForceUnroll]
    for (int ci = 0; ci < 9; ci++)
        _bp_set_param(exposure, cp, ci, bg_trilerp(kVq, r, c, ci));

    float3 v_rgb;
    float v_e;
    ColorPPISPParams v_cp;
    _bp_transform_bwd(float3(sr, sg, sb), exposure, cp, v_out, v_rgb, v_e, v_cp);

    // scatter param grad to the 8 corners + accumulate the gz (color->z) chain.
    float d8[8];
    bg_dwdz(c, d8);
    float gz_grad = 0.0f;
    [ForceUnroll]
    for (int corner = 0; corner < 8; corner++) {
        int wbase = c.o[corner] - base + out_base;  // per-batch scatter target
        float trilerp = 0.0f;
        [ForceUnroll]
        for (int ci = 0; ci < 9; ci++) {
            float gw = _bp_get_param(v_e, v_cp, ci);
            trilerp += bg_read(kVq, r, c.o[corner] + ci) * gw;
            float aa = w8[corner] * gw;
            if (aa != 0.0f && bg_finite(aa))
                atomic_add_f32(&p.v_bilagrid[wbase + ci], aa);
        }
        gz_grad += d8[corner] * float(p.L - 1) * trilerp;
    }

    if (!gz_in_range) gz_grad = 0.0f;
    float vr = v_rgb.x + kC2G_r * gz_grad;
    float vg = v_rgb.y + kC2G_g * gz_grad;
    float vb = v_rgb.z + kC2G_b * gz_grad;
    p.v_rgb[g_off3 + 0] = bg_finite(vr) ? vr : 0.0f;
    p.v_rgb[g_off3 + 1] = bg_finite(vg) ? vg : 0.0f;
    p.v_rgb[g_off3 + 2] = bg_finite(vb) ? vb : 0.0f;
}
