#pragma once

// Compile-time selection of the per-tier Slang exports.
//
// slangc cannot export a generic, so shaders/projection_utils.slang emits one
// entry per distortion tier (`_none` / `_opencv` / `_prism`) and these traits
// pick one from a `CameraDistortionType` template argument.
//
// INCLUDE ORDER: this header names SlangProjectionUtils::* but does not open
// that namespace, because generated/projection_utils.cuh is `#pragma once` and
// would land in whichever namespace included it first. Include it after the
// TU's own `namespace SlangProjectionUtils { ... }` block.

#include "core/Common.cuh"

#ifdef __CUDACC__

template<CameraDistortionType D>
struct SlangDistortion;

// Radial-only 1D Newton fast path when tangential and thin-prism terms are zero
// (e.g. OPENCV_FISHEYE). Exact match to the 2D Newton solver with far fewer ops.
static __device__ __noinline__ bool _generate_ray_prism_general(
    float2 uv, int camera_model, const FixedArray<float, 8>& c, float3* rd
) {
    return SlangProjectionUtils::generate_ray_prism(uv, camera_model, c, rd);
}

static __device__ __forceinline__ bool _generate_ray_prism_fast(
    float2 uv, int camera_model, const FixedArray<float, 8>& c, float3* rd
) {
    if (c[4] != 0.0f || c[5] != 0.0f || c[6] != 0.0f || c[7] != 0.0f ||
        camera_model == (int)CameraModelType::EQUIRECTANGULAR)
        return _generate_ray_prism_general(uv, camera_model, c, rd);
    if (camera_model == (int)CameraModelType::ORTHOGRAPHIC) {
        *rd = make_float3(0.0f, 0.0f, 1.0f);
        return true;
    }
    const float k1 = c[0], k2 = c[1], k3 = c[2], k4 = c[3];
    const float rd_len = hypotf(uv.x, uv.y);
    float r = rd_len;
    #pragma unroll
    for (int it = 0; it < 8; ++it) {
        const float r2 = r * r;
        const float rad = 1.0f + r2 * (k1 + r2 * (k2 + r2 * (k3 + r2 * k4)));
        const float drad = 1.0f + r2 * (3.0f * k1 + r2 * (5.0f * k2 + r2 * (7.0f * k3 + r2 * 9.0f * k4)));
        r -= (r * rad - rd_len) / drad;
    }
    const float r2 = r * r;
    const float rad = 1.0f + r2 * (k1 + r2 * (k2 + r2 * (k3 + r2 * k4)));
    const float drad = 1.0f + r2 * (3.0f * k1 + r2 * (5.0f * k2 + r2 * (7.0f * k3 + r2 * 9.0f * k4)));
    const float inv_rd = rd_len > 0.0f ? (1.0f / rd_len) : 0.0f;
    const float cx = uv.x * inv_rd, cy = uv.y * inv_rd;
    const float j00 = rad + (drad - rad) * cx * cx;
    const float j11 = rad + (drad - rad) * cy * cy;
    const float jdet = fminf(rad * drad, fminf(j00, j11));
    if (!(jdet > 0.25f && jdet < 4.0f && r2 * rad >= 0.0f && fabsf(r * rad - rd_len) < 0.01f)) {
        *rd = make_float3(0.0f, 0.0f, 0.0f);
        return false;
    }
    const float2 uv_u = rd_len > 0.0f ? make_float2(uv.x * (r * inv_rd), uv.y * (r * inv_rd))
                                      : make_float2(0.0f, 0.0f);
    const float rr = fabsf(r);
    float3 dir;
    if (camera_model == (int)CameraModelType::FISHEYE) {
        if (rr >= 3.14159265358979f) {
            *rd = make_float3(0.0f, 0.0f, 0.0f);
            return false;
        }
        const float s = rr < 1e-3f ? (1.0f - rr * rr / 6.0f) : (sinf(rr) / rr);
        dir = make_float3(uv_u.x * s, uv_u.y * s, cosf(rr));
    } else if (camera_model == (int)CameraModelType::EQUISOLID) {
        if (rr >= 2.0f) {
            *rd = make_float3(0.0f, 0.0f, 0.0f);
            return false;
        }
        const float s = sqrtf(fmaxf(0.0f, 1.0f - 0.25f * rr * rr));
        dir = make_float3(uv_u.x * s, uv_u.y * s, 1.0f - 0.5f * rr * rr);
    } else {
        dir = make_float3(uv_u.x, uv_u.y, 1.0f);
    }
    const float inv_n = rsqrtf(dir.x * dir.x + dir.y * dir.y + dir.z * dir.z);
    *rd = make_float3(dir.x * inv_n, dir.y * inv_n, dir.z * inv_n);
    return true;
}

