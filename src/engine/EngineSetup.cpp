// Engine setup entrypoints: copy splat/camera/GT inputs to device-resident pool.

#include "engine/Engine.h"
#include "engine/EngineCommon.h"
#include "engine/EngineInternal.h"
#include "engine/EngineState.h"
#include "core/HostMemory.h"

#include <algorithm>
#include <cstring>
#include <stdexcept>


void set_data_3dgs(
    int64_t num_splats,
    TorchTensorView means,
    TorchTensorView quats,
    TorchTensorView scales,
    TorchTensorView opacities,
    TorchTensorView features_dc,
    TorchTensorView features_sh,
    int sb_lobes
) {
    ++engine().stochastic.revision;
    int64_t max_num_splats = std::get<2>(means)[0];
    if (std::get<2>(quats)[0] != max_num_splats ||
        std::get<2>(scales)[0] != max_num_splats ||
        std::get<2>(opacities)[0] != max_num_splats ||
        std::get<2>(features_dc)[0] != max_num_splats ||
        std::get<2>(features_sh)[0] != max_num_splats)
        throw std::runtime_error("setData3DGS: max_num_splats mismatch across splat tensors");
    if (max_num_splats < num_splats)
        throw std::runtime_error("setData3DGS: tensor size smaller than num_splats");

    engine().cur_num_splats = num_splats;
    engine().max_num_splats = max_num_splats;
    DevicePool::global().set_splat_counts(engine().cur_num_splats, engine().max_num_splats);

    auto sh_shape = std::get<2>(features_sh);
    engine().num_sh = (sh_shape.size() >= 2) ? (int)sh_shape[1] : 0;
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
    if (const float* h = (const float*)std::get<0>(features_sh);
        h && !backend::is_device_pointer(h)) {
        const int64_t n = max_num_splats * 3 * (int64_t)engine().num_sh;
        for (int64_t i = 0; i < n && !engine().world.features_sh_seeded; i++)
            engine().world.features_sh_seeded = h[i] != 0.0f;
    }

    engine().world.initialized = true;
}


void engine_set_region(TorchTensorView program, TorchTensorView field_bvh,
                       TorchTensorView field_seeds, TorchTensorView camera_bvh,
                       TorchTensorView camera_seeds, TorchTensorView pattern,
                       float outside_weight, float outside_opacity_decay) {
    auto& r = engine().region;
    r = EngineState::Region{};
    if (std::get<0>(program) == 0) return;
    // [n, 6, 4] floats arrive as float4 rows.
    auto as_float4 = [](TorchTensorView tv) {
        if (std::get<0>(tv) == 0) return tv;
        int64_t n = 1;
        for (int64_t d : std::get<2>(tv)) n *= d;
        return TorchTensorView(std::get<0>(tv), 4, {n / 4, 4});
    };
    r.program = _hv_to_dv<float4>(PoolSlot::EngRegionProgram, as_float4(program));
    r.field_bvh = _hv_to_dv<float4>(PoolSlot::EngRegionFieldBvh, as_float4(field_bvh));
    r.field_seeds = _hv_to_dv<float4>(PoolSlot::EngRegionFieldSeeds, as_float4(field_seeds));
    r.camera_bvh = _hv_to_dv<float4>(PoolSlot::EngRegionCameraBvh, as_float4(camera_bvh));
    r.camera_seeds = _hv_to_dv<float4>(PoolSlot::EngRegionCameraSeeds, as_float4(camera_seeds));
    r.pattern = _hv_to_dv<float4>(PoolSlot::EngRegionPattern, as_float4(pattern));
    r.outside = outside_weight;
    r.opacity_decay = outside_opacity_decay;
}

