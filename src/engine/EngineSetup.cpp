// Engine setup entrypoints: copy splat/camera/GT inputs to device-resident pool.

#include "engine/Engine.h"
#include "engine/EngineCommon.h"
#include "engine/EngineInternal.h"
#include "engine/EngineState.h"
#include "core/HardwareThreads.h"
#include "core/HostMemory.h"

#include <algorithm>
#include <cstring>
#include <stdexcept>


void set_data_3dgs(
    int64_t num_splats,
    BufferView<2> means,
    BufferView<2> quats,
    BufferView<2> scales,
    BufferView<2> opacities,
    BufferView<2> features_dc,
    BufferView<3> features_sh,
    int sb_lobes
) {
    ++engine().stochastic.revision;
    int64_t max_num_splats = means.shape[0];
    if (quats.shape[0] != max_num_splats ||
        scales.shape[0] != max_num_splats ||
        opacities.shape[0] != max_num_splats ||
        features_dc.shape[0] != max_num_splats ||
        features_sh.shape[0] != max_num_splats)
        throw std::runtime_error("setData3DGS: max_num_splats mismatch across splat tensors");
    if (max_num_splats < num_splats)
        throw std::runtime_error("setData3DGS: tensor size smaller than num_splats");

    engine().cur_num_splats = num_splats;
    engine().max_num_splats = max_num_splats;
    DevicePool::global().set_splat_counts(engine().cur_num_splats, engine().max_num_splats);

    engine().num_sh = (int)features_sh.shape[1];
    if (sb_lobes < 0 || 2 * sb_lobes > engine().num_sh)
        throw std::runtime_error("setData3DGS: a features_sh row of " +
                                 std::to_string(engine().num_sh) +
                                 " coefficients cannot hold " +
                                 std::to_string(sb_lobes) + " lobes");
    engine().sb_lobes = sb_lobes;

    // Splats are set once and persist on device; subsequent calls are no-ops.
    if (engine().world.initialized) return;

    engine().world.means       = _hv_to_dv<float3>(PoolSlot::WorldMeans, means);
    engine().world.quats       = _hv_to_dv<float4>(PoolSlot::WorldQuats, quats);
    engine().world.scales      = _hv_to_dv<float3>(PoolSlot::WorldScales, scales);
    engine().world.opacities   = _hv_to_dv<float>(PoolSlot::WorldOpacities, opacities);
    engine().world.features_dc = _hv_to_dv<float3>(PoolSlot::WorldFeaturesDc, features_dc);
    engine().world.features_sh = _hv_to_dt2d<float3>(PoolSlot::WorldFeaturesSh, features_sh);
    engine().world.features_sh_seeded = false;
    if (const float* h = (const float*)features_sh.data;
        h && !backend::is_device_pointer(h)) {
        const int64_t n = max_num_splats * 3 * (int64_t)engine().num_sh;
        for (int64_t i = 0; i < n && !engine().world.features_sh_seeded; i++)
            engine().world.features_sh_seeded = h[i] != 0.0f;
    }

    engine().world.initialized = true;
}


void engine_set_region(BufferView<2> program, BufferView<2> field_bvh,
                       BufferView<2> field_seeds, BufferView<2> camera_bvh,
                       BufferView<2> camera_seeds, BufferView<2> pattern,
                       float outside_weight, float outside_opacity_decay) {
    auto& r = engine().region;
    r = EngineState::Region{};
    if (program.data == nullptr) return;
    r.program = _hv_to_dv<float4>(PoolSlot::EngRegionProgram, program);
    r.field_bvh = _hv_to_dv<float4>(PoolSlot::EngRegionFieldBvh, field_bvh);
    r.field_seeds = _hv_to_dv<float4>(PoolSlot::EngRegionFieldSeeds, field_seeds);
    r.camera_bvh = _hv_to_dv<float4>(PoolSlot::EngRegionCameraBvh, camera_bvh);
    r.camera_seeds = _hv_to_dv<float4>(PoolSlot::EngRegionCameraSeeds, camera_seeds);
    r.pattern = _hv_to_dv<float4>(PoolSlot::EngRegionPattern, pattern);
    r.outside = outside_weight;
    r.opacity_decay = outside_opacity_decay;
}

void set_camera_params(
    int width,
    int height,
    std::string camera_model,
    std::string distortion,
    BufferView<3> viewmats,
    BufferView<2> intrins,
    BufferView<2> dist_coeffs
) {
    engine().camera.width = width;
    engine().camera.height = height;
    engine().camera.model = cmt(camera_model);
    engine().camera.model_str = camera_model;
    engine().camera.distortion = cdt(distortion);
    engine().camera.distortion_str = distortion;
    engine().camera.num = viewmats.shape[0];

    if (intrins.shape[0] != engine().camera.num ||
        dist_coeffs.shape[0] != engine().camera.num)
        throw std::runtime_error("setCameraParams: num_cameras mismatch");

    // [C, 4, 4] floats are [C, 4] float4 rows.
    engine().camera.viewmats = _hv_to_dt2d<float4>(PoolSlot::CamViewmats, viewmats);
    engine().camera.intrins     = _hv_to_dv<float4>(PoolSlot::CamIntrins, intrins);
    engine().camera.dist_coeffs = _hv_to_dt2d<float>(PoolSlot::CamDistCoeffs, dist_coeffs);
}


