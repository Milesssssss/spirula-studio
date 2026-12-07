#pragma once

#include "core/ProjectiveDepthState.h"
#include <core/Tensor.h>
#include "core/ColorBasis.h"
#include "core/ColorTrustState.h"
#include "core/NonShQuantState.h"
#include "core/SplatVisitState.h"
#include "kernels/projection/ProjectionBwdQuantGrad.cuh"   // GradQuantBuffers


/* == AUTO HEADER GENERATOR - DO NOT EDIT THIS LINE OR ANYTHING BELOW THIS LINE == */



void fused_optim_3dgs_geometry(
    int64_t num_splats,
    DeviceVector<float3> means, DeviceVector<float3> v_means, DeviceVector<float3> g1_means, DeviceVector<float3> g2_means,
    DeviceVector<float4> quats, DeviceVector<float4> v_quats, DeviceVector<float4> g1_quats, DeviceVector<float4> g2_quats,
    DeviceVector<float3> scales, DeviceVector<float3> v_scales, DeviceVector<float3> g1_scales, DeviceVector<float3> g2_scales,
    DeviceVector<float> opacities, DeviceVector<float> v_opacities, DeviceVector<float> g1_opacities, DeviceVector<float> g2_opacities,
    // The fp32 DC path uses the separate Adam launch.
    DeviceVector<float3> features_dc, DeviceVector<float3> v_features_dc,
    DeviceVector<float> radii,
    // optional [N] densification world-grad score output; empty disables.
    DeviceVector<float> densify_score,
    const float lr_means, const float lr_quats, const float lr_scales, const float lr_opacs,
    const float lr_features_dc,
    const float max_gauss_ratio, const float scale_regularization_weight,
    const float mcmc_opacity_reg_weight, const float mcmc_scale_reg_weight,
    const float erank_reg_weight, const float erank_reg_weight_s3, const float quat_norm_reg_weight,
    bool surfel,  // 2DGS: the scale regularizers see x and y only
    const float dc_reg_weight, const float sh_reg_weight,
    const float max_screen_size, const float max_screen_size_penalty,
    bool use_scale_agnostic_mean,
    ColorTrustState color_trust,
    NonShQuantState non_sh,
    SplatVisitState visit,
    GradQuantBuffers gq, ProjectiveDepthOptim depth,
    int32_t step, DeviceVector<int32_t> per_splat_steps,
    float grad_scale, bool zero_grad, DeviceVector<float> auxiliary_opacities
);


void fused_adam_step(
    int64_t num_splats,
    DeviceTensorFloatND param,
    DeviceTensorFloatND grad,
    DeviceTensorFloatND exp_avg,
    DeviceTensorFloatND exp_avg_sq,
    float lr,
    int32_t step, DeviceVector<int32_t> per_splat_steps,
    float l2_reg,
    float l2_reg_offset,
    SbOptimCells sb,
    float grad_scale, bool zero_grad
);


void fused_adagrad_step(
    DeviceTensorFloatND param,
    DeviceTensorFloatND grad,
    DeviceTensorFloatND accum,
    float lr
);


void fused_adam_step_quantized(
    int64_t num_splats,
    DeviceTensorFloatND param,
    DeviceTensorFloatND grad,
    uint8_t* packed,                    // AoS (u, sqrt_g2) packed
    float4* quant_bounds,
    float lr,
    int32_t step, DeviceVector<int32_t> per_splat_steps,
    float l2_reg,
    float l2_reg_offset,
    int bits,                           // 4 or 8 -- selects QuantizedAdamState<BITS, 256>
    ColorTrustState color_trust,
    SbOptimCells sb,
    float grad_scale, bool zero_grad
);


void fused_adam_step_quantized_value(
    int64_t num_splats,
    int64_t param_numel,                // = num_splats * stride (e.g. 3 * num_sh)
    DeviceTensorFloatND grad,           // fp32 dense [num_splats, stride]; null under grad-quant
    // Block-wise quantized SH grad (non-FPBO grad-quant path); null keeps the
    // fp32 `grad` read.
    const uint8_t* grad_q_packed,
    const float2*  grad_q_bounds,
    uint8_t* optim_packed,
    float4*  optim_bounds,
    uint8_t* value_packed,
    float2*  value_bounds,
    float lr,
    int32_t step, DeviceVector<int32_t> per_splat_steps,
    float l2_reg,
    float l2_reg_offset,
    int optim_bits,                     // 4 or 8
    int value_bits,                     // 8 or 16
    ColorTrustState color_trust,
    SbOptimCells sb,
    float grad_scale, bool zero_grad
);


void fused_adam_linear_rgb_optim(
    TorchTensorView param,
    TorchTensorView grad,
    TorchTensorView exp_avg,
    TorchTensorView exp_avg_sq,
    float lr,
    float beta1,
    float beta2,
    float eps,
    int step
);


void fused_adamtr_linear_rgb_optim(
    TorchTensorView param,
    TorchTensorView grad,
    TorchTensorView exp_avg,
    TorchTensorView exp_avg_sq,
    TorchTensorView opacities,
    float lr,
    float beta1,
    float beta2,
    float eps,
    float eps_tr,
    float dc_reg_weight,
    float sh_reg_weight,
    int step,
    float grad_scale, bool zero_grad
);


void fused_adamtr_rgb_optim(
    TorchTensorView param,
    TorchTensorView grad,
    TorchTensorView exp_avg,
    TorchTensorView exp_avg_sq,
    TorchTensorView opacities,
    float lr,
    float beta1,
    float beta2,
    float eps,
    float eps_tr,
    float dc_reg_weight,
    float sh_reg_weight,
    int step,
    float grad_scale, bool zero_grad
);


void fused_adamtr_linear_rgb_sh_optim(
    TorchTensorView param,
    TorchTensorView grad,
    TorchTensorView exp_avg,
    TorchTensorView exp_avg_sq,
    TorchTensorView colors,
    TorchTensorView opacities,
    float lr,
    float beta1,
    float beta2,
    float eps,
    float eps_tr,
    float sh_reg_weight,
    int step,
    SbOptimCells sb,
    float grad_scale, bool zero_grad
);


void fused_adamtr_rgb_sh_optim(
    TorchTensorView param,
    TorchTensorView grad,
    TorchTensorView exp_avg,
    TorchTensorView exp_avg_sq,
    TorchTensorView colors,
    TorchTensorView opacities,
    float lr,
    float beta1,
    float beta2,
    float eps,
    float eps_tr,
    float sh_reg_weight,
    int step,
    SbOptimCells sb,
    float grad_scale, bool zero_grad
);


void increment_int32_inplace(DeviceVector<int32_t> data, int64_t n);


void float_add_into(DeviceVector<float> dst, DeviceVector<float> src, int64_t n);


void float_max_into(DeviceVector<float> dst, DeviceVector<float> src, int64_t n);
