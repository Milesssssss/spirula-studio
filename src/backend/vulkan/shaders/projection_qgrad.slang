// Grad-quant projection backward (Vulkan backend), mirroring
// kernels/projection/ProjectionBwdQuantGrad_kernel.cuh: one thread per splat
// loops its cameras in registers, then folds the gradient onto the running
// QUANTIZED accumulator: decode -> add -> block-reduce bounds -> encode.
// kGqMask (1 means, 2 quats, 4 scales, 8 opac, 16 dc, 32 colour row) folds
// inactive attributes' loads away (llvmpipe speculated-load rule). Tail
// threads skip the camera loop -- BDA reads must stay in bounds, where CUDA
// reads pool slack -- but reach every block reduce.

#define CudaDeviceExport ForceInline
#include "aabb16.slang"
#include "int64_compat.slang"
#include "screen.slang"
#include "shaders/primitive_3dgs.slang"
#include "shaders/harmonics.slang"
#undef CudaDeviceExport
#include "sh_quant.slang"
#include "sh_vjp.slang"
#include "view_color.slang"
#include "atomic_float.slang"
#include "proj_bwd_common.slang"
#include "optim_quant.slang"

[SpecializationConstant]
const int kEval3d = 0;
[SpecializationConstant]
const int kGqMask = 0;
[SpecializationConstant]
const int kWorldGradAdd = 0;

struct ProjectionQgradParams {
    // splat world source values
    float* means;
    float* quats;
    float* scales;
    float* opacities;
    float* features_dc;
    float* features_sh;
    // cameras
    float* viewmats;
    float4* intrins;
    float* dist_coeffs;
    // packed intersection ranges (kPacked; fallback otherwise)
    int* camera_id_bounds;  // [N+1]
    int* camera_ids;        // [nnz] ORIGINAL order
    uint2* aabb;            // [C,N] or [nnz] packed (original order)
    // packed screen-space gradient rows (SCR2_* for 2D, SCRG_* for 3DGUT)
    float* vs_screen;
    // fp32 world grads (kWorldGradAdd: mean/quat/scale plain add)
    float* vw_means;
    float* vw_quats;
    float* vw_scales;
    // quantized grad accumulators (16-bit non-SH, 8-bit SH)
    uint* gq_means_packed;
    float2* gq_means_bounds;
    uint* gq_quats_packed;
    float2* gq_quats_bounds;
    uint* gq_scales_packed;
    float2* gq_scales_bounds;
    uint* gq_opac_packed;
    float2* gq_opac_bounds;
    uint* gq_dc_packed;
    float2* gq_dc_bounds;
    uint* gq_sh_packed;
    float2* gq_sh_bounds;
    // SH VALUE quant source (kShValueBits 8/16)
    uint* sh_value_packed;
    float2* sh_value_bounds;
    i64mem_t sh_value_bounds_stride;
    uint32_t sh_stride_src;
    uint32_t C;
    uint32_t N;  // num_splats (splat-parallel even when packed)
    uint32_t width;
    uint32_t height;
    uint32_t wgs_per_row;
    uint32_t num_sh_buffer;
    uint32_t sb_base;  // float3 coefficient of the first lobe in a row
};

// Non-SH quantized grad load + accumulate; caller batches all 5 block reduces.
[ForceInline]
void _qg_nonsh_load<let PRIMS : int>(bool active, bool hit, uint* packed,
                                     float2* bounds, uint block_id, uint gid,
                                     bool inside, bool blk_ok,
                                     inout float vals[PRIMS],
                                     out float old_scale, out float2 mm_t) {
    old_scale = 0.0f;
    mm_t = float2(1e30f, -1e30f);
    if (!active) return;
    float2 old = blk_ok ? bounds[block_id] : float2(0.0f);
    old_scale = gradq_amp(old) * (1.0f / 32767.0f);
    if (!inside) return;
    if (old_scale == 0.0f && !hit) {
        mm_t = float2(0.0f, 0.0f);
        return;
    }
    [ForceUnroll]
    for (int i = 0; i < PRIMS; i++) {
        float prev = 0.0f;
        if (old_scale > 0.0f) {
            uint cell = uint(PRIMS) * gid + uint(i);
            uint w = packed[cell >> 1];
            int s = (int((w >> (16u * (cell & 1u))) & 0xffffu) << 16) >> 16;
            prev = float(s) * old_scale;
        }
        vals[i] = prev + vals[i];
        mm_t.x = min(mm_t.x, vals[i]);
        mm_t.y = max(mm_t.y, vals[i]);
    }
}