template<CameraDistortionType D>
static __device__ __forceinline__ bool _generate_ray_tier(
    float2 uv, int camera_model, const CameraDistortionCoeffsT<D>& c, float3* rd
) {
    if constexpr (D == CameraDistortionType::None)
        return SlangProjectionUtils::generate_ray_none(uv, camera_model, c.v, rd);
    else if constexpr (D == CameraDistortionType::OpenCV)
        return SlangProjectionUtils::generate_ray_opencv(uv, camera_model, c.v, rd);
    else
        return _generate_ray_prism_fast(uv, camera_model, c.v, rd);
}

#define _SS_DEF_SLANG_DISTORTION(TIER, SUFFIX)                                    \
template<>                                                                        \
struct SlangDistortion<CameraDistortionType::TIER> {                               \
    using Coeffs = CameraDistortionCoeffsT<CameraDistortionType::TIER>;            \
                                                                                   \
    static __device__ __forceinline__                                              \
    bool is_valid_distortion(float2 uv, const Coeffs& c) {                          \
        return SlangProjectionUtils::is_valid_distortion##SUFFIX(uv, c.v);          \
    }                                                                              \
    static __device__ __forceinline__                                              \
    bool persp_proj_nav(float3 p_view, float4 intrins, const Coeffs& c, float2* uv) { \
        return SlangProjectionUtils::persp_proj_nav##SUFFIX(p_view, intrins, c.v, uv); \
    }                                                                              \
    static __device__ __forceinline__                                              \
    bool fisheye_proj_nav(float3 p_view, float4 intrins, const Coeffs& c, float2* uv) { \
        return SlangProjectionUtils::fisheye_proj_nav##SUFFIX(p_view, intrins, c.v, uv); \
    }                                                                              \
    static __device__ __forceinline__                                              \
    bool equisolid_proj_nav(float3 p_view, float4 intrins, const Coeffs& c, float2* uv) { \
        return SlangProjectionUtils::equisolid_proj_nav##SUFFIX(p_view, intrins, c.v, uv); \
    }                                                                              \
    static __device__ __forceinline__                                              \
    float2 distort_point(float2 uv, int camera_model, const Coeffs& c) {            \
        return SlangProjectionUtils::distort_point##SUFFIX(uv, camera_model, c.v);  \
    }                                                                              \
    static __device__ __forceinline__                                              \
    bool undistort_point(float2 uv, int camera_model, const Coeffs& c, float2* out) { \
        return SlangProjectionUtils::undistort_point##SUFFIX(uv, camera_model, c.v, out); \
    }                                                                              \
    static __device__ __forceinline__                                              \
    bool unproject_point(float2 uv, int camera_model, const Coeffs& c, float3* rd) { \
        return SlangProjectionUtils::unproject_point##SUFFIX(uv, camera_model, c.v, rd); \
    }                                                                              \
    static __device__ __forceinline__                                              \
    bool generate_ray(float2 uv, int camera_model, const Coeffs& c, float3* rd) {   \
        return _generate_ray_tier<CameraDistortionType::TIER>(uv, camera_model, c, rd); \
    }                                                                              \
    static __device__ __forceinline__                                              \
    bool pixel_rect_quad(int camera_model, float4 intrins, const Coeffs& c,         \
                         float2 lo, float2 hi, float3* q) {                         \
        return SlangProjectionUtils::pixel_rect_quad##SUFFIX(                       \
            camera_model, intrins, c.v, lo, hi, q, q + 1, q + 2, q + 3);            \
    }                                                                              \
};

_SS_DEF_SLANG_DISTORTION(None,      _none)
_SS_DEF_SLANG_DISTORTION(OpenCV,    _opencv)
_SS_DEF_SLANG_DISTORTION(ThinPrism, _prism)

#undef _SS_DEF_SLANG_DISTORTION


// Camera-model-aware `*_proj_nav`, for the kernels that take the model at run
// time (image warps, meshing raster). EQUIRECTANGULAR ignores the coefficients.
template<CameraDistortionType D>
__device__ __forceinline__ bool camera_proj_nav(
    CameraModelType model, float3 p_view, float4 intrins,
    const typename SlangDistortion<D>::Coeffs& c, float2* uv
) {
    switch (model) {
        case CameraModelType::FISHEYE:
            return SlangDistortion<D>::fisheye_proj_nav(p_view, intrins, c, uv);
        case CameraModelType::EQUISOLID:
            return SlangDistortion<D>::equisolid_proj_nav(p_view, intrins, c, uv);
        case CameraModelType::EQUIRECTANGULAR:
            return SlangProjectionUtils::equirect_proj_nav(p_view, intrins, uv);
        default:
            return SlangDistortion<D>::persp_proj_nav(p_view, intrins, c, uv);
    }
}

#endif  // __CUDACC__
