// Background blend, PPISP and the display encode as one kernel each way
// (Vulkan backend), mirroring kernels/pixelwise/AppearanceChain.cu. The
// backward recomputes the intermediates from the raw render.
//
// Spec constants (IDs by declaration order -- dispatches must pass ALL):
//   0 kBg: AppearanceBg      1 kPpisp: AppearancePpisp   2 kParamType
//   3 kClampOutput           4 kCsEnabled                5 kCsTransfer
//   6 kCsLinear              7 kBgTransfer               8 kBgLinear
//   9 kMatchLuma: the background's power table is bound
//  10 kBgDraw: the randomized draw   11 kBgMask: the draw skips segment pixels

#define CudaDeviceExport ForceInline
#include "int64_compat.slang"
#include "shaders/pixel_wise.slang"
#include "shaders/ppisp.slang"
#undef CudaDeviceExport
#include "atomic_float.slang"
#include "background_noise.slang"
#include "rgb_format.slang"
#include "skybox_grad.slang"

[SpecializationConstant] const int kBg = 0;
[SpecializationConstant] const int kPpisp = 0;
[SpecializationConstant] const int kParamType = 0;
[SpecializationConstant] const int kClampOutput = 0;
[SpecializationConstant] const int kCsEnabled = 0;
[SpecializationConstant] const int kCsTransfer = 0;
[SpecializationConstant] const int kCsLinear = 0;
[SpecializationConstant] const int kBgTransfer = 0;
[SpecializationConstant] const int kBgLinear = 0;
[SpecializationConstant] const int kMatchLuma = 0;
[SpecializationConstant] const int kBgDraw = 0;
[SpecializationConstant] const int kBgMask = 0;

#include "ppisp_apply.slang"

static const int kBgColor = 1;
static const int kBgImage = 2;
static const int kPpispBeforeEncode = 1;
static const int kPpispAfterEncode = 2;

struct AppParams {
    uint* rgb;               // [B,H,W,3] raw render, read as rgb_fmt
    float* transmittance;    // [B,H,W,1]
    float* out_rgb;          // bwd: v_rgb, in and out
    uint* fwd_out;           // fwd: the output, written as out_fmt
    uint* raw16;             // fwd: a float16 copy of the raw render, or unbound
    float* v_transmittance;  // bwd, added into
    float* bg_image;         // kBgImage: [B,H,W,3]
    float* exponent_by_cam;  // kMatchLuma
    int* cam_indices;        // [B] parameter slot per image
    float* cs_matrix;        // [3,3] row-major
    float* ppisp_params;     // [N_cam, P]
    float* v_ppisp_params;   // [N_cam, P], bwd adds
    float4* intrins;         // [B,4]
    uint* bg_mask;           // kBgMask: [B,mask_h,mask_w] u8 class flags
    float bg_r, bg_g, bg_b;  // kBgColor, working space
    float randomize_weight;
    uint seed, blocky, block_px;
    float oe_scale;          // bwd: 2 * weight / N
    int B, H, W;
    int has_cam_indices;     // else image b uses slot b
    uint wgs_per_row;        // bwd: pixel axis folds across (wg.x, wg.z), wg.y
                             // the batch; fwd: one flat axis over B*H*W
    uint rgb_fmt, out_fmt;   // core/PixelFormat.h
    uint raw16_on;
    int mask_h, mask_w;
    uint _pad0;
};

[ForceInline]
float3 _app_ld3(float* b, uint i) {
    return float3(b[3 * i], b[3 * i + 1], b[3 * i + 2]);
}

[ForceInline]
void _app_st3(float* b, uint i, float3 v) {
    b[3 * i] = v.x;
    b[3 * i + 1] = v.y;
    b[3 * i + 2] = v.z;
}

[ForceInline]
float3x3 _app_matrix(float* m) {
    float3x3 cm;
    [ForceUnroll]
    for (int r = 0; r < 3; r++)
        cm[r] = float3(m[3 * r], m[3 * r + 1], m[3 * r + 2]);
    return cm;
}

