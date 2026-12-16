// Affine (12-channel) bilateral-grid samplers (Vulkan backend), mirroring
// kernels/bilagrid/BilagridSampleFwd.cu, BilagridSampleBwd_kernel.cuh,
// BilagridUniformSampleFwd_kernel.cuh, BilagridUniformSampleBwdV1_kernel.cuh
// and BilagridUniformSampleBwdV2_kernel.cuh (uniform + PATCHED variants).
//
// Spec constants (IDs by declaration order — dispatches must pass ALL):
//   0: kValueQuant  — bit 0: 16-bit packed + bounds, bit 1: wide table
//   1: kPatched     — 0 = uniform, 1 = patched (offsets + h0/w0)
//   2: kCoordsGrad  — bilagrid_sample_bwd only: also write v_coords
//   3: kRgbFmt, 4: kOutFmt — the uniform / patched samplers' image formats

#include "bilagrid_common.slang"
#include "rgb_format.slang"

[SpecializationConstant]
const int kValueQuant = 0;
// Bit 0: 16-bit values; bit 1: per-grid 64-bit bases (bg_widen).
#define kVq ((kValueQuant & 1) != 0)
#define kWide ((kValueQuant & 2) != 0)
[SpecializationConstant]
const int kPatched = 0;
[SpecializationConstant]
const int kCoordsGrad = 0;
// The image formats (core/PixelFormat.h), fixed per pipeline: read per load
// from the params, they cost the v1 grid kernel ~15%.
[SpecializationConstant]
const int kRgbFmt = 0;
[SpecializationConstant]
const int kOutFmt = 0;

// ---------------------------------------------------------------------------
// bilagrid_sample_forward / backward (per-pixel coords, [N,m,h,w])
// ---------------------------------------------------------------------------

struct BgSampleParams {
    float* fp32;
    uint* q16;
    float2* vbounds;
    float* coords;      // [N,m,h,w,2]
    float* rgb;         // [N,m,h,w,3]
    float* out_or_vout; // fwd: output; bwd: v_output
    float* v_bilagrid;  // bwd only
    float* v_coords;    // bwd only (kCoordsGrad)
    float* v_rgb;       // bwd only
    int N, L, H, W, m, h, w;
    uint total;
    uint wgs_per_row;
    uint _pad0;
};

[shader("compute")]
[numthreads(256, 1, 1)]
void bilagrid_sample_fwd(uint3 wg: SV_GroupID, uint tid: SV_GroupThreadID,
                         uniform BgSampleParams p) {
    uint idx = (wg.y * p.wgs_per_row + wg.x) * 256 + tid;
    if (idx >= p.total) return;
    int g_off = int(idx);

    BgReader r = {p.fp32, p.q16, p.vbounds};
    float sr = p.rgb[3 * g_off + 0];
    float sg = p.rgb[3 * g_off + 1];
    float sb = p.rgb[3 * g_off + 2];

    int tmp = g_off;
    tmp /= p.w; tmp /= p.h; tmp /= p.m;
    int ni = tmp;

    float gx = p.coords[2 * g_off + 0];
    float gy = p.coords[2 * g_off + 1];
    float gz = kC2G_r * sr + kC2G_g * sg + kC2G_b * sb;
    float x = gx * float(p.W - 1);
    float y = gy * float(p.H - 1);
    float z = gz * float(p.L - 1);

    int base = ni * p.L * p.H * p.W * 12;
    BgCells c = bg_cells_clamped(base, p.L, p.H, p.W, 12, x, y, z);

    float d[3] = {0.0f, 0.0f, 0.0f};
    float coeff[4] = {sr, sg, sb, 1.0f};
    [ForceUnroll]
    for (int ci = 0; ci < 12; ci++) {
        float val = bg_trilerp(kVq, r, c, ci);
        d[ci / 4] += val * coeff[ci % 4];
    }

    p.out_or_vout[3 * g_off + 0] = d[0];
    p.out_or_vout[3 * g_off + 1] = d[1];
    p.out_or_vout[3 * g_off + 2] = d[2];
}