[ForceInline]
void _qg_nonsh_encode<let PRIMS : int>(bool active, bool hit, uint* packed,
                                       float2* bounds, uint block_id, uint gid,
                                       uint tid, bool inside, bool blk_ok,
                                       float old_scale, float vals[PRIMS],
                                       float2 mm) {
    if (!active) return;
    if (tid == 0 && blk_ok) bounds[block_id] = mm;
    // Untouched splat on a freshly zeroed block is already all zero codes.
    if (!inside || (old_scale == 0.0f && !hit)) return;
    float new_amp = gradq_amp(mm);
    float new_inv = new_amp > 0.0f ? (32767.0f / new_amp) : 0.0f;
    uint c0 = uint(PRIMS) * gid;
    uint acc = 0u;
    [ForceUnroll]
    for (int i = 0; i < PRIMS; i++) {
        float qf = new_inv > 0.0f
                       ? clamp(_gq_rne(vals[i] * new_inv), -32767.0f, 32767.0f)
                       : 0.0f;
        vkq_run_put_u16(packed, c0, c0 + uint(i), uint(int(qf)) & 0xffffu, acc);
    }
    vkq_run_flush_u16(packed, c0 + uint(PRIMS), acc);
}

[ForceInline]
void _qg_color_word(uint* words, uint cell, uint first, uint last,
                     uint code, inout uint acc) {
    uint b = cell & 3u;
    acc |= code << (8u * b);
    if (b == 3u || cell + 1u == last) {
        uint w = cell >> 2;
        uint fb = (w == (first >> 2)) ? (first & 3u) : 0u;
        if (fb == 0u && b == 3u) {
            words[w] = acc;
        } else {
            uint mask = (0xffffffffu >> (8u * (3u - b))) &
                        (0xffffffffu << (8u * fb));
            InterlockedAnd(words[w], ~mask);
            InterlockedOr(words[w], acc & mask);
        }
        acc = 0u;
    }
}

[ForceInline]
void _qg_color_cell<let encode : bool>(
    uint* words, uint cell, uint first, uint last, float contrib,
    float old_scale, float new_inv, inout float2 mm, inout uint acc) {
    float nv = (old_scale > 0.0f ? float(s8_load(words, cell)) * old_scale : 0.0f) + contrib;
    if (encode) {
        float qf = new_inv > 0.0f ? clamp(_gq_rne(nv * new_inv), -127.0f, 127.0f) : 0.0f;
        _qg_color_word(words, cell, first, last, uint(int(qf)) & 0xffu, acc);
    } else {
        mm.x = min(mm.x, nv);
        mm.y = max(mm.y, nv);
    }
}

[ForceInline]
void _qg_color_pass<let encode : bool>(
    ProjectionQgradParams p, uint gid, PbGrads g, float old_scale,
    float new_inv, bool color_hit, inout float2 mm) {
    // Untouched splat on a freshly zeroed block is already all zero codes.
    if (old_scale == 0.0f && !color_hit) {
        if (!encode) {
            mm.x = min(mm.x, 0.0f);
            mm.y = max(mm.y, 0.0f);
        }
        return;
    }
    const int num_sh = kShDegree * (kShDegree + 2);
    const int sb_c0 = 3 * int(p.sb_base);
    const gindex_t base = (gindex_t)(3u * p.num_sh_buffer) * (gindex_t)gid;
    uint* words = elem_at(p.gq_sh_packed, base >> 2);
    uint first = uint(base) & 3u;
    uint last = first + 3u * p.num_sh_buffer;
    uint acc = 0u;

    [ForceUnroll]
    for (int j = 0; j < kVcMaxShCoeffs; ++j) {
        if (j >= num_sh) continue;
        [ForceUnroll]
        for (int ch = 0; ch < 3; ++ch)
            _qg_color_cell<encode>(words, first + uint(3 * j + ch),
                first, last, g.v_sh[j][ch], old_scale, new_inv, mm, acc);
    }
    for (int c = 3 * num_sh; c < sb_c0; ++c)
        _qg_color_cell<encode>(words, first + uint(c), first, last,
                               0.0f, old_scale, new_inv, mm, acc);
    [ForceUnroll]
    for (int j = 0; j < kVcMaxSbCoeffs; ++j) {
        if (j >= 2 * kSbLobes) continue;
        [ForceUnroll]
        for (int ch = 0; ch < 3; ++ch)
            _qg_color_cell<encode>(words, first + uint(sb_c0 + 3 * j + ch),
                first, last, g.v_sb[j][ch], old_scale, new_inv, mm, acc);
    }
}