// The randomized draw or the base at this pixel.
[ForceInline]
float3 _app_background(AppParams p, uint bid, uint gid, uint pix) {
    bool drawn = kBgDraw != 0 &&
        !(kBgMask != 0 && bg_mask_keeps_base(p.bg_mask, p.mask_w, p.mask_h, bid,
                                             gid % uint(p.W), gid / uint(p.W),
                                             uint(p.W), uint(p.H)));
    if (drawn)
        return _bg_noise_color(p.blocky, p.block_px, p.seed, gid, bid, uint(p.W),
                               p.randomize_weight,
                               _bg_exponent(bid, uint(kMatchLuma), p.exponent_by_cam,
                                            p.cam_indices),
                               kBgTransfer, kBgLinear != 0);
    if (kBg == kBgColor) return float3(p.bg_r, p.bg_g, p.bg_b);
    if (kBg == kBgImage) return _app_ld3(p.bg_image, pix);
    return float3(0.0f);
}

[ForceInline]
bool _app_has_bg() { return kBg != 0 || kBgDraw != 0; }

[ForceInline]
float3 _app_encode_mat(float3x3 cs_mat, float3 c) {
    return working_to_display(c, cs_mat, kCsTransfer, kCsLinear != 0);
}

[ForceInline]
[Differentiable]
float _app_exp2_val(float e) { return exp2(e); }

[ForceInline]
[Differentiable]
float3 _app_color_precomp_h(float3 rgb_in, float3x3 H) {
    float intensity = rgb_in.x + rgb_in.y + rgb_in.z;
    float3 rgi_in = float3(rgb_in.x, rgb_in.y, intensity);
    float3 rgi_out = mul(H, rgi_in);
    float z = max(rgi_out.z, kColorNormMinZ * abs(intensity) + 1.0e-8f);
    float norm_factor = intensity / z;
    float out_r = rgi_out.x * norm_factor;
    float out_g = rgi_out.y * norm_factor;
    return float3(out_r, out_g, intensity - out_r - out_g);
}

[ForceInline]
[Differentiable]
float3 _app_precomp_ncnv(float3 rgb_in, float exp_gain, float3x3 H,
                         no_diff bool clamp_output) {
    // Explicit float3 splat: Slang 2026.12 folds scalar*vector derivative to 0.
    float3 rgb = _app_color_precomp_h(rgb_in * float3(exp_gain, exp_gain, exp_gain), H);
    if (clamp_output) rgb = clamp(rgb, 0.0f, 1.0f);
    return rgb;
}

[ForceInline]
void _app_precomp_ncnv_vjp(float3 rgb_in, float exp_gain, float3x3 H,
                           float3 v_out, out float3 v_rgb, out float v_exp,
                           out float3x3 v_H) {
    var dp_rgb = diffPair(rgb_in);
    var dp_exp = diffPair(exp_gain);
    var dp_H = diffPair(H);
    bwd_diff(_app_precomp_ncnv)(dp_rgb, dp_exp, dp_H, kClampOutput != 0, v_out);
    v_rgb = dp_rgb.d;
    v_exp = dp_exp.d;
    v_H = dp_H.d;
}

[ForceInline]
ColorPPISPParams _app_load_cp(float* pp, int base) {
    ColorPPISPParams cp;
    cp.b = float2(pp[base + 0], pp[base + 1]);
    cp.r = float2(pp[base + 2], pp[base + 3]);
    cp.g = float2(pp[base + 4], pp[base + 5]);
    cp.n = float2(pp[base + 6], pp[base + 7]);
    return cp;
}

// Per-WG PPISP cache + 1-barrier wave reduction scratch (~5.2 KB total).
groupshared float _app_pbuf_sh[kMaxParams];
groupshared float4 _app_intr_sh;
groupshared float _app_exp_sh;
groupshared float3 _app_h_sh[3];
groupshared float _app_red[32u * uint(kMaxParams)];