void _engine_gt_wait_alpha() {
    auto& u = engine().gt.async_upload;
    if (!u.alpha_pending) return;
    backend::stream_wait_event(backend::kDefaultStream, u.alpha_ready);
    u.alpha_pending = false;
}

void _engine_gt_wait_rgb() {
    auto& u = engine().gt.async_upload;
    if (!u.rgb_pending) return;
    backend::stream_wait_event(backend::kDefaultStream, u.rgb_ready);
    u.rgb_pending = false;
}

void _engine_gt_mark_consumed() {
    auto& u = engine().gt.async_upload;
    if (!u.h2d_stream || !u.gt_consumed) return;
    backend::event_record(u.gt_consumed, backend::kDefaultStream);
    u.has_consumed = true;
}

void _engine_gt_sync_all() {
    auto& u = engine().gt.async_upload;
    if (u.alpha_pending) _engine_gt_wait_alpha();
    if (u.rgb_pending) _engine_gt_wait_rgb();
    if (u.stage_busy) {
        backend::Event* e = u.stage_has_rgb ? u.rgb_ready : u.alpha_ready;
        if (e) backend::event_synchronize(e);
        u.stage_busy = u.stage_has_rgb = false;
    }
}

#ifndef SS_BACKEND_VULKAN
static void _parallel_memcpy(void* dst, const void* src, size_t n) {
    if (n == 0) return;
    constexpr size_t kChunk = size_t(1) << 20;
    if (n < 2 * kChunk) {
        std::memcpy(dst, src, n);
        return;
    }
    const int64_t chunks = (int64_t)((n + kChunk - 1) / kChunk);
    const int threads = std::min(8, spirula::omp_threads());
    (void)threads;
#pragma omp parallel for schedule(static) num_threads(threads)
    for (int64_t c = 0; c < chunks; ++c) {
        const size_t off = (size_t)c * kChunk;
        const size_t len = std::min(kChunk, n - off);
        std::memcpy((uint8_t*)dst + off, (const uint8_t*)src + off, len);
    }
}
#endif

// Stage host uint8 GT RGB and/or mask through a persistent pinned buffer on a
// non-blocking copy stream so DMA overlaps with prior backward and next forward.
static bool _try_upload_gt_async(
    const BufferView<4>& gt_rgb,
    const BufferView<4>& gt_alpha,
    bool rgb_u8_host,
    bool alpha_u8_host
) {
#ifdef SS_BACKEND_VULKAN
    (void)gt_rgb; (void)gt_alpha; (void)rgb_u8_host; (void)alpha_u8_host;
    return false;
#else
    if (!rgb_u8_host && !alpha_u8_host) return false;
    const size_t alpha_n = alpha_u8_host ? (size_t)gt_alpha.numel() : 0;
    const size_t rgb_n = rgb_u8_host ? (size_t)gt_rgb.numel() : 0;
    const size_t alpha_aligned = (alpha_n + 63) & ~size_t(63);
    const size_t need = alpha_aligned + rgb_n;
    if (need == 0 || need > (size_t(256) << 20)) return false;

    auto& u = engine().gt.async_upload;
    if (u.stage_busy) {
        backend::Event* e = u.stage_has_rgb ? u.rgb_ready : u.alpha_ready;
        if (e) backend::event_synchronize(e);
        u.stage_busy = u.stage_has_rgb = false;
    }
    if (u.pinned_cap < need) {
        const uint64_t avail = spirula::availableRamBytes();
        if (avail && avail < (uint64_t)need + (uint64_t(512) << 20)) return false;
        void* p = backend::host_malloc_pinned(need);
        if (!p) return false;
        if (u.pinned) backend::host_free_pinned(u.pinned);
        u.pinned = (uint8_t*)p;
        u.pinned_cap = need;
    }
    if (!u.h2d_stream) {
        u.h2d_stream = backend::stream_create();
        if (!u.h2d_stream) return false;
        u.alpha_ready = backend::event_create(false);
        u.rgb_ready = backend::event_create(false);
        u.gt_consumed = backend::event_create(false);
    }

    if (alpha_n > 0) _parallel_memcpy(u.pinned, gt_alpha.data, alpha_n);
    if (rgb_n > 0) _parallel_memcpy(u.pinned + alpha_aligned, gt_rgb.data, rgb_n);

    if (u.has_consumed) backend::stream_wait_event(u.h2d_stream, u.gt_consumed);
    if (alpha_n > 0) {
        const auto& s = gt_alpha.shape;
        uint8_t* dst = DevicePool::global().acquire<uint8_t>(PoolSlot::GtAlpha, alpha_n);
        backend::memcpy_async(dst, u.pinned, alpha_n, backend::MemcpyKind::HostToDevice, u.h2d_stream);
        backend::event_record(u.alpha_ready, u.h2d_stream);
        u.alpha_pending = true;
        engine().gt.alpha = DeviceTensor3D<uint8_t>(BufferView<4>(dst, 1, {s[0], s[1], s[2], 1}));
    }
    if (rgb_n > 0) {
        uint8_t* dst = DevicePool::global().acquire<uint8_t>(PoolSlot::GtRgb, rgb_n);
        backend::memcpy_async(dst, u.pinned + alpha_aligned, rgb_n,
                              backend::MemcpyKind::HostToDevice, u.h2d_stream);
        backend::event_record(u.rgb_ready, u.h2d_stream);
        u.rgb_pending = true;
        BufferView<4> dev_rgb = gt_rgb;
        dev_rgb.data = dst;
        engine().gt.rgb = dev_rgb;
    }
    u.stage_busy = true;
    u.stage_has_rgb = (rgb_n > 0);
    return true;
#endif
}