// Two-pass per-splat camera loop (projection then colour, matching fpbo.slang)
// skips invisible splats, occluded zero-gradient rows, and v_sh register spills.
[ForceInline]
void _qg_camera_loop<let cam : CameraModelType, D : ICameraDistortion>(
    ProjectionQgradParams p, uint gid, bool inside, int cid_0, int cid_1,
    inout PbGrads g, out bool any_geom, out bool any_color) {
    any_geom = false;
    any_color = false;
    if (!inside || cid_0 >= cid_1)
        return;
    PbSplat s = pb_load_splat(p.means, p.quats, p.scales, p.opacities,
                              p.features_dc, gid);
    for (int cid_t = cid_0; cid_t < cid_1; ++cid_t) {
        int idx = (kPacked != 0) ? cid_t : cid_t * int(p.N) + int(gid);
        int cid = (kPacked != 0) ? p.camera_ids[idx] : cid_t;
        if (aabb16_is_empty(p.aabb[idx]))
            continue;
        if (kEval3d != 0) {
            float* v_row = scrg_row(p.vs_screen, idx);
            float3 v_ss = scrg_scale(v_row);
            float v_so = scrg_opac(v_row);
            if (v_ss.x == 0.0f && v_ss.y == 0.0f && v_ss.z == 0.0f && v_so == 0.0f)
                continue;
            PbCamera<D> c = pb_load_camera<D>(p.viewmats, p.intrins,
                                              p.dist_coeffs, uint(cid));
            pb_vjp_3dgut<cam, D>(s, c, p.width, p.height, v_ss, v_so, g);
            any_geom = true;
        } else {
            float* v_row = scr2_row(p.vs_screen, idx);
            float2 v_xy = scr2_xy(v_row);
            float v_depth = scr2_depth(v_row);
            float3 v_conic = scr2_conic(v_row);
            float v_opac = scr2_opac(v_row);
            if (v_xy.x == 0.0f && v_xy.y == 0.0f && v_depth == 0.0f &&
                v_conic.x == 0.0f && v_conic.y == 0.0f && v_conic.z == 0.0f &&
                v_opac == 0.0f)
                continue;
            PbCamera<D> c = pb_load_camera<D>(p.viewmats, p.intrins,
                                              p.dist_coeffs, uint(cid));
            pb_vjp_2d<cam, D>(s, c, p.width, p.height, v_xy, v_depth, v_conic,
                              v_opac, g);
            any_geom = true;
        }
    }
    ShAddrW sha = sh_quant_addr_w(p.num_sh_buffer,
                                 i64mem_get(p.sh_value_bounds_stride));
    ColorRow row;
    row.fp32 =
        elem_at(p.features_sh, (gindex_t)gid * (gindex_t)p.sh_stride_src);
    row.packed = p.sh_value_packed;
    row.bounds = p.sh_value_bounds;
    row.base = sh_addr_base(sha, gid);
    row.bounds_stride = sha.bounds_stride;
    row.pair_pitch = sha.pair_pitch;
    for (int cid_t = cid_0; cid_t < cid_1; ++cid_t) {
        int idx = (kPacked != 0) ? cid_t : cid_t * int(p.N) + int(gid);
        int cid = (kPacked != 0) ? p.camera_ids[idx] : cid_t;
        if (aabb16_is_empty(p.aabb[idx]))
            continue;
        float3 v_rgb = kEval3d != 0 ? scrg_rgb(scrg_row(p.vs_screen, idx))
                                    : scr2_rgb(scr2_row(p.vs_screen, idx));
        if (v_rgb.x == 0.0f && v_rgb.y == 0.0f && v_rgb.z == 0.0f)
            continue;
        PbCamera<D> c = pb_load_camera<D>(p.viewmats, p.intrins,
                                          p.dist_coeffs, uint(cid));
        pb_color_vjp<D>(s, c, row, int(p.sb_base), v_rgb, g);
        any_color = true;
        any_geom = true;
    }
}

groupshared uint _qg_blk_mask;

#define _qg_call(M, D) \
    _qg_camera_loop<M, D>(p, gid, inside, cid_0, cid_1, g, any_geom, any_color)