[ForceInline]
void _app_load_params(AppParams p, uint bid, out int slot,
                      out float pbuf[kMaxParams]) {
    slot = p.has_cam_indices != 0 ? p.cam_indices[bid] : int(bid);
    int np = _pp_num_params();
    for (int i = 0; i < kMaxParams; i++)
        pbuf[i] = i < np ? p.ppisp_params[slot * np + i] : 0.0f;
}

// Apply PPISP using WG-cached exposure gain, homography, and _app_pbuf_sh.
[ForceInline]
float3 _app_apply_sh(float3 c, float2 px, float2 center, float2 size,
                     float exp_gain, float3x3 H) {
    if (kParamType == 3)
        return _app_precomp_ncnv(c, exp_gain, H, kClampOutput != 0);
    VignettingChannelParams vig[3];
    [ForceUnroll]
    for (int i = 0; i < 3; i++) {
        int b = 1 + i * 5;
        vig[i].cx = _app_pbuf_sh[b + 0];
        vig[i].cy = _app_pbuf_sh[b + 1];
        vig[i].alpha0 = _app_pbuf_sh[b + 2];
        vig[i].alpha1 = _app_pbuf_sh[b + 3];
        vig[i].alpha2 = _app_pbuf_sh[b + 4];
    }
    float3 rgb = apply_vignetting(c * exp_gain, vig, px, center, size);
    rgb = _app_color_precomp_h(rgb, H);
    if (kParamType == 0) {
        CRFPPISPChannelParams crf[3];
        [ForceUnroll]
        for (int i = 0; i < 3; i++) {
            int b = 24 + i * 4;
            crf[i].toe = _app_pbuf_sh[b + 0];
            crf[i].shoulder = _app_pbuf_sh[b + 1];
            crf[i].gamma = _app_pbuf_sh[b + 2];
            crf[i].center = _app_pbuf_sh[b + 3];
        }
        return apply_crf_ppisp(rgb, crf);
    }
    if (kParamType == 1) {
        RQSCRFPPISPChannelParams crf[3];
        [ForceUnroll]
        for (int i = 0; i < 3; i++) {
            int b = 24 + i * 5;
            crf[i].g0 = _app_pbuf_sh[b + 0];
            crf[i].g1 = _app_pbuf_sh[b + 1];
            crf[i].x0 = _app_pbuf_sh[b + 2];
            crf[i].y0 = _app_pbuf_sh[b + 3];
            crf[i].gc = _app_pbuf_sh[b + 4];
        }
        return apply_rqs_crf_ppisp(rgb, crf);
    }
    if (kClampOutput != 0) rgb = clamp(rgb, 0.0f, 1.0f);
    return rgb;
}

[ForceInline]
float3 _app_forward_general(AppParams p, float3x3 cs_mat, float3 c, uint pix,
                            uint bid, uint gid) {
    if (_app_has_bg())
        c = blend_background(c, p.transmittance[pix], _app_background(p, bid, gid, pix));
    if (kPpisp != 0) {
        int slot;
        float pbuf[kMaxParams];
        _app_load_params(p, bid, slot, pbuf);
        float4 intr = p.intrins[bid];
        float2 px = float2(float(gid % uint(p.W)), float(gid / uint(p.W)));
        float2 center = float2(intr.z, intr.w);
        float2 size = float2(float(p.W), float(p.H));
        if (kPpisp == kPpispBeforeEncode)
            c = _pp_apply(c, px, center, size, pbuf);
        if (kCsEnabled != 0)
            c = _app_encode_mat(cs_mat, c);
        if (kPpisp == kPpispAfterEncode)
            c = _pp_apply(c, px, center, size, pbuf);
    } else if (kCsEnabled != 0) {
        c = _app_encode_mat(cs_mat, c);
    }
    return c;
}