[shader("compute")]
[numthreads(256, 1, 1)]
void bilagrid_sample_bwd(uint3 wg: SV_GroupID, uint tid: SV_GroupThreadID,
                         uniform BgSampleParams p) {
    uint idx = (wg.y * p.wgs_per_row + wg.x) * 256 + tid;
    if (idx >= p.total) return;
    int g_off = int(idx);
    int tmp = g_off;
    tmp /= p.w; tmp /= p.h; tmp /= p.m;
    int ni = tmp;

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

    int base = ni * p.L * p.H * p.W * 12;
    BgCells c = bg_cells_clamped(base, p.L, p.H, p.W, 12, x, y, z);

    float w8[8];
    bg_corner_weights(c, w8);

    float dcol[3] = {p.out_or_vout[3 * g_off + 0], p.out_or_vout[3 * g_off + 1],
                     p.out_or_vout[3 * g_off + 2]};
    float coeff[4] = {sr, sg, sb, 1.0f};
    float v[3] = {0.0f, 0.0f, 0.0f};

    [ForceUnroll]
    for (int ci = 0; ci < 12; ci++) {
        int si = ci % 4, di = ci / 4;
        float grad_weight = coeff[si] * dcol[di];
        [ForceUnroll]
        for (int corner = 0; corner < 8; corner++)
            atomic_add_f32(&p.v_bilagrid[c.o[corner] + ci],
                           w8[corner] * grad_weight);
        if (si < 3) {
            float val = bg_trilerp(kVq, r, c, ci);
            v[si] += val * dcol[di];
        }
    }

    float d8[8];
    bg_dwdz(c, d8);
    float gx_grad = 0.0f, gy_grad = 0.0f, gz_grad = 0.0f;
    [ForceUnroll]
    for (int corner = 0; corner < 8; corner++) {
        float trilerp = 0.0f;
        [ForceUnroll]
        for (int ci = 0; ci < 12; ci++) {
            float gv = bg_read(kVq, r, c.o[corner] + ci);
            trilerp += gv * coeff[ci % 4] * dcol[ci / 4];
        }
        if (kCoordsGrad != 0) {
            float wy = (corner & 2) != 0 ? c.fy : 1.0f - c.fy;
            float wz = (corner & 4) != 0 ? c.fz : 1.0f - c.fz;
            float wx = (corner & 1) != 0 ? c.fx : 1.0f - c.fx;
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
    p.v_rgb[3 * g_off + 0] = v[0] + kC2G_r * gz_grad;
    p.v_rgb[3 * g_off + 1] = v[1] + kC2G_g * gz_grad;
    p.v_rgb[3 * g_off + 2] = v[2] + kC2G_b * gz_grad;
}

// ---------------------------------------------------------------------------
// uniform / patched forward
// ---------------------------------------------------------------------------

struct BgUniformParams {
    float* fp32;
    uint* q16;
    float2* vbounds;
    uint* rgb;           // [N,(m,)h,w,3]
    uint* output;        // fwd out / bwd v_output
    int* offsets;         // [N,m,2] (kPatched)
    int* grid_indices;    // [N] (!kPatched; has_grid_indices)
    int N, L, H, W, m, h, w, h0, w0;
    int has_grid_indices;
    uint total;
    uint wgs_per_row;
};

// Decodes (ni, mi, hi, wi, g_id, g_offset(*3), gx, gy) for the fused
// uniform/patched samplers. `kPatched` selects the layout at specialization
// time; callers pass or_fallback'd (never-null) offsets / grid_indices.
struct BgPix {
    int ni, mi, hi, wi, g_id, g_off3;
    float gx, gy;
};

[ForceInline]
BgPix _bg_pix(int idx, int m, int h, int w, int h0, int w0, int* offsets,
              int* grid_indices, int has_grid_indices) {
    BgPix q;
    int tmp = idx;
    q.wi = tmp % w; tmp /= w;
    q.hi = tmp % h; tmp /= h;
    if (kPatched != 0) {
        q.mi = tmp % m; tmp /= m;
    } else {
        q.mi = 0;
    }
    q.ni = tmp;
    if (kPatched != 0) {
        q.g_id = q.ni;
        int o = (q.ni * m + q.mi) * 2;
        q.gx = float(q.wi + offsets[o + 0]) / float(w0 - 1);
        q.gy = float(q.hi + offsets[o + 1]) / float(h0 - 1);
        q.g_off3 = (((q.ni * m + q.mi) * h + q.hi) * w + q.wi) * 3;
    } else {
        q.g_id = has_grid_indices != 0 ? grid_indices[q.ni] : q.ni;
        q.gx = float(q.wi) / float(w - 1);
        q.gy = float(q.hi) / float(h - 1);
        q.g_off3 = ((q.ni * h + q.hi) * w + q.wi) * 3;
    }
    return q;
}

[shader("compute")]
[numthreads(256, 1, 1)]
void bilagrid_affine_fwd(uint3 wg: SV_GroupID, uint tid: SV_GroupThreadID,
                         uniform BgUniformParams p) {
    uint idx = (wg.y * p.wgs_per_row + wg.x) * 256 + tid;
    // No early return: rgb_store3's float16 pairs need every lane.
    bool active = idx < p.total;
    BgPix q = _bg_pix(int(active ? idx : 0u), p.m, p.h, p.w, p.h0, p.w0, p.offsets,
                      p.grid_indices, p.has_grid_indices);
    BgReader r = {p.fp32, p.q16, p.vbounds};

    float3 srgb = rgb_load3(p.rgb, q.g_off3 / 3, uint(kRgbFmt));
    float sr = srgb.x, sg = srgb.y, sb = srgb.z;

    float gz = kC2G_r * sr + kC2G_g * sg + kC2G_b * sb;
    gz = min(max(gz, 0.0f), 1.0f);
    float x = q.gx * float(p.W - 1);
    float y = q.gy * float(p.H - 1);
    float z = gz * float(p.L - 1);

    int base = q.g_id * p.L * p.H * p.W * 12;
    bg_widen(kVq, kWide, r, base, q.g_id, p.L * p.H * p.W * 12);
    BgCells c = bg_cells_uniform(base, p.L, p.H, p.W, 12, x, y, z);

    float d[3] = {0.0f, 0.0f, 0.0f};
    float coeff[4] = {sr, sg, sb, 1.0f};
    [ForceUnroll]
    for (int ci = 0; ci < 12; ci++) {
        float val = bg_trilerp(kVq, r, c, ci);
        d[ci / 4] += val * coeff[ci % 4];
    }

    float3 out_rgb = float3(bg_finite(d[0]) ? d[0] : 0.5f,
                            bg_finite(d[1]) ? d[1] : 0.5f,
                            bg_finite(d[2]) ? d[2] : 0.5f);
    rgb_store3(p.output, idx, out_rgb, uint(kOutFmt), active);
}

// ---------------------------------------------------------------------------
// backward v1: grid-grad kernel (8x8x1 blocks, exact CUDA geometry)
// ---------------------------------------------------------------------------

struct BgV1GridParams {
    uint* rgb;            // [N,(m,)h,w,3]
    float* v_output;
    float* v_bilagrid;     // [N,L,H,W,12] (batch-slot indexed)
    int* offsets;          // kPatched
    int* grid_indices;     // unused by the affine grid kernel (mirrors CUDA)
    int N, L, H, W, m, h, w, h0, w0;
    int mult_x, mult_y, m_batch_stride;
    int has_grid_indices;
    int _pad0;
};

[shader("compute")]
// Flat 64-thread workgroup (X must be a multiple of the pinned subgroup
// size); logical 8x8 decode below matches the CUDA block geometry.
[numthreads(64, 1, 1)]
void bilagrid_affine_bwd_v1_grid(uint3 bid: SV_GroupID, uint ltid: SV_GroupThreadID,
                                 uniform BgV1GridParams p) {
    uint3 t = uint3(ltid % 8u, ltid / 8u, 0u);
    int idx = int(bid.z);
    bool inside;
    int zi, m_batch_i = 0, ni;
    if (kPatched != 0) {
        inside = idx < p.N * p.m_batch_stride * p.L;
        zi = idx % p.L; idx /= p.L;
        m_batch_i = idx % p.m_batch_stride; idx /= p.m_batch_stride;
        ni = idx;
    } else {
        inside = idx < p.N * p.L;
        zi = idx % p.L; idx /= p.L;
        ni = idx;
    }

    int x_idx = int(bid.x) * kBgV1BlockX + int(t.x);
    int y_idx = int(bid.y) * kBgV1BlockY + int(t.y);
    int xi = x_idx / p.mult_x, xf = x_idx % p.mult_x;
    int yi = y_idx / p.mult_y, yf = y_idx % p.mult_y;
    inside = inside && (xi >= 0 && xi < p.W && yi >= 0 && yi < p.H);

    bool slow_path = p.mult_x * p.mult_y == 1 ||
                     (p.mult_x % kBgV1BlockX != 0 ||
                      p.mult_y % kBgV1BlockY != 0);
    if (!inside && slow_path) return;

    float accum[12];
    [ForceUnroll]
    for (int ci = 0; ci < 12; ci++) accum[ci] = 0.0f;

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

                BgCells c = bg_cells_uniform(0, p.L, p.H, p.W, 12, x, y, z);
                if (zi != c.z0 && zi != c.z1) continue;

                float accum_t = bg_v1_accum_t(xi, yi, zi, c);

                float dcol[3] = {p.v_output[g_off + 0], p.v_output[g_off + 1],
                                 p.v_output[g_off + 2]};
                // Linear in the incoming gradient: a zero one -- a masked
                // pixel, mostly -- adds nothing to any channel.
                if (dcol[0] == 0.0f && dcol[1] == 0.0f && dcol[2] == 0.0f)
                    continue;
                float coeff[4] = {sr, sg, sb, 1.0f};
                [ForceUnroll]
                for (int ci = 0; ci < 12; ci++)
                    accum[ci] += accum_t * coeff[ci % 4] * dcol[ci / 4];
            }
        }
    }

    int out_idx_start = (((ni * p.L + zi) * p.H + yi) * p.W + xi) * 12;

    if (slow_path) {
        [ForceUnroll]
        for (int ci = 0; ci < 12; ci++) {
            if (bg_finite(accum[ci]) && accum[ci] != 0.0f)
                atomic_add_f32(&p.v_bilagrid[out_idx_start + ci], accum[ci]);
        }
        return;
    }

    [ForceUnroll]
    for (int ci = 0; ci < 12; ci++)
        bg_block_add_64(&p.v_bilagrid[out_idx_start + ci], accum[ci], ltid);
}