[shader("compute")]
[numthreads(256, 1, 1)]
void projection_qgrad(uint3 wg: SV_GroupID, uint tid: SV_GroupThreadID,
                      uniform ProjectionQgradParams* pp) {
    ProjectionQgradParams p = *pp;
    uint block_id = wg.y * p.wgs_per_row + wg.x;
    uint gid = block_id * 256 + tid;
    bool inside = gid < p.N;
    // Grid-fold tail: block_id can pad past the last quant block, so bounds
    // writes are blk_ok-gated (optimizer.slang convention).
    bool blk_ok = block_id < (p.N + 255u) / 256u;

    int cid_0 = 0, cid_1 = inside ? int(p.C) : 0;
    if (kPacked != 0) {
        cid_0 = inside ? p.camera_id_bounds[gid] : 0;
        cid_1 = inside ? p.camera_id_bounds[gid + 1] : 0;
    }

    PbGrads g = pb_grads_zero();
    bool any_geom = false, any_color = false;
    SS_DISPATCH_CAM_DIST(_qg_call)

    if (tid == 0u) _qg_blk_mask = 0u;
    GroupMemoryBarrierWithGroupSync();
    uint wmask = WaveActiveBitOr((any_geom ? 1u : 0u) | (any_color ? 2u : 0u));
    if (WaveIsFirstLane() && wmask != 0u) InterlockedOr(_qg_blk_mask, wmask);
    GroupMemoryBarrierWithGroupSync();
    uint bmask = _qg_blk_mask;
    if (bmask == 0u) return;

    // fp32 geometry writeback (3DGUT: add proj contribution onto the
    // raster-bwd world grads; one owner thread per gid -> race-free adds).
    if (kWorldGradAdd != 0 && inside && any_geom) {
        [ForceUnroll]
        for (int k = 0; k < 3; k++)
            p.vw_means[3 * gid + k] += g.v_mean[k];
        [ForceUnroll]
        for (int k = 0; k < 4; k++)
            p.vw_quats[4 * gid + k] += g.v_quat[k];
        [ForceUnroll]
        for (int k = 0; k < 3; k++)
            p.vw_scales[3 * gid + k] += g.v_scale[k];
    }

    // Quantized attribute writebacks: batch all five non-SH bounds behind one
    // barrier, and skip re-encoding untouched splats on freshly zeroed blocks.
    const bool blk_geom = (bmask & 1u) != 0u;
    const bool blk_color = (bmask & 2u) != 0u;
    const bool do_m = (kGqMask & 1) != 0 && blk_geom;
    const bool do_q = (kGqMask & 2) != 0 && blk_geom;
    const bool do_s = (kGqMask & 4) != 0 && blk_geom;
    const bool do_o = (kGqMask & 8) != 0 && blk_geom;
    const bool do_d = (kGqMask & 16) != 0 && blk_color;
    if (do_m || do_q || do_s || do_o || do_d) {
        float vm[3] = {g.v_mean.x, g.v_mean.y, g.v_mean.z};
        float vq[4] = {g.v_quat.x, g.v_quat.y, g.v_quat.z, g.v_quat.w};
        float vs[3] = {g.v_scale.x, g.v_scale.y, g.v_scale.z};
        float vo[1] = {g.v_opacity};
        float vd[3] = {g.v_dc.x, g.v_dc.y, g.v_dc.z};
        float os_m, os_q, os_s, os_o, os_d;
        float2 mm_m, mm_q, mm_s, mm_o, mm_d;
        _qg_nonsh_load<3>(do_m, any_geom, p.gq_means_packed, p.gq_means_bounds,
                          block_id, gid, inside, blk_ok, vm, os_m, mm_m);
        _qg_nonsh_load<4>(do_q, any_geom, p.gq_quats_packed, p.gq_quats_bounds,
                          block_id, gid, inside, blk_ok, vq, os_q, mm_q);
        _qg_nonsh_load<3>(do_s, any_geom, p.gq_scales_packed,
                          p.gq_scales_bounds, block_id, gid, inside, blk_ok,
                          vs, os_s, mm_s);
        _qg_nonsh_load<1>(do_o, any_geom, p.gq_opac_packed, p.gq_opac_bounds,
                          block_id, gid, inside, blk_ok, vo, os_o, mm_o);
        _qg_nonsh_load<3>(do_d, any_color, p.gq_dc_packed, p.gq_dc_bounds,
                          block_id, gid, inside, blk_ok, vd, os_d, mm_d);
        oq_block_reduce_5x_mm2(mm_m, mm_q, mm_s, mm_o, mm_d, tid);
        _qg_nonsh_encode<3>(do_m, any_geom, p.gq_means_packed,
                            p.gq_means_bounds, block_id, gid, tid, inside,
                            blk_ok, os_m, vm, mm_m);
        _qg_nonsh_encode<4>(do_q, any_geom, p.gq_quats_packed,
                            p.gq_quats_bounds, block_id, gid, tid, inside,
                            blk_ok, os_q, vq, mm_q);
        _qg_nonsh_encode<3>(do_s, any_geom, p.gq_scales_packed,
                            p.gq_scales_bounds, block_id, gid, tid, inside,
                            blk_ok, os_s, vs, mm_s);
        _qg_nonsh_encode<1>(do_o, any_geom, p.gq_opac_packed, p.gq_opac_bounds,
                            block_id, gid, tid, inside, blk_ok, os_o, vo, mm_o);
        _qg_nonsh_encode<3>(do_d, any_color, p.gq_dc_packed, p.gq_dc_bounds,
                            block_id, gid, tid, inside, blk_ok, os_d, vd, mm_d);
    }

    // Inactive warmup cells must be re-encoded against the fresh bound too.
    if ((kGqMask & 32) != 0 && blk_color) {
        float2 old_mm = blk_ok ? p.gq_sh_bounds[block_id] : float2(0.0f);
        float old_scale = gradq_amp(old_mm) * (1.0f / 127.0f);
        float2 mm = float2(1e30f, -1e30f);
        if (inside)
            _qg_color_pass<false>(p, gid, g, old_scale, 0.0f, any_color, mm);
        mm = oq_block_reduce_mm2(mm, tid);
        if (tid == 0 && blk_ok)
            p.gq_sh_bounds[block_id] = mm;
        if (inside) {
            float new_amp = gradq_amp(mm);
            float new_inv = new_amp > 0.0f ? (127.0f / new_amp) : 0.0f;
            float2 unused = float2(0.0f);
            _qg_color_pass<true>(p, gid, g, old_scale, new_inv, any_color, unused);
        }
    }
}