[shader("compute")]
[numthreads(256, 1, 1)]
void appearance_fwd(uint3 wg: SV_GroupID, uint tid: SV_GroupThreadID,
                    uniform AppParams* pp) {
    AppParams p = *pp;
    // Flat, so a lane's pixel parity is its lane parity (rgb_store3's pairs).
    uint hw = uint(p.H * p.W);
    uint total = uint(p.B) * hw;
    uint pix0 = (wg.y * p.wgs_per_row + wg.x) * 256u;
    uint pix = pix0 + tid;
    bool active = pix < total;
    uint bid = active ? pix / hw : 0u;
    uint gid = active ? pix % hw : 0u;
    float3x3 cs_mat = kCsEnabled != 0 ? _app_matrix(p.cs_matrix) : float3x3(0.0f);

    bool uniform_bid = false;
    if (kPpisp != 0 && pix0 < total) {
        uint bid0 = pix0 / hw;
        uint bid1 = min(pix0 + 255u, total - 1u) / hw;
        uniform_bid = (bid0 == bid1);
        if (uniform_bid) {
            int np = _pp_num_params();
            int slot = p.has_cam_indices != 0 ? p.cam_indices[bid0] : int(bid0);
            int pbase = slot * np;
            if (kParamType != 3 && tid < uint(np))
                _app_pbuf_sh[tid] = p.ppisp_params[pbase + int(tid)];
            if (tid == 0u) {
                if (kParamType != 3) _app_intr_sh = p.intrins[bid0];
                _app_exp_sh = exp2(p.ppisp_params[pbase]);
                int coff = (kParamType == 3) ? 1 : 16;
                float3x3 H = compute_homography(_app_load_cp(p.ppisp_params, pbase + coff));
                _app_h_sh[0] = H[0];
                _app_h_sh[1] = H[1];
                _app_h_sh[2] = H[2];
            }
            GroupMemoryBarrierWithGroupSync();
        }
    }

    float3 raw = active ? rgb_load3(p.rgb, pix, p.rgb_fmt) : float3(0.0f);
    // From the copy on, the chain sees what its backward will replay from.
    if (p.raw16_on != 0) {
        raw = round_to_half3(raw);
        rgb_store3(p.raw16, pix, raw, kRgbF16, active);
    }

    float3 c = float3(0.0f);
    if (active) {
        if (kPpisp != 0 && uniform_bid) {
            c = raw;
            if (_app_has_bg())
                c = blend_background(c, p.transmittance[pix], _app_background(p, bid, gid, pix));
            float exp_gain = _app_exp_sh;
            float3x3 H = float3x3(_app_h_sh[0], _app_h_sh[1], _app_h_sh[2]);
            float2 px = float2(0.0f);
            float2 center = float2(0.0f);
            float2 size = float2(0.0f);
            if (kParamType != 3) {
                px = float2(float(gid % uint(p.W)), float(gid / uint(p.W)));
                center = float2(_app_intr_sh.z, _app_intr_sh.w);
                size = float2(float(p.W), float(p.H));
            }
            if (kPpisp == kPpispBeforeEncode)
                c = _app_apply_sh(c, px, center, size, exp_gain, H);
            if (kCsEnabled != 0)
                c = _app_encode_mat(cs_mat, c);
            if (kPpisp == kPpispAfterEncode)
                c = _app_apply_sh(c, px, center, size, exp_gain, H);
        } else {
            c = _app_forward_general(p, cs_mat, raw, pix, bid, gid);
        }
    }
    rgb_store3(p.fwd_out, pix, c, p.out_fmt, active);
}