// ---------------------------------------------------------------------------
// backward v1: rgb-grad kernel (flat 256)
// ---------------------------------------------------------------------------

struct BgV1RgbParams {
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
void bilagrid_affine_bwd_v1_rgb(uint3 wg: SV_GroupID,
                                uint tid: SV_GroupThreadID,
                                uniform BgV1RgbParams p) {
    uint idx = (wg.y * p.wgs_per_row + wg.x) * 256 + tid;
    if (idx >= p.total) return;
    BgPix q = _bg_pix(int(idx), p.m, p.h, p.w, p.h0, p.w0, p.offsets,
                      p.grid_indices, p.has_grid_indices);
    BgReader r = {p.fp32, p.q16, p.vbounds};

    float3 srgb = rgb_load3(p.rgb, q.g_off3 / 3, uint(kRgbFmt));
    float sr = srgb.x, sg = srgb.y, sb = srgb.z;
    float dcol[3] = {p.v_output[q.g_off3 + 0], p.v_output[q.g_off3 + 1],
                     p.v_output[q.g_off3 + 2]};

    // The image gradient is linear in the incoming one, so a zero one -- a
    // masked pixel, mostly -- is zero out and skips the corner loads.
    if (dcol[0] == 0.0f && dcol[1] == 0.0f && dcol[2] == 0.0f) {
        p.v_rgb[q.g_off3 + 0] = 0.0f;
        p.v_rgb[q.g_off3 + 1] = 0.0f;
        p.v_rgb[q.g_off3 + 2] = 0.0f;
        return;
    }

    float x = q.gx * float(p.W - 1);
    float y = q.gy * float(p.H - 1);
    float gz_raw = kC2G_r * sr + kC2G_g * sg + kC2G_b * sb;
    float gz = min(max(gz_raw, 0.0f), 1.0f);
    bool gz_in_range = (gz_raw >= 0.0f && gz_raw <= 1.0f);
    float z = gz * float(p.L - 1);

    int base = q.g_id * p.L * p.H * p.W * 12;
    bg_widen(kVq, kWide, r, base, q.g_id, p.L * p.H * p.W * 12);
    BgCells c = bg_cells_uniform(base, p.L, p.H, p.W, 12, x, y, z);

    float coeff[4] = {sr, sg, sb, 1.0f};
    float v[3] = {0.0f, 0.0f, 0.0f};
    float gz_grad = 0.0f;
    [ForceUnroll]
    for (int ci = 0; ci < 12; ci++) {
        float c00 = bg_read(kVq, r, c.o[0] + ci) * (1.0f - c.fx) +
                    bg_read(kVq, r, c.o[1] + ci) * c.fx;
        float c01 = bg_read(kVq, r, c.o[2] + ci) * (1.0f - c.fx) +
                    bg_read(kVq, r, c.o[3] + ci) * c.fx;
        float c10 = bg_read(kVq, r, c.o[4] + ci) * (1.0f - c.fx) +
                    bg_read(kVq, r, c.o[5] + ci) * c.fx;
        float c11 = bg_read(kVq, r, c.o[6] + ci) * (1.0f - c.fx) +
                    bg_read(kVq, r, c.o[7] + ci) * c.fx;
        float c0 = c00 * (1.0f - c.fy) + c01 * c.fy;
        float c1 = c10 * (1.0f - c.fy) + c11 * c.fy;
        int si = ci % 4, di = ci / 4;
        if (si < 3) v[si] += (c0 * (1.0f - c.fz) + c1 * c.fz) * dcol[di];
        gz_grad += (c1 - c0) * coeff[si] * dcol[di];
    }
    gz_grad *= float(p.L - 1);
    if (!gz_in_range) gz_grad = 0.0f;
    float vr = v[0] + kC2G_r * gz_grad;
    float vg = v[1] + kC2G_g * gz_grad;
    float vb = v[2] + kC2G_b * gz_grad;
    p.v_rgb[q.g_off3 + 0] = bg_finite(vr) ? vr : 0.0f;
    p.v_rgb[q.g_off3 + 1] = bg_finite(vg) ? vg : 0.0f;
    p.v_rgb[q.g_off3 + 2] = bg_finite(vb) ? vb : 0.0f;
}

// ---------------------------------------------------------------------------
// backward v2 (flat; per-corner atomic scatter + fused rgb grad)
// ---------------------------------------------------------------------------

struct BgV2Params {
    float* fp32;
    uint* q16;
    float2* vbounds;
    uint* rgb;
    float* v_output;
    float* v_bilagrid;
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
void bilagrid_affine_bwd_v2(uint3 wg: SV_GroupID, uint tid: SV_GroupThreadID,
                            uniform BgV2Params p) {
    uint idx = (wg.y * p.wgs_per_row + wg.x) * 256 + tid;
    if (idx >= p.total) return;
    int tmp = int(idx);
    int wi = tmp % p.w; tmp /= p.w;
    int hi = tmp % p.h; tmp /= p.h;
    int mi = 0;
    if (kPatched != 0) { mi = tmp % p.m; tmp /= p.m; }
    int ni = tmp;
    // Reads use g_id (camera grid slot); writes use ni (per-batch grad buffer).
    int g_id = (kPatched == 0 && p.has_grid_indices != 0) ? p.grid_indices[ni] : ni;
    BgReader r = {p.fp32, p.q16, p.vbounds};
    int wide_base = 0;
    bg_widen(kVq, kWide, r, wide_base, g_id, p.L * p.H * p.W * 12);

    int g_off;
    float x, y;
    if (kPatched != 0) {
        g_off = (((ni * p.m + mi) * p.h + hi) * p.w + wi) * 3;
        int o = (ni * p.m + mi) * 2;
        x = float(wi + p.offsets[o + 0]) / float(p.w0 - 1) * float(p.W - 1);
        y = float(hi + p.offsets[o + 1]) / float(p.h0 - 1) * float(p.H - 1);
    } else {
        g_off = ((ni * p.h + hi) * p.w + wi) * 3;
        x = float(wi) / float(p.w - 1) * float(p.W - 1);
        y = float(hi) / float(p.h - 1) * float(p.H - 1);
    }

    float sr = rgb_load1(p.rgb, g_off + 0, uint(kRgbFmt));
    float sg = rgb_load1(p.rgb, g_off + 1, uint(kRgbFmt));
    float sb = rgb_load1(p.rgb, g_off + 2, uint(kRgbFmt));
    sr = bg_finite(sr) ? sr : 0.5f;
    sg = bg_finite(sg) ? sg : 0.5f;
    sb = bg_finite(sb) ? sb : 0.5f;

    float gz_raw = kC2G_r * sr + kC2G_g * sg + kC2G_b * sb;
    float gz = min(max(gz_raw, 0.0f), 1.0f);
    bool gz_in_range = (gz_raw >= 0.0f && gz_raw <= 1.0f);
    float z = gz * float(p.L - 1);

    int x0 = int(floor(x)), y0 = int(floor(y)), z0 = int(floor(z));
    int x1 = min(x0 + 1, p.W - 1);
    int y1 = min(y0 + 1, p.H - 1);
    int z1 = min(z0 + 1, p.L - 1);
    float fx = x - float(x0), fy = y - float(y0), fz = z - float(z0);

    float dr = p.v_output[g_off + 0];
    float dg = p.v_output[g_off + 1];
    float db = p.v_output[g_off + 2];
    dr = bg_finite(dr) ? dr : 0.0f;
    dg = bg_finite(dg) ? dg : 0.0f;
    db = bg_finite(db) ? db : 0.0f;
    float dcol[3] = {dr, dg, db};
    float coeff[4] = {sr, sg, sb, 1.0f};

    float v[3] = {0.0f, 0.0f, 0.0f};
    float gz_grad = 0.0f;

    for (int corner = 0; corner < 8; corner++) {
        int xi = (corner & 1) != 0 ? x1 : x0;
        int yi = (corner & 2) != 0 ? y1 : y0;
        int zi = (corner & 4) != 0 ? z1 : z0;

        float dfdz = ((corner & 1) != 0 ? fx : (1.0f - fx)) *
                     ((corner & 2) != 0 ? fy : (1.0f - fy)) *
                     ((corner & 4) != 0 ? 1.0f : -1.0f);
        float f = dfdz * ((corner & 4) != 0 ? fz : (fz - 1.0f));

        // READ grid values from the g_id slot; SCATTER grad into the per-batch
        // buffer indexed by ni (g_id == ni for PATCHED).
        int cellidx = ((zi * p.H + yi) * p.W + xi);
        int rbase = (g_id * (p.L * p.H * p.W) + cellidx) * 12;
        if (kWide) rbase = wide_base + cellidx * 12;
        int wbase = (ni  * (p.L * p.H * p.W) + cellidx) * 12;

        if (kPatched != 0) {
            // PATCHED CUDA ordering: gz chain accumulated inline per channel.
            [ForceUnroll]
            for (int ci = 0; ci < 12; ci++) {
                int si = ci % 4, di = ci / 4;
                float gv = bg_read(kVq, r, rbase + ci);
                if (si < 3) v[si] += gv * f * dcol[di];
                float grad_weight = coeff[si] * dcol[di];
                gz_grad += dfdz * float(p.L - 1) * gv * grad_weight;
                atomic_add_f32(&p.v_bilagrid[wbase + ci], f * grad_weight);
            }
        } else {
            float trilerp = 0.0f;
            [ForceUnroll]
            for (int ci = 0; ci < 12; ci++) {
                int si = ci % 4, di = ci / 4;
                float gv = bg_read(kVq, r, rbase + ci);
                if (si < 3) v[si] += gv * f * dcol[di];
                float grad_weight = coeff[si] * dcol[di];
                trilerp += gv * grad_weight;
                atomic_add_f32(&p.v_bilagrid[wbase + ci], f * grad_weight);
            }
            gz_grad += dfdz * float(p.L - 1) * trilerp;
        }
    }

    if (!gz_in_range) gz_grad = 0.0f;
    p.v_rgb[g_off + 0] = v[0] + kC2G_r * gz_grad;
    p.v_rgb[g_off + 1] = v[1] + kC2G_g * gz_grad;
    p.v_rgb[g_off + 2] = v[2] + kC2G_b * gz_grad;
}

// ---------------------------------------------------------------------------
// backward, tile-reduced: single-pass image+grid grad over 16x16 tiles
// ---------------------------------------------------------------------------

static const int kBatTile = 16;
static const int kBatMaxL = 8;

// Preloaded tile grid (<= 864 floats) reuses _bat_pix before gradient scatter.
groupshared uint _bat_x0[kBatTile];
groupshared uint _bat_x1[kBatTile];
groupshared float _bat_fx[kBatTile];
groupshared uint _bat_y0[kBatTile];
groupshared uint _bat_y1[kBatTile];
groupshared float _bat_fy[kBatTile];
groupshared float _bat_fz[256];
groupshared float _bat_pix[6 * 256];
groupshared uint _bat_z_cnt[kBatMaxL];
groupshared uint _bat_z_off[kBatMaxL + 1];
groupshared uint _bat_z_cur[kBatMaxL];
groupshared uint _bat_z_pix[512];  // pix | (is_z1 << 8)

struct BaTileParams {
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
float _bat_axis_w(int k, uint k0, uint k1, float f) {
    return (uint(k) == k0 ? 1.0f - f : 0.0f) + (uint(k) == k1 ? f : 0.0f);
}

[shader("compute")]
[numthreads(256, 1, 1)]
void bilagrid_affine_bwd_tile(uint3 wg: SV_GroupID, uint tid: SV_GroupThreadID,
                              uniform BaTileParams p) {
    const int ni = int(wg.z);
    const int tx0 = int(wg.x) * kBatTile, ty0 = int(wg.y) * kBatTile;
    const int bx = int(floor(float(tx0) / float(p.w - 1) * float(p.W - 1)));
    const int by = int(floor(float(ty0) / float(p.h - 1) * float(p.H - 1)));
    const int ex = int(floor(float(min(tx0 + kBatTile - 1, p.w - 1)) / float(p.w - 1) * float(p.W - 1)));
    const int ey = int(floor(float(min(ty0 + kBatTile - 1, p.h - 1)) / float(p.h - 1) * float(p.H - 1)));
    const int npx = min(ex - bx + 2, p.W - bx), npy = min(ey - by + 2, p.H - by);
    const int g_id = p.has_grid_indices != 0 ? p.grid_indices[ni] : ni;
    BgReader r = {p.fp32, p.q16, p.vbounds};

    // Preload the tile's grid cells (<= 72 cells = 864 floats) into _bat_pix.
    int r_base = g_id * p.L * p.H * p.W * 12;
    bg_widen(kVq, kWide, r, r_base, g_id, p.L * p.H * p.W * 12);
    const int n_grid = npx * npy * p.L * 12;
    for (int i = int(tid); i < n_grid; i += 256) {
        int ci = i % 12, cell = i / 12;
        int l = cell % p.L, pos = cell / p.L;
        int xi = bx + pos % npx, yi = by + pos / npx;
        _bat_pix[i] = bg_read(kVq, r,
                              r_base + ((l * p.H + yi) * p.W + xi) * 12 + ci);
    }
    if (tid < uint(kBatTile)) {
        int wq = min(tx0 + int(tid), p.w - 1);
        float xq = float(wq) / float(p.w - 1) * float(p.W - 1);
        int x0 = int(floor(xq));
        _bat_x0[tid] = uint(x0 - bx);
        _bat_x1[tid] = uint(min(x0 + 1, p.W - 1) - bx);
        _bat_fx[tid] = xq - float(x0);

        int hq = min(ty0 + int(tid), p.h - 1);
        float yq = float(hq) / float(p.h - 1) * float(p.H - 1);
        int y0 = int(floor(yq));
        _bat_y0[tid] = uint(y0 - by);
        _bat_y1[tid] = uint(min(y0 + 1, p.H - 1) - by);
        _bat_fy[tid] = yq - float(y0);
    }
    if (tid < uint(kBatMaxL)) _bat_z_cnt[tid] = 0u;
    GroupMemoryBarrierWithGroupSync();

    const uint tx = tid & 15u, ty = tid >> 4;
    const int wi = tx0 + int(tx), hi = ty0 + int(ty);
    const bool inside = wi < p.w && hi < p.h;
    const int pix = inside ? ((ni * p.h + hi) * p.w + wi) : 0;
    const int g_off3 = pix * 3;

    float sr = 0.0f, sg = 0.0f, sb = 0.0f;
    float dr = 0.0f, dg = 0.0f, db = 0.0f;
    uint z0 = 0xffffffffu, z1 = 0xffffffffu;
    float fz = 0.0f;
    if (inside) {
        float3 srgb = rgb_load3(p.rgb, pix, uint(kRgbFmt));
        sr = srgb.x; sg = srgb.y; sb = srgb.z;
        dr = p.v_output[g_off3 + 0];
        dg = p.v_output[g_off3 + 1];
        db = p.v_output[g_off3 + 2];
        float vr = 0.0f, vg = 0.0f, vb = 0.0f;
        if (dr != 0.0f || dg != 0.0f || db != 0.0f) {
            float gz_raw = kC2G_r * sr + kC2G_g * sg + kC2G_b * sb;
            float gz = min(max(gz_raw, 0.0f), 1.0f);
            bool gz_in_range = (gz_raw >= 0.0f && gz_raw <= 1.0f);
            float z = gz * float(p.L - 1);
            int iz0 = int(floor(z));
            int iz1 = min(iz0 + 1, p.L - 1);
            fz = z - float(iz0);

            int lx0 = int(_bat_x0[tx]), lx1 = int(_bat_x1[tx]);
            int ly0 = int(_bat_y0[ty]), ly1 = int(_bat_y1[ty]);
            float fx = _bat_fx[tx], fy = _bat_fy[ty];
            int o00 = (ly0 * npx + lx0) * p.L;
            int o10 = (ly0 * npx + lx1) * p.L;
            int o01 = (ly1 * npx + lx0) * p.L;
            int o11 = (ly1 * npx + lx1) * p.L;

            float dcol[3] = {dr, dg, db};
            float coeff[4] = {sr, sg, sb, 1.0f};
            float v[3] = {0.0f, 0.0f, 0.0f};
            float gz_grad = 0.0f;
            [ForceUnroll]
            for (int ci = 0; ci < 12; ci++) {
                float c00 = _bat_pix[(o00 + iz0) * 12 + ci] * (1.0f - fx) +
                            _bat_pix[(o10 + iz0) * 12 + ci] * fx;
                float c01 = _bat_pix[(o01 + iz0) * 12 + ci] * (1.0f - fx) +
                            _bat_pix[(o11 + iz0) * 12 + ci] * fx;
                float c10 = _bat_pix[(o00 + iz1) * 12 + ci] * (1.0f - fx) +
                            _bat_pix[(o10 + iz1) * 12 + ci] * fx;
                float c11 = _bat_pix[(o01 + iz1) * 12 + ci] * (1.0f - fx) +
                            _bat_pix[(o11 + iz1) * 12 + ci] * fx;
                float c0 = c00 * (1.0f - fy) + c01 * fy;
                float c1 = c10 * (1.0f - fy) + c11 * fy;
                int si = ci % 4, di = ci / 4;
                if (si < 3) v[si] += (c0 * (1.0f - fz) + c1 * fz) * dcol[di];
                gz_grad += (c1 - c0) * coeff[si] * dcol[di];
            }
            gz_grad *= float(p.L - 1);
            if (!gz_in_range) gz_grad = 0.0f;
            vr = v[0] + kC2G_r * gz_grad;
            vg = v[1] + kC2G_g * gz_grad;
            vb = v[2] + kC2G_b * gz_grad;
            z0 = uint(iz0);
            z1 = uint(iz1);
            InterlockedAdd(_bat_z_cnt[z0], 1u);
            if (fz != 0.0f) InterlockedAdd(_bat_z_cnt[z1], 1u);
        }
        p.v_rgb[g_off3 + 0] = bg_finite(vr) ? vr : 0.0f;
        p.v_rgb[g_off3 + 1] = bg_finite(vg) ? vg : 0.0f;
        p.v_rgb[g_off3 + 2] = bg_finite(vb) ? vb : 0.0f;
    }
    GroupMemoryBarrierWithGroupSync();

    _bat_fz[tid] = fz;
    _bat_pix[0u * 256u + tid] = sr;
    _bat_pix[1u * 256u + tid] = sg;
    _bat_pix[2u * 256u + tid] = sb;
    _bat_pix[3u * 256u + tid] = dr;
    _bat_pix[4u * 256u + tid] = dg;
    _bat_pix[5u * 256u + tid] = db;
    if (tid == 0u) {
        uint sum = 0u;
        for (int l = 0; l < p.L; l++) {
            _bat_z_off[l] = sum;
            _bat_z_cur[l] = sum;
            sum += _bat_z_cnt[l];
        }
        _bat_z_off[p.L] = sum;
    }
    GroupMemoryBarrierWithGroupSync();

    if (_bat_z_off[p.L] == 0u) return;
    if (z0 != 0xffffffffu) {
        uint pos0;
        InterlockedAdd(_bat_z_cur[z0], 1u, pos0);
        _bat_z_pix[pos0] = tid;
        if (fz != 0.0f) {
            uint pos1;
            InterlockedAdd(_bat_z_cur[z1], 1u, pos1);
            _bat_z_pix[pos1] = tid | 256u;
        }
    }
    GroupMemoryBarrierWithGroupSync();

    const uint wsize = WaveGetLaneCount();
    const uint nwaves = 256u / wsize;
    const uint wave = tid / wsize;
    const uint lane = tid % wsize;
    const int out_base = ni * p.L * p.H * p.W * 12;

    if (ex == bx && ey == by && npx == 2 && npy == 2) {
        const int jobs = p.L * 3;
        for (int j0 = 0; j0 < jobs; j0 += int(nwaves)) {
            const int job = j0 + int(wave);
            if (job >= jobs) continue;
            const int l = job % p.L;
            const uint beg = _bat_z_off[l], end = _bat_z_off[l + 1];
            if (beg == end) continue;
            const int di = job / p.L;
            const int c0 = di * 4;
            float a00_0 = 0.0f, a00_1 = 0.0f, a00_2 = 0.0f, a00_3 = 0.0f;
            float a10_0 = 0.0f, a10_1 = 0.0f, a10_2 = 0.0f, a10_3 = 0.0f;
            float a01_0 = 0.0f, a01_1 = 0.0f, a01_2 = 0.0f, a01_3 = 0.0f;
            float a11_0 = 0.0f, a11_1 = 0.0f, a11_2 = 0.0f, a11_3 = 0.0f;
            for (uint k = beg + lane; k < end; k += wsize) {
                const uint entry = _bat_z_pix[k];
                const uint q = entry & 255u;
                const float fzq = _bat_fz[q];
                const float wz = (entry >= 256u) ? fzq : (1.0f - fzq);
                const float fx = _bat_fx[q & 15u], fy = _bat_fy[q >> 4];
                const float d_val = _bat_pix[uint(3 + di) * 256u + q] * wz;
                const float dy0 = (1.0f - fy) * d_val, dy1 = fy * d_val;
                const float d00 = (1.0f - fx) * dy0, d10 = fx * dy0;
                const float d01 = (1.0f - fx) * dy1, d11 = fx * dy1;
                const float pr = _bat_pix[0u * 256u + q];
                const float pg = _bat_pix[1u * 256u + q];
                const float pb = _bat_pix[2u * 256u + q];
                a00_0 += pr * d00; a00_1 += pg * d00; a00_2 += pb * d00; a00_3 += d00;
                a10_0 += pr * d10; a10_1 += pg * d10; a10_2 += pb * d10; a10_3 += d10;
                a01_0 += pr * d01; a01_1 += pg * d01; a01_2 += pb * d01; a01_3 += d01;
                a11_0 += pr * d11; a11_1 += pg * d11; a11_2 += pb * d11; a11_3 += d11;
            }
            const int o00 = out_base + ((l * p.H + by) * p.W + bx) * 12 + c0;
            const int o10 = o00 + 12;
            const int o01 = o00 + p.W * 12;
            const int o11 = o01 + 12;
            float t;
            t = WaveActiveSum(a00_0); if (lane == 0u && t != 0.0f && bg_finite(t)) atomic_add_f32(&p.v_bilagrid[o00 + 0], t);
            t = WaveActiveSum(a00_1); if (lane == 0u && t != 0.0f && bg_finite(t)) atomic_add_f32(&p.v_bilagrid[o00 + 1], t);
            t = WaveActiveSum(a00_2); if (lane == 0u && t != 0.0f && bg_finite(t)) atomic_add_f32(&p.v_bilagrid[o00 + 2], t);
            t = WaveActiveSum(a00_3); if (lane == 0u && t != 0.0f && bg_finite(t)) atomic_add_f32(&p.v_bilagrid[o00 + 3], t);
            t = WaveActiveSum(a10_0); if (lane == 0u && t != 0.0f && bg_finite(t)) atomic_add_f32(&p.v_bilagrid[o10 + 0], t);
            t = WaveActiveSum(a10_1); if (lane == 0u && t != 0.0f && bg_finite(t)) atomic_add_f32(&p.v_bilagrid[o10 + 1], t);
            t = WaveActiveSum(a10_2); if (lane == 0u && t != 0.0f && bg_finite(t)) atomic_add_f32(&p.v_bilagrid[o10 + 2], t);
            t = WaveActiveSum(a10_3); if (lane == 0u && t != 0.0f && bg_finite(t)) atomic_add_f32(&p.v_bilagrid[o10 + 3], t);
            t = WaveActiveSum(a01_0); if (lane == 0u && t != 0.0f && bg_finite(t)) atomic_add_f32(&p.v_bilagrid[o01 + 0], t);
            t = WaveActiveSum(a01_1); if (lane == 0u && t != 0.0f && bg_finite(t)) atomic_add_f32(&p.v_bilagrid[o01 + 1], t);
            t = WaveActiveSum(a01_2); if (lane == 0u && t != 0.0f && bg_finite(t)) atomic_add_f32(&p.v_bilagrid[o01 + 2], t);
            t = WaveActiveSum(a01_3); if (lane == 0u && t != 0.0f && bg_finite(t)) atomic_add_f32(&p.v_bilagrid[o01 + 3], t);
            t = WaveActiveSum(a11_0); if (lane == 0u && t != 0.0f && bg_finite(t)) atomic_add_f32(&p.v_bilagrid[o11 + 0], t);
            t = WaveActiveSum(a11_1); if (lane == 0u && t != 0.0f && bg_finite(t)) atomic_add_f32(&p.v_bilagrid[o11 + 1], t);
            t = WaveActiveSum(a11_2); if (lane == 0u && t != 0.0f && bg_finite(t)) atomic_add_f32(&p.v_bilagrid[o11 + 2], t);
            t = WaveActiveSum(a11_3); if (lane == 0u && t != 0.0f && bg_finite(t)) atomic_add_f32(&p.v_bilagrid[o11 + 3], t);
        }
        return;
    }

    const int rows = npx * npy * p.L;
    for (int r0 = 0; r0 < rows; r0 += int(nwaves)) {
        const int row = r0 + int(wave);
        if (row >= rows) continue;
        const int l = row % p.L;
        const uint beg = _bat_z_off[l], end = _bat_z_off[l + 1];
        if (beg == end) continue;
        const int pos = row / p.L;
        const int kx = pos % npx, ky = pos / npx;
        const int xi = bx + kx, yi = by + ky;
        const int out_row = out_base + ((l * p.H + yi) * p.W + xi) * 12;
        for (int di = 0; di < 3; di++) {
            float s0 = 0.0f, s1 = 0.0f, s2 = 0.0f, s3 = 0.0f;
            for (uint k = beg + lane; k < end; k += wsize) {
                const uint entry = _bat_z_pix[k];
                const uint q = entry & 255u;
                const uint qx = q & 15u, qy = q >> 4;
                const float fzq = _bat_fz[q];
                const float wgt = _bat_axis_w(kx, _bat_x0[qx], _bat_x1[qx], _bat_fx[qx]) *
                                  _bat_axis_w(ky, _bat_y0[qy], _bat_y1[qy], _bat_fy[qy]) *
                                  ((entry >= 256u) ? fzq : (1.0f - fzq));
                if (wgt == 0.0f) continue;
                const float d = wgt * _bat_pix[uint(3 + di) * 256u + q];
                s0 += _bat_pix[0u * 256u + q] * d;
                s1 += _bat_pix[1u * 256u + q] * d;
                s2 += _bat_pix[2u * 256u + q] * d;
                s3 += d;
            }
            const int c0 = di * 4;
            float t;
            t = WaveActiveSum(s0); if (lane == 0u && t != 0.0f && bg_finite(t)) atomic_add_f32(&p.v_bilagrid[out_row + c0 + 0], t);
            t = WaveActiveSum(s1); if (lane == 0u && t != 0.0f && bg_finite(t)) atomic_add_f32(&p.v_bilagrid[out_row + c0 + 1], t);
            t = WaveActiveSum(s2); if (lane == 0u && t != 0.0f && bg_finite(t)) atomic_add_f32(&p.v_bilagrid[out_row + c0 + 2], t);
            t = WaveActiveSum(s3); if (lane == 0u && t != 0.0f && bg_finite(t)) atomic_add_f32(&p.v_bilagrid[out_row + c0 + 3], t);
        }
    }
}