#undef _qg_call

// ---------------------------------------------------------------------------
// Packed-mode preprocessing helpers (mirror the FPBO/qgrad iota +
// camera_id_bounds kernels; the sort itself runs via backend::sort_pairs).
// ---------------------------------------------------------------------------

struct QgIotaParams {  // 16 bytes: pushed directly
    int* buf;
    uint32_t n;
    uint32_t wgs_per_row;
};

[shader("compute")]
[numthreads(256, 1, 1)]
void qgrad_iota(uint3 wg: SV_GroupID, uint tid: SV_GroupThreadID,
                uniform QgIotaParams p) {
    uint i = (wg.y * p.wgs_per_row + wg.x) * 256 + tid;
    if (i < p.n)
        p.buf[i] = int(i);
}

struct QgCamBoundsParams {  // 24 bytes: pushed directly
    int* gaussian_ids_sorted;  // [nnz], sorted by gid
    int* camera_id_bounds;     // [N+1]
    uint32_t nnz;
    uint32_t N;
    uint32_t wgs_per_row;
    uint32_t _pad0;
};

// lower_bound over the sorted list, one thread per OUTPUT slot. Filling the
// gaps from the input side makes one thread walk every id a sub-batch never
// saw: 478 ms/call at N=20M, nnz=0.8M against ~2 ms here.
[shader("compute")]
[numthreads(256, 1, 1)]
void qgrad_camera_id_bounds(uint3 wg: SV_GroupID, uint tid: SV_GroupThreadID,
                            uniform QgCamBoundsParams p) {
    uint k = (wg.y * p.wgs_per_row + wg.x) * 256 + tid;
    if (k > p.N)
        return;
    int lo = 0, hi = int(p.nnz);
    while (lo < hi) {
        int mid = lo + ((hi - lo) >> 1);
        if (p.gaussian_ids_sorted[mid] < int(k)) lo = mid + 1;
        else hi = mid;
    }
    p.camera_id_bounds[k] = lo;
}

// Declared last: spec IDs follow declaration order (see dist_spec.slang).
[SpecializationConstant]
const int kDistortion = 0;