[shader("compute")]
[numthreads(256, 1, 1)]
void appearance_bwd(uint3 wg: SV_GroupID, uint tid: SV_GroupThreadID,
                    uniform AppParams* pp) {
    AppParams p = *pp;
    uint bid = wg.y;
    if (bid >= uint(p.B)) return;
    uint hw = uint(p.H * p.W);
    float3x3 cs_mat = kCsEnabled != 0 ? _app_matrix(p.cs_matrix) : float3x3(0.0f);

    int slot = 0;
    int np = 0;
    int pbase = 0;
    if (kPpisp != 0) {
        slot = p.has_cam_indices != 0 ? p.cam_indices[bid] : int(bid);
        np = _pp_num_params();
        pbase = slot * np;
        if (tid < uint(np))
            _app_pbuf_sh[tid] = p.ppisp_params[pbase + int(tid)];
        if (tid == 0u) {
            if (kParamType != 3) _app_intr_sh = p.intrins[bid];
            if (kParamType == 3) {
                _app_exp_sh = exp2(p.ppisp_params[pbase]);
                float3x3 H = compute_homography(_app_load_cp(p.ppisp_params, pbase + 1));
                _app_h_sh[0] = H[0];
                _app_h_sh[1] = H[1];
                _app_h_sh[2] = H[2];
            }
        }
        GroupMemoryBarrierWithGroupSync();
    }

    // Fast path for default no_crf_no_vig: hoist H & exp2 out of the pixel loop.
    if (kPpisp != 0 && kParamType == 3) {
        float exp_gain = _app_exp_sh;
        float3x3 H = float3x3(_app_h_sh[0], _app_h_sh[1], _app_h_sh[2]);
        float v_exp_acc = 0.0f;
        float3x3 v_H_acc = float3x3(0.0f);

        for (uint gid = wg.x * 256u + tid; gid < hw; gid += p.wgs_per_row * 256u) {
            uint pix = bid * hw + gid;
            float3 v = _app_ld3(p.out_rgb, pix);
            if (all(v == float3(0.0f)) && p.oe_scale == 0.0f) continue;

            float3 raw = rgb_load3(p.rgb, pix, p.rgb_fmt);
            float T = _app_has_bg() ? p.transmittance[pix] : 0.0f;
            float3 bg = _app_has_bg() ? _app_background(p, bid, gid, pix) : float3(0.0f);
            float3 c_bg = _app_has_bg() ? blend_background(raw, T, bg) : raw;

            if (any(v != float3(0.0f))) {
                float3 c_pre = c_bg;
                if (kPpisp == kPpispBeforeEncode && kCsEnabled != 0)
                    c_pre = _app_precomp_ncnv(c_bg, exp_gain, H, kClampOutput != 0);
                if (kPpisp == kPpispAfterEncode) {
                    float3 c_enc = kCsEnabled != 0 ? _app_encode_mat(cs_mat, c_pre) : c_pre;
                    float3 vc;
                    float dv_e;
                    float3x3 dv_H;
                    _app_precomp_ncnv_vjp(c_enc, exp_gain, H, v, vc, dv_e, dv_H);
                    v = vc;
                    if (_pp_finite(dv_e)) v_exp_acc += dv_e;
                    [ForceUnroll]
                    for (int r = 0; r < 3; r++) {
                        if (_pp_finite(dv_H[r].x)) v_H_acc[r].x += dv_H[r].x;
                        if (_pp_finite(dv_H[r].y)) v_H_acc[r].y += dv_H[r].y;
                        if (_pp_finite(dv_H[r].z)) v_H_acc[r].z += dv_H[r].z;
                    }
                }
                if (kCsEnabled != 0)
                    v = working_to_display_bwd(c_pre, cs_mat, kCsTransfer,
                                               kCsLinear != 0, v);
                if (kPpisp == kPpispBeforeEncode) {
                    float3 vc;
                    float dv_e;
                    float3x3 dv_H;
                    _app_precomp_ncnv_vjp(c_bg, exp_gain, H, v, vc, dv_e, dv_H);
                    v = vc;
                    if (_pp_finite(dv_e)) v_exp_acc += dv_e;
                    [ForceUnroll]
                    for (int r = 0; r < 3; r++) {
                        if (_pp_finite(dv_H[r].x)) v_H_acc[r].x += dv_H[r].x;
                        if (_pp_finite(dv_H[r].y)) v_H_acc[r].y += dv_H[r].y;
                        if (_pp_finite(dv_H[r].z)) v_H_acc[r].z += dv_H[r].z;
                    }
                }
            }

            if (_app_has_bg()) {
                float3 v_raw, v_bg;
                float v_T;
                blend_background_bwd(raw, T, bg, v, p.oe_scale, v_raw, v_T, v_bg);
                v = v_raw;
                if (v_T != 0.0f)
                    p.v_transmittance[pix] = p.v_transmittance[pix] + v_T;
            } else if (p.oe_scale != 0.0f) {
                v += overexposure_grad(raw, p.oe_scale);
            }
            _app_st3(p.out_rgb, pix, v);
        }

        const uint wsize = WaveGetLaneCount();
        const uint nwaves = 256u / wsize;
        const uint wave = tid / wsize;
        float wv[10];
        wv[0] = WaveActiveSum(v_exp_acc);
        wv[1] = WaveActiveSum(v_H_acc[0].x);
        wv[2] = WaveActiveSum(v_H_acc[0].y);
        wv[3] = WaveActiveSum(v_H_acc[0].z);
        wv[4] = WaveActiveSum(v_H_acc[1].x);
        wv[5] = WaveActiveSum(v_H_acc[1].y);
        wv[6] = WaveActiveSum(v_H_acc[1].z);
        wv[7] = WaveActiveSum(v_H_acc[2].x);
        wv[8] = WaveActiveSum(v_H_acc[2].y);
        wv[9] = WaveActiveSum(v_H_acc[2].z);
        if (WaveIsFirstLane()) {
            [ForceUnroll]
            for (int k = 0; k < 10; k++)
                _app_red[wave * 10u + uint(k)] = wv[k];
        }
        GroupMemoryBarrierWithGroupSync();
        if (tid == 0u) {
            float tot[10];
            [ForceUnroll]
            for (int k = 0; k < 10; k++) tot[k] = 0.0f;
            for (uint w = 0u; w < nwaves; w++) {
                [ForceUnroll]
                for (int k = 0; k < 10; k++)
                    tot[k] += _app_red[w * 10u + uint(k)];
            }
            var dp_e = diffPair(_app_pbuf_sh[0]);
            bwd_diff(_app_exp2_val)(dp_e, tot[0]);
            if (_pp_finite(dp_e.d) && dp_e.d != 0.0f)
                atomic_add_f32(&p.v_ppisp_params[pbase + 0], dp_e.d);
            float3x3 sum_vH = float3x3(
                tot[1], tot[2], tot[3],
                tot[4], tot[5], tot[6],
                tot[7], tot[8], tot[9]);
            ColorPPISPParams cp;
            cp.b = float2(_app_pbuf_sh[1], _app_pbuf_sh[2]);
            cp.r = float2(_app_pbuf_sh[3], _app_pbuf_sh[4]);
            cp.g = float2(_app_pbuf_sh[5], _app_pbuf_sh[6]);
            cp.n = float2(_app_pbuf_sh[7], _app_pbuf_sh[8]);
            var dp_cp = diffPair(cp);
            bwd_diff(compute_homography)(dp_cp, sum_vH);
            float cg[8] = {
                dp_cp.d.b.x, dp_cp.d.b.y, dp_cp.d.r.x, dp_cp.d.r.y,
                dp_cp.d.g.x, dp_cp.d.g.y, dp_cp.d.n.x, dp_cp.d.n.y
            };
            [ForceUnroll]
            for (int i = 0; i < 8; i++) {
                if (_pp_finite(cg[i]) && cg[i] != 0.0f)
                    atomic_add_f32(&p.v_ppisp_params[pbase + 1 + i], cg[i]);
            }
        }
        return;
    }

    float pbuf[kMaxParams];
    float vbuf[kMaxParams];
    [ForceUnroll]
    for (int i = 0; i < kMaxParams; i++) {
        pbuf[i] = (kPpisp != 0 && i < np) ? _app_pbuf_sh[i] : 0.0f;
        vbuf[i] = 0.0f;
    }
    float4 intr = kPpisp != 0 ? _app_intr_sh : float4(0.0f);
    float2 center = float2(intr.z, intr.w);
    float2 size = float2(float(p.W), float(p.H));

    // wgs_per_row workgroups stride over the image so parameter grads hit DRAM once.
    for (uint gid = wg.x * 256u + tid; gid < hw; gid += p.wgs_per_row * 256u) {
        uint pix = bid * hw + gid;
        float3 v = _app_ld3(p.out_rgb, pix);
        if (all(v == float3(0.0f)) && p.oe_scale == 0.0f) continue;

        float3 raw = rgb_load3(p.rgb, pix, p.rgb_fmt);
        float T = _app_has_bg() ? p.transmittance[pix] : 0.0f;
        float3 bg = _app_has_bg() ? _app_background(p, bid, gid, pix) : float3(0.0f);
        float3 c_bg = _app_has_bg() ? blend_background(raw, T, bg) : raw;

        if (any(v != float3(0.0f))) {
            float2 px = kPpisp != 0
                            ? float2(float(gid % uint(p.W)), float(gid / uint(p.W)))
                            : float2(0.0f);
            float3 c_pre = c_bg;
            if (kPpisp == kPpispBeforeEncode && kCsEnabled != 0)
                c_pre = _pp_apply(c_bg, px, center, size, pbuf);
            if (kPpisp == kPpispAfterEncode) {
                float3 c_enc = kCsEnabled != 0 ? _app_encode_mat(cs_mat, c_pre) : c_pre;
                float3 vc;
                float vs[kMaxParams];
                _pp_apply_vjp(c_enc, px, center, size, pbuf, v, vc, vs);
                v = vc;
                [ForceUnroll]
                for (int i = 0; i < kMaxParams; i++)
                    vbuf[i] += _pp_finite(vs[i]) ? vs[i] : 0.0f;
            }
            if (kCsEnabled != 0)
                v = working_to_display_bwd(c_pre, cs_mat, kCsTransfer,
                                           kCsLinear != 0, v);
            if (kPpisp == kPpispBeforeEncode) {
                float3 vc;
                float vs[kMaxParams];
                _pp_apply_vjp(c_bg, px, center, size, pbuf, v, vc, vs);
                v = vc;
                [ForceUnroll]
                for (int i = 0; i < kMaxParams; i++)
                    vbuf[i] += _pp_finite(vs[i]) ? vs[i] : 0.0f;
            }
        }

        if (_app_has_bg()) {
            float3 v_raw, v_bg;
            float v_T;
            blend_background_bwd(raw, T, bg, v, p.oe_scale, v_raw, v_T, v_bg);
            v = v_raw;
            if (v_T != 0.0f)
                p.v_transmittance[pix] = p.v_transmittance[pix] + v_T;
        } else if (p.oe_scale != 0.0f) {
            v += overexposure_grad(raw, p.oe_scale);
        }
        _app_st3(p.out_rgb, pix, v);
    }

    if (kPpisp != 0) {
        const uint wsize = WaveGetLaneCount();
        const uint nwaves = 256u / wsize;
        const uint wave = tid / wsize;
        [ForceUnroll]
        for (int i = 0; i < kMaxParams; i++) {
            if (i >= np) continue;
            float g = _pp_finite(vbuf[i]) ? vbuf[i] : 0.0f;
            float ws = WaveActiveSum(g);
            if (WaveIsFirstLane())
                _app_red[wave * uint(kMaxParams) + uint(i)] = ws;
        }
        GroupMemoryBarrierWithGroupSync();
        if (tid < uint(np)) {
            float sum = 0.0f;
            for (uint w = 0u; w < nwaves; w++)
                sum += _app_red[w * uint(kMaxParams) + tid];
            if (sum != 0.0f && _pp_finite(sum))
                atomic_add_f32(&p.v_ppisp_params[pbase + int(tid)], sum);
        }
    }
}