void set_camera_params(
    int width,
    int height,
    std::string camera_model,
    std::string distortion,
    TorchTensorView viewmats,
    TorchTensorView intrins,
    TorchTensorView dist_coeffs
) {
    engine().camera.width = width;
    engine().camera.height = height;
    engine().camera.model = cmt(camera_model);
    engine().camera.model_str = camera_model;
    engine().camera.distortion = cdt(distortion);
    engine().camera.distortion_str = distortion;
    engine().camera.num = std::get<2>(viewmats)[0];

    if (std::get<2>(intrins)[0] != engine().camera.num ||
        std::get<2>(dist_coeffs)[0] != engine().camera.num)
        throw std::runtime_error("setCameraParams: num_cameras mismatch");

    // viewmats: PyTorch shape [C, 4, 4] -> treat as DeviceTensor2D<float4> [C, 4]
    int64_t C = std::get<2>(viewmats)[0];
    {
        uint64_t src_ptr = std::get<0>(viewmats);
        float4* ptr;
        if (_is_device_ptr((void*)src_ptr)) {
            ptr = (float4*)src_ptr;
        } else {
            ptr = DevicePool::global().acquire<float4>(PoolSlot::CamViewmats, (size_t)(C * 4));
            backend::memcpy_sync(ptr, (void*)src_ptr, C * 4 * sizeof(float4), backend::MemcpyKind::HostToDevice);
        }
        TorchTensorView dv_tv((uint64_t)ptr, 4, {C, 4LL, 4LL});
        engine().camera.viewmats = DeviceTensor2D<float4>(dv_tv);
    }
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
static size_t _tv_numel(const TorchTensorView& tv) {
    if (std::get<0>(tv) == 0) return 0;
    size_t n = 1;
    for (int64_t d : std::get<2>(tv)) n *= (size_t)d;
    return n;
}

static void _parallel_memcpy(void* dst, const void* src, size_t n) {
    if (n == 0) return;
    constexpr size_t kChunk = size_t(1) << 20;
    if (n < 2 * kChunk) {
        std::memcpy(dst, src, n);
        return;
    }
    const int64_t chunks = (int64_t)((n + kChunk - 1) / kChunk);
#pragma omp parallel for schedule(static) num_threads(8)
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
    const TorchTensorView& gt_rgb,
    const TorchTensorView& gt_alpha,
    bool rgb_u8_host,
    bool alpha_u8_host
) {
#ifdef SS_BACKEND_VULKAN
    (void)gt_rgb; (void)gt_alpha; (void)rgb_u8_host; (void)alpha_u8_host;
    return false;
#else
    if (!rgb_u8_host && !alpha_u8_host) return false;
    const size_t alpha_n = alpha_u8_host ? _tv_numel(gt_alpha) : 0;
    const size_t rgb_n = rgb_u8_host ? _tv_numel(gt_rgb) : 0;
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

    if (alpha_n > 0) _parallel_memcpy(u.pinned, (const void*)std::get<0>(gt_alpha), alpha_n);
    if (rgb_n > 0) _parallel_memcpy(u.pinned + alpha_aligned, (const void*)std::get<0>(gt_rgb), rgb_n);

    if (u.has_consumed) backend::stream_wait_event(u.h2d_stream, u.gt_consumed);
    if (alpha_n > 0) {
        const auto& s = std::get<2>(gt_alpha);
        uint8_t* dst = DevicePool::global().acquire<uint8_t>(PoolSlot::GtAlpha, alpha_n);
        backend::memcpy_async(dst, u.pinned, alpha_n, backend::MemcpyKind::HostToDevice, u.h2d_stream);
        backend::event_record(u.alpha_ready, u.h2d_stream);
        u.alpha_pending = true;
        engine().gt.alpha = DeviceTensor3D<uint8_t>(TorchTensorView((uint64_t)dst, 1, {s[0], s[1], s[2], 1}));
    }
    if (rgb_n > 0) {
        uint8_t* dst = DevicePool::global().acquire<uint8_t>(PoolSlot::GtRgb, rgb_n);
        backend::memcpy_async(dst, u.pinned + alpha_aligned, rgb_n,
                              backend::MemcpyKind::HostToDevice, u.h2d_stream);
        backend::event_record(u.rgb_ready, u.h2d_stream);
        u.rgb_pending = true;
        engine().gt.rgb = TorchTensorView((uint64_t)dst, 1, std::get<2>(gt_rgb));
    }
    u.stage_busy = true;
    u.stage_has_rgb = (rgb_n > 0);
    return true;
#endif
}

// An 8-bit image the loss can read as it is stays 8-bit on the device, a
// quarter of the float copy. A device source is copied too: the data
// manager may reuse its buffer for the next batch while this one trains.
static TorchTensorView _upload_gt_rgb(const TorchTensorView& src) {
    const uint64_t ptr = std::get<0>(src);
    if (ptr == 0) return TorchTensorView();
    if (std::get<1>(src) != 1 || engine().color_space.image_enabled)
        return _dt3d_tv(_hv_to_dt3d_gt<float3>(src, PoolSlot::GtRgb, "rgb"));
    size_t n = 1;
    for (int64_t d : std::get<2>(src)) n *= (size_t)d;
    uint8_t* dst = DevicePool::global().acquire<uint8_t>(PoolSlot::GtRgb, n);
    backend::memcpy_sync(dst, (const void*)ptr, n, backend::MemcpyKind::Auto);
    return TorchTensorView((uint64_t)dst, 1, std::get<2>(src));
}

void set_training_data(
    TorchTensorView gt_rgb,
    TorchTensorView gt_depth,
    TorchTensorView gt_normal,
    TorchTensorView gt_alpha,
    bool input_depth_is_ray_depth
) {
    StepTimingScope timing(StepPart::Loading, StepScale::Pixels);
    const bool rgb_u8_host = std::get<0>(gt_rgb) != 0 && std::get<1>(gt_rgb) == 1 &&
                             !engine().color_space.image_enabled &&
                             !_is_device_ptr((const void*)std::get<0>(gt_rgb));
    const bool alpha_u8_host = std::get<0>(gt_alpha) != 0 && std::get<1>(gt_alpha) == 1 &&
                               !_is_device_ptr((const void*)std::get<0>(gt_alpha));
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
    engine().gt.has_gt    = (std::get<0>(gt_rgb) != 0);
    engine().gt.has_mask  = (std::get<0>(gt_alpha) != 0);

    // Linear (z) depth -> ray depth, in place on the GPU buffer, before the
    // depth bilateral grid / loss consume it. The rasterizer renders ray
    // depth, so linear supervision depth must be converted to match. Uses the
    // current camera intrinsics (set by set_camera_params just before this),
    // rescaled inside the kernel to the depth map resolution.
    if (!input_depth_is_ray_depth && engine().gt.depth.data_ptr() != nullptr) {
        linear_depth_to_ray_depth_inplace(
            engine().camera.model_str,
        engine().camera.distortion_str,
            _dv_tv(engine().camera.intrins),
            _dt2d_tv(engine().camera.dist_coeffs),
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