// An 8-bit image the loss can read as it is stays 8-bit on the device, a
// quarter of the float copy. A device source is copied too: the data
// manager may reuse its buffer for the next batch while this one trains.
static BufferView<4> _upload_gt_rgb(const BufferView<4>& src) {
    if (src.data == nullptr) return {};
    if (src.elem_size != 1 || engine().color_space.image_enabled)
        return as_view(_hv_to_dt3d_gt<float3>(src, PoolSlot::GtRgb, "rgb"));
    BufferView<4> dev = src;
    dev.data = DevicePool::global().acquire<uint8_t>(PoolSlot::GtRgb, dev.numel());
    backend::memcpy_sync(dev.data, src.data, dev.bytes(), backend::MemcpyKind::Auto);
    return dev;
}

void set_training_data(
    BufferView<4> gt_rgb,
    BufferView<4> gt_depth,
    BufferView<4> gt_normal,
    BufferView<4> gt_alpha,
    bool input_depth_is_ray_depth
) {
    StepTimingScope timing(StepPart::Loading, StepScale::Pixels);
    const bool rgb_u8_host = gt_rgb.data != nullptr && gt_rgb.elem_size == 1 &&
                             !engine().color_space.image_enabled &&
                             !_is_device_ptr(gt_rgb.data);
    const bool alpha_u8_host = gt_alpha.data != nullptr && gt_alpha.elem_size == 1 &&
                               !_is_device_ptr(gt_alpha.data);
    const bool async_ok = _try_upload_gt_async(gt_rgb, gt_alpha, rgb_u8_host, alpha_u8_host);
    if (!async_ok || !rgb_u8_host) {
        _engine_gt_wait_rgb();
        engine().gt.rgb = _upload_gt_rgb(gt_rgb);
    }
    engine().gt.depth  = _hv_to_dt3d_gt<float>(gt_depth,   PoolSlot::GtDepth,  "depth");
    engine().gt.normal = _hv_to_dt3d_gt<float3>(gt_normal, PoolSlot::GtNormal, "normal");
    // gt_alpha: uint8 mask (0=ignore, 1=keep, 2=segment). Drives has_mask.
    if (!async_ok || !alpha_u8_host) {
        _engine_gt_wait_alpha();
        engine().gt.alpha = _hv_to_dt3d<uint8_t>(PoolSlot::GtAlpha, gt_alpha);
    }
    engine().gt.has_gt    = (gt_rgb.data != nullptr);
    engine().gt.has_mask  = (gt_alpha.data != nullptr);

    // Linear (z) depth -> ray depth, in place on the GPU buffer, before the
    // depth bilateral grid / loss consume it. The rasterizer renders ray
    // depth, so linear supervision depth must be converted to match. Uses the
    // current camera intrinsics (set by set_camera_params just before this),
    // rescaled inside the kernel to the depth map resolution.
    if (!input_depth_is_ray_depth && engine().gt.depth.data_ptr() != nullptr) {
        linear_depth_to_ray_depth_inplace(
            engine().camera.model_str,
        engine().camera.distortion_str,
            engine().camera.intrins,
            engine().camera.dist_coeffs,
            engine().camera.width, engine().camera.height,
            engine().gt.depth
        );
    }

    // Apply image-side color space conversion (linear / wide-gamut -> sRGB)
    // in place on the freshly uploaded GT. No-op when no image color space
    // was configured.
    if (engine().color_space.image_enabled) _engine_gt_wait_rgb();
    _engine_color_space_apply_to_gt();
}
