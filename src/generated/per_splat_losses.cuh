#pragma once

#include "generated/slang.cuh"

struct DiffPair_float_0
{
    float primal_0;
    float differential_0;
};

inline __device__ void _d_max_0(DiffPair_float_0 * dpx_0, DiffPair_float_0 * dpy_0, float dOut_0)
{
    DiffPair_float_0 _S1 = *dpx_0;
    float _S2;
    if(((*dpx_0).primal_0) > ((*dpy_0).primal_0))
    {
        _S2 = dOut_0;
    }
    else
    {
        if(((*dpx_0).primal_0) < ((*dpy_0).primal_0))
        {
            _S2 = 0.0f;
        }
        else
        {
            _S2 = 0.5f * dOut_0;
        }
    }
    dpx_0->primal_0 = _S1.primal_0;
    dpx_0->differential_0 = _S2;
    DiffPair_float_0 _S3 = *dpy_0;
    if(((*dpy_0).primal_0) > (_S1.primal_0))
    {
        _S2 = dOut_0;
    }
    else
    {
        if(((*dpy_0).primal_0) < ((*dpx_0).primal_0))
        {
            _S2 = 0.0f;
        }
        else
        {
            _S2 = 0.5f * dOut_0;
        }
    }
    dpy_0->primal_0 = _S3.primal_0;
    dpy_0->differential_0 = _S2;
    return;
}

struct DiffPair_vectorx3Cfloatx2C3x3E_0
{
    float3  primal_0;
    float3  differential_0;
};

inline __device__ void _d_max_vector_0(DiffPair_vectorx3Cfloatx2C3x3E_0 * dpx_1, DiffPair_vectorx3Cfloatx2C3x3E_0 * dpy_1, float3  dOut_1)
{
    DiffPair_float_0 left_dp_0;
    (&left_dp_0)->primal_0 = (*dpx_1).primal_0.x;
    (&left_dp_0)->differential_0 = 0.0f;
    DiffPair_float_0 right_dp_0;
    (&right_dp_0)->primal_0 = (*dpy_1).primal_0.x;
    (&right_dp_0)->differential_0 = 0.0f;
    _d_max_0(&left_dp_0, &right_dp_0, dOut_1.x);
    float3  left_d_result_0;
    *&((&left_d_result_0)->x) = left_dp_0.differential_0;
    float3  right_d_result_0;
    *&((&right_d_result_0)->x) = right_dp_0.differential_0;
    DiffPair_float_0 left_dp_1;
    (&left_dp_1)->primal_0 = (*dpx_1).primal_0.y;
    (&left_dp_1)->differential_0 = 0.0f;
    DiffPair_float_0 right_dp_1;
    (&right_dp_1)->primal_0 = (*dpy_1).primal_0.y;
    (&right_dp_1)->differential_0 = 0.0f;
    _d_max_0(&left_dp_1, &right_dp_1, dOut_1.y);
    *&((&left_d_result_0)->y) = left_dp_1.differential_0;
    *&((&right_d_result_0)->y) = right_dp_1.differential_0;
    DiffPair_float_0 left_dp_2;
    (&left_dp_2)->primal_0 = (*dpx_1).primal_0.z;
    (&left_dp_2)->differential_0 = 0.0f;
    DiffPair_float_0 right_dp_2;
    (&right_dp_2)->primal_0 = (*dpy_1).primal_0.z;
    (&right_dp_2)->differential_0 = 0.0f;
    _d_max_0(&left_dp_2, &right_dp_2, dOut_1.z);
    *&((&left_d_result_0)->z) = left_dp_2.differential_0;
    *&((&right_d_result_0)->z) = right_dp_2.differential_0;
    dpx_1->primal_0 = (*dpx_1).primal_0;
    dpx_1->differential_0 = left_d_result_0;
    dpy_1->primal_0 = (*dpy_1).primal_0;
    dpy_1->differential_0 = right_d_result_0;
    return;
}

struct DiffPair_vectorx3Cfloatx2C2x3E_0
{
    float2  primal_0;
    float2  differential_0;
};

inline __device__ void _d_max_vector_1(DiffPair_vectorx3Cfloatx2C2x3E_0 * dpx_2, DiffPair_vectorx3Cfloatx2C2x3E_0 * dpy_2, float2  dOut_2)
{
    DiffPair_float_0 left_dp_3;
    (&left_dp_3)->primal_0 = (*dpx_2).primal_0.x;
    (&left_dp_3)->differential_0 = 0.0f;
    DiffPair_float_0 right_dp_3;
    (&right_dp_3)->primal_0 = (*dpy_2).primal_0.x;
    (&right_dp_3)->differential_0 = 0.0f;
    _d_max_0(&left_dp_3, &right_dp_3, dOut_2.x);
    float2  left_d_result_1;
    *&((&left_d_result_1)->x) = left_dp_3.differential_0;
    float2  right_d_result_1;
    *&((&right_d_result_1)->x) = right_dp_3.differential_0;
    DiffPair_float_0 left_dp_4;
    (&left_dp_4)->primal_0 = (*dpx_2).primal_0.y;
    (&left_dp_4)->differential_0 = 0.0f;
    DiffPair_float_0 right_dp_4;
    (&right_dp_4)->primal_0 = (*dpy_2).primal_0.y;
    (&right_dp_4)->differential_0 = 0.0f;
    _d_max_0(&left_dp_4, &right_dp_4, dOut_2.y);
    *&((&left_d_result_1)->y) = left_dp_4.differential_0;
    *&((&right_d_result_1)->y) = right_dp_4.differential_0;
    dpx_2->primal_0 = (*dpx_2).primal_0;
    dpx_2->differential_0 = left_d_result_1;
    dpy_2->primal_0 = (*dpy_2).primal_0;
    dpy_2->differential_0 = right_d_result_1;
    return;
}

inline __device__ float3  max_0(float3  x_0, float3  y_0)
{
    float3  result_0;
    int i_0 = int(0);
    for(;;)
    {
        if(i_0 < int(3))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_0, i_0) = (F32_max((_slang_vector_get_element(x_0, i_0)), (_slang_vector_get_element(y_0, i_0))));
        i_0 = i_0 + int(1);
    }
    return result_0;
}

inline __device__ float2  max_1(float2  x_1, float2  y_1)
{
    float2  result_1;
    int i_1 = int(0);
    for(;;)
    {
        if(i_1 < int(2))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_1, i_1) = (F32_max((_slang_vector_get_element(x_1, i_1)), (_slang_vector_get_element(y_1, i_1))));
        i_1 = i_1 + int(1);
    }
    return result_1;
}

inline __device__ void _d_exp_0(DiffPair_float_0 * dpx_3, float dOut_3)
{
    float _S4 = (F32_exp(((*dpx_3).primal_0))) * dOut_3;
    dpx_3->primal_0 = (*dpx_3).primal_0;
    dpx_3->differential_0 = _S4;
    return;
}

struct DiffPair_vectorx3Cfloatx2C4x3E_0
{
    float4  primal_0;
    float4  differential_0;
};

inline __device__ void _d_dot_0(DiffPair_vectorx3Cfloatx2C4x3E_0 * dpx_4, DiffPair_vectorx3Cfloatx2C4x3E_0 * dpy_3, float dOut_4)
{
    float4  x_d_result_0;
    *&((&x_d_result_0)->x) = (*dpy_3).primal_0.x * dOut_4;
    float4  y_d_result_0;
    *&((&y_d_result_0)->x) = (*dpx_4).primal_0.x * dOut_4;
    *&((&x_d_result_0)->y) = (*dpy_3).primal_0.y * dOut_4;
    *&((&y_d_result_0)->y) = (*dpx_4).primal_0.y * dOut_4;
    *&((&x_d_result_0)->z) = (*dpy_3).primal_0.z * dOut_4;
    *&((&y_d_result_0)->z) = (*dpx_4).primal_0.z * dOut_4;
    *&((&x_d_result_0)->w) = (*dpy_3).primal_0.w * dOut_4;
    *&((&y_d_result_0)->w) = (*dpx_4).primal_0.w * dOut_4;
    dpx_4->primal_0 = (*dpx_4).primal_0;
    dpx_4->differential_0 = x_d_result_0;
    dpy_3->primal_0 = (*dpy_3).primal_0;
    dpy_3->differential_0 = y_d_result_0;
    return;
}

inline __device__ float dot_0(float4  x_2, float4  y_2)
{
    int i_2 = int(0);
    float result_2 = 0.0f;
    for(;;)
    {
        if(i_2 < int(4))
        {
        }
        else
        {
            break;
        }
        float result_3 = result_2 + _slang_vector_get_element(x_2, i_2) * _slang_vector_get_element(y_2, i_2);
        i_2 = i_2 + int(1);
        result_2 = result_3;
    }
    return result_2;
}

inline __device__ void _d_sqrt_0(DiffPair_float_0 * dpx_5, float dOut_5)
{
    float _S5 = 0.5f / (F32_sqrt(((F32_max((1.00000001168609742e-07f), ((*dpx_5).primal_0)))))) * dOut_5;
    dpx_5->primal_0 = (*dpx_5).primal_0;
    dpx_5->differential_0 = _S5;
    return;
}

inline __device__ void _d_log_0(DiffPair_float_0 * dpx_6, float dOut_6)
{
    float _S6 = 1.0f / (*dpx_6).primal_0 * dOut_6;
    dpx_6->primal_0 = (*dpx_6).primal_0;
    dpx_6->differential_0 = _S6;
    return;
}

inline __device__ void _d_min_0(DiffPair_float_0 * dpx_7, DiffPair_float_0 * dpy_4, float dOut_7)
{
    DiffPair_float_0 _S7 = *dpx_7;
    float _S8;
    if(((*dpx_7).primal_0) < ((*dpy_4).primal_0))
    {
        _S8 = dOut_7;
    }
    else
    {
        if(((*dpx_7).primal_0) > ((*dpy_4).primal_0))
        {
            _S8 = 0.0f;
        }
        else
        {
            _S8 = 0.5f * dOut_7;
        }
    }
    dpx_7->primal_0 = _S7.primal_0;
    dpx_7->differential_0 = _S8;
    DiffPair_float_0 _S9 = *dpy_4;
    if(((*dpy_4).primal_0) < (_S7.primal_0))
    {
        _S8 = dOut_7;
    }
    else
    {
        if(((*dpy_4).primal_0) > ((*dpx_7).primal_0))
        {
            _S8 = 0.0f;
        }
        else
        {
            _S8 = 0.5f * dOut_7;
        }
    }
    dpy_4->primal_0 = _S9.primal_0;
    dpy_4->differential_0 = _S8;
    return;
}

inline __device__ float3  exp_0(float3  x_3)
{
    float3  result_4;
    int i_3 = int(0);
    for(;;)
    {
        if(i_3 < int(3))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_4, i_3) = (F32_exp((_slang_vector_get_element(x_3, i_3))));
        i_3 = i_3 + int(1);
    }
    return result_4;
}

inline __device__ void _d_exp_vector_0(DiffPair_vectorx3Cfloatx2C3x3E_0 * dpx_8, float3  dOut_8)
{
    float3  _S10 = exp_0((*dpx_8).primal_0) * dOut_8;
    dpx_8->primal_0 = (*dpx_8).primal_0;
    dpx_8->differential_0 = _S10;
    return;
}

inline __device__ float2  exp_1(float2  x_4)
{
    float2  result_5;
    int i_4 = int(0);
    for(;;)
    {
        if(i_4 < int(2))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_5, i_4) = (F32_exp((_slang_vector_get_element(x_4, i_4))));
        i_4 = i_4 + int(1);
    }
    return result_5;
}

inline __device__ void _d_exp_vector_1(DiffPair_vectorx3Cfloatx2C2x3E_0 * dpx_9, float2  dOut_9)
{
    float2  _S11 = exp_1((*dpx_9).primal_0) * dOut_9;
    dpx_9->primal_0 = (*dpx_9).primal_0;
    dpx_9->differential_0 = _S11;
    return;
}

inline __device__ void per_splat_losses(float3  scales_0, float opacity_0, float4  quat_0, float mcmc_opacity_reg_weight_0, float mcmc_scale_reg_weight_0, float max_gauss_ratio_0, float scale_regularization_weight_0, float erank_reg_weight_0, float erank_reg_weight_s3_0, float quat_norm_reg_weight_0, bool surfel_0, FixedArray<float, 5>  * _S12)
{
    float3  _S13 = max_0(scales_0, make_float3 (-10000.0f));
    FixedArray<float, 5>  losses_0;
    float _S14 = (F32_max((opacity_0), (-80.0f)));
    losses_0[int(0)] = mcmc_opacity_reg_weight_0 * (F32_max((1.0f / (1.0f + (F32_exp((- _S14))))), (0.5f + 0.25f * _S14)));
    float quat_norm_0 = (F32_sqrt(((F32_max((dot_0(quat_0, quat_0)), (9.999999960041972e-13f))))));
    losses_0[int(4)] = quat_norm_reg_weight_0 * (quat_norm_0 - 1.0f - (F32_log((quat_norm_0))));
    if(!surfel_0)
    {
        float3  _S15 = max_0(_S13, make_float3 (-40.0f));
        losses_0[int(1)] = mcmc_scale_reg_weight_0 * 0.00999999977648258f * (_S15.x + _S15.y + _S15.z) / 3.0f;
        float _S16 = _S13.x;
        float _S17 = _S13.y;
        float _S18 = _S13.z;
        float _S19 = (F32_max(((F32_max((_S16), (_S17)))), (_S18)));
        losses_0[int(2)] = scale_regularization_weight_0 * ((F32_max(((F32_exp(((F32_min((_S19 - (F32_min(((F32_min((_S16), (_S17)))), (_S18)))), (80.0f))))))), (max_gauss_ratio_0))) - max_gauss_ratio_0);
        float3  _S20 = exp_0(make_float3 (2.0f) * (_S13 - make_float3 (_S19)));
        float x_5 = _S20.x;
        float y_3 = _S20.y;
        float z_0 = _S20.z;
        float s_0 = x_5 + y_3 + z_0;
        float s1_0 = (F32_max(((F32_max((x_5), (y_3)))), (z_0))) / s_0;
        float _S21 = (F32_max(((F32_min(((F32_min((x_5), (y_3)))), (z_0))) / s_0), (1.00000000317107685e-30f)));
        float _S22 = (F32_max((1.0f - s1_0 - _S21), (1.00000000317107685e-30f)));
        losses_0[int(3)] = erank_reg_weight_0 * (F32_max((- (F32_log(((F32_exp((- s1_0 * (F32_log((s1_0))) - _S22 * (F32_log((_S22))) - _S21 * (F32_log((_S21)))))) - 0.99998998641967773f)))), (0.0f))) + erank_reg_weight_s3_0 * _S21 * _S21;
    }
    else
    {
        float2  _S23 = float2 {_S13.x, _S13.y};
        float2  _S24 = max_1(_S23, make_float2 (-40.0f));
        losses_0[int(1)] = mcmc_scale_reg_weight_0 * 0.00999999977648258f * (_S24.x + _S24.y) / 2.0f;
        float _S25 = _S23.x;
        float _S26 = _S23.y;
        float _S27 = (F32_max((_S25), (_S26)));
        losses_0[int(2)] = scale_regularization_weight_0 * ((F32_max(((F32_exp(((F32_min((_S27 - (F32_min((_S25), (_S26)))), (80.0f))))))), (max_gauss_ratio_0))) - max_gauss_ratio_0);
        float2  _S28 = exp_1(make_float2 (2.0f) * (_S23 - make_float2 (_S27)));
        float x_6 = _S28.x;
        float y_4 = _S28.y;
        float s_1 = x_6 + y_4;
        float s1_1 = (F32_max((x_6), (y_4))) / s_1;
        float _S29 = (F32_max(((F32_min((x_6), (y_4))) / s_1), (1.00000000317107685e-30f)));
        losses_0[int(3)] = erank_reg_weight_0 * (F32_max((- (F32_log(((F32_exp((- s1_1 * (F32_log((s1_1))) - _S29 * (F32_log((_S29)))))) - 0.99998998641967773f)))), (0.0f)));
    }
    *_S12 = losses_0;
    return;
}

inline __device__ float3  s_primal_ctx_max_0(float3  _S30, float3  _S31)
{
    return max_0(_S30, _S31);
}

inline __device__ float s_primal_ctx_exp_0(float _S32)
{
    return (F32_exp((_S32)));
}

inline __device__ float s_primal_ctx_dot_0(float4  _S33, float4  _S34)
{
    return dot_0(_S33, _S34);
}

inline __device__ float s_primal_ctx_sqrt_0(float _S35)
{
    return (F32_sqrt((_S35)));
}

inline __device__ float3  s_primal_ctx_exp_1(float3  _S36)
{
    return exp_0(_S36);
}

inline __device__ float s_primal_ctx_log_0(float _S37)
{
    return (F32_log((_S37)));
}

inline __device__ float2  s_primal_ctx_exp_2(float2  _S38)
{
    return exp_1(_S38);
}

inline __device__ void s_bwd_prop_log_0(DiffPair_float_0 * _S39, float _S40)
{
    _d_log_0(_S39, _S40);
    return;
}

inline __device__ void s_bwd_prop_exp_0(DiffPair_float_0 * _S41, float _S42)
{
    _d_exp_0(_S41, _S42);
    return;
}

inline __device__ void s_bwd_prop_exp_1(DiffPair_vectorx3Cfloatx2C3x3E_0 * _S43, float3  _S44)
{
    _d_exp_vector_0(_S43, _S44);
    return;
}

inline __device__ void s_bwd_prop_max_0(DiffPair_vectorx3Cfloatx2C3x3E_0 * _S45, DiffPair_vectorx3Cfloatx2C3x3E_0 * _S46, float3  _S47)
{
    _d_max_vector_0(_S45, _S46, _S47);
    return;
}

inline __device__ void s_bwd_prop_exp_2(DiffPair_vectorx3Cfloatx2C2x3E_0 * _S48, float2  _S49)
{
    _d_exp_vector_1(_S48, _S49);
    return;
}

inline __device__ void s_bwd_prop_max_1(DiffPair_vectorx3Cfloatx2C2x3E_0 * _S50, DiffPair_vectorx3Cfloatx2C2x3E_0 * _S51, float2  _S52)
{
    _d_max_vector_1(_S50, _S51, _S52);
    return;
}

inline __device__ void s_bwd_prop_sqrt_0(DiffPair_float_0 * _S53, float _S54)
{
    _d_sqrt_0(_S53, _S54);
    return;
}

inline __device__ void s_bwd_prop_dot_0(DiffPair_vectorx3Cfloatx2C4x3E_0 * _S55, DiffPair_vectorx3Cfloatx2C4x3E_0 * _S56, float _S57)
{
    _d_dot_0(_S55, _S56, _S57);
    return;
}

inline __device__ void per_splat_losses_bwd(float3  scales_1, float opacity_1, float4  quat_1, FixedArray<float, 5>  v_loss_0, float3  * v_scales_0, float * v_opacity_0, float4  * v_quat_0, float mcmc_opacity_reg_weight_1, float mcmc_scale_reg_weight_1, float max_gauss_ratio_1, float scale_regularization_weight_1, float erank_reg_weight_1, float erank_reg_weight_s3_1, float quat_norm_reg_weight_1, bool surfel_1)
{
    float3  _S58 = make_float3 (0.0f);
    float2  _S59 = make_float2 (0.0f);
    float3  _S60 = make_float3 (-10000.0f);
    float3  _S61 = s_primal_ctx_max_0(scales_1, _S60);
    float _S62 = (F32_max((opacity_1), (-80.0f)));
    float _S63 = - _S62;
    float _S64 = 1.0f + s_primal_ctx_exp_0(_S63);
    float reg_0 = 1.0f / _S64;
    float _S65 = _S64 * _S64;
    float _S66 = 0.5f + 0.25f * _S62;
    float _S67 = s_primal_ctx_dot_0(quat_1, quat_1);
    float _S68 = (F32_max((_S67), (9.999999960041972e-13f)));
    float _S69 = s_primal_ctx_sqrt_0(_S68);
    bool _S70 = !surfel_1;
    float _S71;
    float _S72;
    float _S73;
    float _S74;
    float _S75;
    float _S76;
    float _S77;
    float _S78;
    float _S79;
    float _S80;
    float _S81;
    float _S82;
    float _S83;
    float _S84;
    float _S85;
    float _S86;
    float _S87;
    float _S88;
    float _S89;
    float _S90;
    float _S91;
    float _S92;
    float _S93;
    float _S94;
    float _S95;
    float _S96;
    float _S97;
    float _S98;
    float _S99;
    float _S100;
    float _S101;
    float _S102;
    float _S103;
    float _S104;
    float _S105;
    float _S106;
    float _S107;
    float _S108;
    float _S109;
    float _S110;
    float _S111;
    float _S112;
    float _S113;
    float _S114;
    float _S115;
    float _S116;
    float _S117;
    float _S118;
    float _S119;
    float _S120;
    float _S121;
    float _S122;
    float3  _S123;
    float3  _S124;
    float2  _S125;
    float2  _S126;
    float2  _S127;
    if(_S70)
    {
        float3  _S128 = make_float3 (-40.0f);
        float _S129 = mcmc_scale_reg_weight_1 * 0.00999999977648258f;
        float _S130 = _S61.x;
        float _S131 = _S61.y;
        float _S132 = (F32_max((_S130), (_S131)));
        float _S133 = _S61.z;
        float _S134 = (F32_max((_S132), (_S133)));
        float _S135 = (F32_min((_S130), (_S131)));
        float _S136 = _S134 - (F32_min((_S135), (_S133)));
        float _S137 = (F32_min((_S136), (80.0f)));
        float _S138 = s_primal_ctx_exp_0(_S137);
        float3  _S139 = make_float3 (2.0f) * (_S61 - make_float3 (_S134));
        float3  _S140 = s_primal_ctx_exp_1(_S139);
        float x_7 = _S140.x;
        float y_5 = _S140.y;
        float z_1 = _S140.z;
        float s_2 = x_7 + y_5 + z_1;
        float _S141 = (F32_max((x_7), (y_5)));
        float _S142 = (F32_max((_S141), (z_1)));
        float s1_2 = _S142 / s_2;
        float _S143 = s_2 * s_2;
        float _S144 = (F32_min((x_7), (y_5)));
        float _S145 = (F32_min((_S144), (z_1)));
        float _S146 = _S145 / s_2;
        float _S147 = (F32_max((_S146), (1.00000000317107685e-30f)));
        float _S148 = 1.0f - s1_2 - _S147;
        float _S149 = (F32_max((_S148), (1.00000000317107685e-30f)));
        float _S150 = - s1_2;
        float _S151 = s_primal_ctx_log_0(s1_2);
        float _S152 = s_primal_ctx_log_0(_S149);
        float _S153 = s_primal_ctx_log_0(_S147);
        float _S154 = _S150 * _S151 - _S149 * _S152 - _S147 * _S153;
        float _S155 = s_primal_ctx_exp_0(_S154) - 0.99998998641967773f;
        float _S156 = - s_primal_ctx_log_0(_S155);
        _S71 = erank_reg_weight_s3_1 * _S147;
        _S72 = _S147;
        _S73 = _S156;
        _S74 = _S155;
        _S75 = _S154;
        _S76 = _S153;
        _S77 = _S149;
        _S78 = _S152;
        _S79 = _S150;
        _S80 = _S151;
        _S81 = s1_2;
        _S82 = _S148;
        _S83 = _S146;
        _S84 = _S143;
        _S85 = _S145;
        _S86 = s_2;
        _S87 = _S144;
        _S88 = z_1;
        _S89 = x_7;
        _S90 = y_5;
        _S91 = _S142;
        _S92 = _S141;
        _S123 = _S139;
        _S93 = _S138;
        _S94 = _S137;
        _S95 = _S136;
        _S96 = _S135;
        _S97 = _S133;
        _S98 = _S130;
        _S99 = _S131;
        _S100 = _S132;
        _S101 = _S129;
        _S124 = _S128;
        _S102 = 0.0f;
        _S103 = 0.0f;
        _S104 = 0.0f;
        _S105 = 0.0f;
        _S106 = 0.0f;
        _S107 = 0.0f;
        _S108 = 0.0f;
        _S109 = 0.0f;
        _S110 = 0.0f;
        _S111 = 0.0f;
        _S112 = 0.0f;
        _S113 = 0.0f;
        _S114 = 0.0f;
        _S115 = 0.0f;
        _S116 = 0.0f;
        _S125 = _S59;
        _S117 = 0.0f;
        _S118 = 0.0f;
        _S119 = 0.0f;
        _S120 = 0.0f;
        _S121 = 0.0f;
        _S122 = 0.0f;
        _S126 = _S59;
        _S127 = _S59;
    }
    else
    {
        float2  _S157 = float2 {_S61.x, _S61.y};
        float2  _S158 = make_float2 (-40.0f);
        float _S159 = mcmc_scale_reg_weight_1 * 0.00999999977648258f;
        float _S160 = _S157.x;
        float _S161 = _S157.y;
        float _S162 = (F32_max((_S160), (_S161)));
        float _S163 = _S162 - (F32_min((_S160), (_S161)));
        float _S164 = (F32_min((_S163), (80.0f)));
        float _S165 = s_primal_ctx_exp_0(_S164);
        float2  _S166 = make_float2 (2.0f) * (_S157 - make_float2 (_S162));
        float2  _S167 = s_primal_ctx_exp_2(_S166);
        float x_8 = _S167.x;
        float y_6 = _S167.y;
        float s_3 = x_8 + y_6;
        float _S168 = (F32_max((x_8), (y_6)));
        float s1_3 = _S168 / s_3;
        float _S169 = s_3 * s_3;
        float _S170 = (F32_min((x_8), (y_6)));
        float _S171 = _S170 / s_3;
        float _S172 = (F32_max((_S171), (1.00000000317107685e-30f)));
        float _S173 = - s1_3;
        float _S174 = s_primal_ctx_log_0(s1_3);
        float _S175 = s_primal_ctx_log_0(_S172);
        float _S176 = _S173 * _S174 - _S172 * _S175;
        float _S177 = s_primal_ctx_exp_0(_S176) - 0.99998998641967773f;
        float _S178 = - s_primal_ctx_log_0(_S177);
        _S71 = 0.0f;
        _S72 = 0.0f;
        _S73 = 0.0f;
        _S74 = 0.0f;
        _S75 = 0.0f;
        _S76 = 0.0f;
        _S77 = 0.0f;
        _S78 = 0.0f;
        _S79 = 0.0f;
        _S80 = 0.0f;
        _S81 = 0.0f;
        _S82 = 0.0f;
        _S83 = 0.0f;
        _S84 = 0.0f;
        _S85 = 0.0f;
        _S86 = 0.0f;
        _S87 = 0.0f;
        _S88 = 0.0f;
        _S89 = 0.0f;
        _S90 = 0.0f;
        _S91 = 0.0f;
        _S92 = 0.0f;
        _S123 = _S58;
        _S93 = 0.0f;
        _S94 = 0.0f;
        _S95 = 0.0f;
        _S96 = 0.0f;
        _S97 = 0.0f;
        _S98 = 0.0f;
        _S99 = 0.0f;
        _S100 = 0.0f;
        _S101 = 0.0f;
        _S124 = _S58;
        _S102 = _S178;
        _S103 = _S177;
        _S104 = _S176;
        _S105 = _S172;
        _S106 = _S175;
        _S107 = _S173;
        _S108 = _S174;
        _S109 = s1_3;
        _S110 = _S171;
        _S111 = _S169;
        _S112 = _S170;
        _S113 = s_3;
        _S114 = x_8;
        _S115 = y_6;
        _S116 = _S168;
        _S125 = _S166;
        _S117 = _S165;
        _S118 = _S164;
        _S119 = _S163;
        _S120 = _S160;
        _S121 = _S161;
        _S122 = _S159;
        _S126 = _S157;
        _S127 = _S158;
    }
    if(_S70)
    {
        float _S179 = _S71 * v_loss_0[int(3)];
        float _S180 = erank_reg_weight_s3_1 * (_S72 * v_loss_0[int(3)]);
        float _S181 = erank_reg_weight_1 * v_loss_0[int(3)];
        DiffPair_float_0 _S182;
        (&_S182)->primal_0 = _S73;
        (&_S182)->differential_0 = 0.0f;
        DiffPair_float_0 _S183;
        (&_S183)->primal_0 = 0.0f;
        (&_S183)->differential_0 = 0.0f;
        _d_max_0(&_S182, &_S183, _S181);
        float _S184 = - _S182.differential_0;
        DiffPair_float_0 _S185;
        (&_S185)->primal_0 = _S74;
        (&_S185)->differential_0 = 0.0f;
        s_bwd_prop_log_0(&_S185, _S184);
        DiffPair_float_0 _S186;
        (&_S186)->primal_0 = _S75;
        (&_S186)->differential_0 = 0.0f;
        s_bwd_prop_exp_0(&_S186, _S185.differential_0);
        float _S187 = - _S186.differential_0;
        float _S188 = _S72 * _S187;
        float _S189 = _S76 * _S187;
        DiffPair_float_0 _S190;
        (&_S190)->primal_0 = _S72;
        (&_S190)->differential_0 = 0.0f;
        s_bwd_prop_log_0(&_S190, _S188);
        float _S191 = _S77 * _S187;
        float _S192 = _S78 * _S187;
        DiffPair_float_0 _S193;
        (&_S193)->primal_0 = _S77;
        (&_S193)->differential_0 = 0.0f;
        s_bwd_prop_log_0(&_S193, _S191);
        float _S194 = _S79 * _S186.differential_0;
        float _S195 = _S80 * _S186.differential_0;
        DiffPair_float_0 _S196;
        (&_S196)->primal_0 = _S81;
        (&_S196)->differential_0 = 0.0f;
        s_bwd_prop_log_0(&_S196, _S194);
        float _S197 = - _S195;
        float _S198 = _S192 + _S193.differential_0;
        DiffPair_float_0 _S199;
        (&_S199)->primal_0 = _S82;
        (&_S199)->differential_0 = 0.0f;
        DiffPair_float_0 _S200;
        (&_S200)->primal_0 = 1.00000000317107685e-30f;
        (&_S200)->differential_0 = 0.0f;
        _d_max_0(&_S199, &_S200, _S198);
        float _S201 = - _S199.differential_0;
        float _S202 = _S179 + _S180 + _S189 + _S190.differential_0 + _S201;
        DiffPair_float_0 _S203;
        (&_S203)->primal_0 = _S83;
        (&_S203)->differential_0 = 0.0f;
        DiffPair_float_0 _S204;
        (&_S204)->primal_0 = 1.00000000317107685e-30f;
        (&_S204)->differential_0 = 0.0f;
        _d_max_0(&_S203, &_S204, _S202);
        float _S205 = _S203.differential_0 / _S84;
        float _S206 = _S85 * - _S205;
        float _S207 = _S86 * _S205;
        DiffPair_float_0 _S208;
        (&_S208)->primal_0 = _S87;
        (&_S208)->differential_0 = 0.0f;
        DiffPair_float_0 _S209;
        (&_S209)->primal_0 = _S88;
        (&_S209)->differential_0 = 0.0f;
        _d_min_0(&_S208, &_S209, _S207);
        DiffPair_float_0 _S210;
        (&_S210)->primal_0 = _S89;
        (&_S210)->differential_0 = 0.0f;
        DiffPair_float_0 _S211;
        (&_S211)->primal_0 = _S90;
        (&_S211)->differential_0 = 0.0f;
        _d_min_0(&_S210, &_S211, _S208.differential_0);
        float _S212 = (_S196.differential_0 + _S197 + _S201) / _S84;
        float _S213 = _S91 * - _S212;
        float _S214 = _S86 * _S212;
        DiffPair_float_0 _S215;
        (&_S215)->primal_0 = _S92;
        (&_S215)->differential_0 = 0.0f;
        DiffPair_float_0 _S216;
        (&_S216)->primal_0 = _S88;
        (&_S216)->differential_0 = 0.0f;
        _d_max_0(&_S215, &_S216, _S214);
        DiffPair_float_0 _S217;
        (&_S217)->primal_0 = _S89;
        (&_S217)->differential_0 = 0.0f;
        DiffPair_float_0 _S218;
        (&_S218)->primal_0 = _S90;
        (&_S218)->differential_0 = 0.0f;
        _d_max_0(&_S217, &_S218, _S215.differential_0);
        float _S219 = _S206 + _S213;
        float3  _S220 = make_float3 (_S210.differential_0 + _S217.differential_0 + _S219, _S211.differential_0 + _S218.differential_0 + _S219, _S209.differential_0 + _S216.differential_0 + _S219);
        DiffPair_vectorx3Cfloatx2C3x3E_0 _S221;
        (&_S221)->primal_0 = _S123;
        (&_S221)->differential_0 = _S58;
        s_bwd_prop_exp_1(&_S221, _S220);
        float3  _S222 = make_float3 (2.0f) * _S221.differential_0;
        float3  _S223 = - _S222;
        float s_diff_scale_reg_T_0 = scale_regularization_weight_1 * v_loss_0[int(2)];
        DiffPair_float_0 _S224;
        (&_S224)->primal_0 = _S93;
        (&_S224)->differential_0 = 0.0f;
        DiffPair_float_0 _S225;
        (&_S225)->primal_0 = max_gauss_ratio_1;
        (&_S225)->differential_0 = 0.0f;
        _d_max_0(&_S224, &_S225, s_diff_scale_reg_T_0);
        DiffPair_float_0 _S226;
        (&_S226)->primal_0 = _S94;
        (&_S226)->differential_0 = 0.0f;
        s_bwd_prop_exp_0(&_S226, _S224.differential_0);
        DiffPair_float_0 _S227;
        (&_S227)->primal_0 = _S95;
        (&_S227)->differential_0 = 0.0f;
        DiffPair_float_0 _S228;
        (&_S228)->primal_0 = 80.0f;
        (&_S228)->differential_0 = 0.0f;
        _d_min_0(&_S227, &_S228, _S226.differential_0);
        float _S229 = - _S227.differential_0;
        DiffPair_float_0 _S230;
        (&_S230)->primal_0 = _S96;
        (&_S230)->differential_0 = 0.0f;
        DiffPair_float_0 _S231;
        (&_S231)->primal_0 = _S97;
        (&_S231)->differential_0 = 0.0f;
        _d_min_0(&_S230, &_S231, _S229);
        DiffPair_float_0 _S232;
        (&_S232)->primal_0 = _S98;
        (&_S232)->differential_0 = 0.0f;
        DiffPair_float_0 _S233;
        (&_S233)->primal_0 = _S99;
        (&_S233)->differential_0 = 0.0f;
        _d_min_0(&_S232, &_S233, _S230.differential_0);
        float _S234 = _S227.differential_0 + _S223.x + _S223.y + _S223.z;
        DiffPair_float_0 _S235;
        (&_S235)->primal_0 = _S100;
        (&_S235)->differential_0 = 0.0f;
        DiffPair_float_0 _S236;
        (&_S236)->primal_0 = _S97;
        (&_S236)->differential_0 = 0.0f;
        _d_max_0(&_S235, &_S236, _S234);
        float _S237 = _S231.differential_0 + _S236.differential_0;
        DiffPair_float_0 _S238;
        (&_S238)->primal_0 = _S98;
        (&_S238)->differential_0 = 0.0f;
        DiffPair_float_0 _S239;
        (&_S239)->primal_0 = _S99;
        (&_S239)->differential_0 = 0.0f;
        _d_max_0(&_S238, &_S239, _S235.differential_0);
        float _S240 = _S233.differential_0 + _S239.differential_0;
        float _S241 = _S232.differential_0 + _S238.differential_0;
        float _S242 = _S101 * (0.3333333432674408f * v_loss_0[int(1)]);
        float3  _S243 = make_float3 (_S242, _S242, _S242);
        DiffPair_vectorx3Cfloatx2C3x3E_0 _S244;
        (&_S244)->primal_0 = _S61;
        (&_S244)->differential_0 = _S58;
        DiffPair_vectorx3Cfloatx2C3x3E_0 _S245;
        (&_S245)->primal_0 = _S124;
        (&_S245)->differential_0 = _S58;
        s_bwd_prop_max_0(&_S244, &_S245, _S243);
        float3  _S246 = _S222 + _S244.differential_0 + make_float3 (_S241, _S240, _S237);
        _S71 = v_loss_0[int(4)];
        _S72 = v_loss_0[int(0)];
        _S123 = _S246;
    }
    else
    {
        float _S247 = erank_reg_weight_1 * v_loss_0[int(3)];
        DiffPair_float_0 _S248;
        (&_S248)->primal_0 = _S102;
        (&_S248)->differential_0 = 0.0f;
        DiffPair_float_0 _S249;
        (&_S249)->primal_0 = 0.0f;
        (&_S249)->differential_0 = 0.0f;
        _d_max_0(&_S248, &_S249, _S247);
        float _S250 = - _S248.differential_0;
        DiffPair_float_0 _S251;
        (&_S251)->primal_0 = _S103;
        (&_S251)->differential_0 = 0.0f;
        s_bwd_prop_log_0(&_S251, _S250);
        DiffPair_float_0 _S252;
        (&_S252)->primal_0 = _S104;
        (&_S252)->differential_0 = 0.0f;
        s_bwd_prop_exp_0(&_S252, _S251.differential_0);
        float _S253 = - _S252.differential_0;
        float _S254 = _S105 * _S253;
        float _S255 = _S106 * _S253;
        DiffPair_float_0 _S256;
        (&_S256)->primal_0 = _S105;
        (&_S256)->differential_0 = 0.0f;
        s_bwd_prop_log_0(&_S256, _S254);
        float _S257 = _S107 * _S252.differential_0;
        float _S258 = _S108 * _S252.differential_0;
        DiffPair_float_0 _S259;
        (&_S259)->primal_0 = _S109;
        (&_S259)->differential_0 = 0.0f;
        s_bwd_prop_log_0(&_S259, _S257);
        float _S260 = - _S258;
        float _S261 = _S255 + _S256.differential_0;
        DiffPair_float_0 _S262;
        (&_S262)->primal_0 = _S110;
        (&_S262)->differential_0 = 0.0f;
        DiffPair_float_0 _S263;
        (&_S263)->primal_0 = 1.00000000317107685e-30f;
        (&_S263)->differential_0 = 0.0f;
        _d_max_0(&_S262, &_S263, _S261);
        float _S264 = _S262.differential_0 / _S111;
        float _S265 = _S112 * - _S264;
        float _S266 = _S113 * _S264;
        DiffPair_float_0 _S267;
        (&_S267)->primal_0 = _S114;
        (&_S267)->differential_0 = 0.0f;
        DiffPair_float_0 _S268;
        (&_S268)->primal_0 = _S115;
        (&_S268)->differential_0 = 0.0f;
        _d_min_0(&_S267, &_S268, _S266);
        float _S269 = (_S259.differential_0 + _S260) / _S111;
        float _S270 = _S116 * - _S269;
        float _S271 = _S113 * _S269;
        DiffPair_float_0 _S272;
        (&_S272)->primal_0 = _S114;
        (&_S272)->differential_0 = 0.0f;
        DiffPair_float_0 _S273;
        (&_S273)->primal_0 = _S115;
        (&_S273)->differential_0 = 0.0f;
        _d_max_0(&_S272, &_S273, _S271);
        float _S274 = _S265 + _S270;
        float2  _S275 = make_float2 (_S267.differential_0 + _S272.differential_0 + _S274, _S268.differential_0 + _S273.differential_0 + _S274);
        DiffPair_vectorx3Cfloatx2C2x3E_0 _S276;
        (&_S276)->primal_0 = _S125;
        (&_S276)->differential_0 = _S59;
        s_bwd_prop_exp_2(&_S276, _S275);
        float2  _S277 = make_float2 (2.0f) * _S276.differential_0;
        float2  _S278 = - _S277;
        float s_diff_scale_reg_T_1 = scale_regularization_weight_1 * v_loss_0[int(2)];
        DiffPair_float_0 _S279;
        (&_S279)->primal_0 = _S117;
        (&_S279)->differential_0 = 0.0f;
        DiffPair_float_0 _S280;
        (&_S280)->primal_0 = max_gauss_ratio_1;
        (&_S280)->differential_0 = 0.0f;
        _d_max_0(&_S279, &_S280, s_diff_scale_reg_T_1);
        DiffPair_float_0 _S281;
        (&_S281)->primal_0 = _S118;
        (&_S281)->differential_0 = 0.0f;
        s_bwd_prop_exp_0(&_S281, _S279.differential_0);
        DiffPair_float_0 _S282;
        (&_S282)->primal_0 = _S119;
        (&_S282)->differential_0 = 0.0f;
        DiffPair_float_0 _S283;
        (&_S283)->primal_0 = 80.0f;
        (&_S283)->differential_0 = 0.0f;
        _d_min_0(&_S282, &_S283, _S281.differential_0);
        float _S284 = - _S282.differential_0;
        DiffPair_float_0 _S285;
        (&_S285)->primal_0 = _S120;
        (&_S285)->differential_0 = 0.0f;
        DiffPair_float_0 _S286;
        (&_S286)->primal_0 = _S121;
        (&_S286)->differential_0 = 0.0f;
        _d_min_0(&_S285, &_S286, _S284);
        float _S287 = _S282.differential_0 + _S278.x + _S278.y;
        DiffPair_float_0 _S288;
        (&_S288)->primal_0 = _S120;
        (&_S288)->differential_0 = 0.0f;
        DiffPair_float_0 _S289;
        (&_S289)->primal_0 = _S121;
        (&_S289)->differential_0 = 0.0f;
        _d_max_0(&_S288, &_S289, _S287);
        float _S290 = _S286.differential_0 + _S289.differential_0;
        float _S291 = _S285.differential_0 + _S288.differential_0;
        float _S292 = _S122 * (0.5f * v_loss_0[int(1)]);
        float2  _S293 = make_float2 (_S292, _S292);
        DiffPair_vectorx3Cfloatx2C2x3E_0 _S294;
        (&_S294)->primal_0 = _S126;
        (&_S294)->differential_0 = _S59;
        DiffPair_vectorx3Cfloatx2C2x3E_0 _S295;
        (&_S295)->primal_0 = _S127;
        (&_S295)->differential_0 = _S59;
        s_bwd_prop_max_1(&_S294, &_S295, _S293);
        float2  _S296 = _S277 + _S294.differential_0 + make_float2 (_S291, _S290);
        float3  _S297 = make_float3 (_S296.x, _S296.y, 0.0f);
        _S71 = v_loss_0[int(4)];
        _S72 = v_loss_0[int(0)];
        _S123 = _S297;
    }
    float s_diff_quat_norm_reg_T_0 = quat_norm_reg_weight_1 * _S71;
    float _S298 = - s_diff_quat_norm_reg_T_0;
    DiffPair_float_0 _S299;
    (&_S299)->primal_0 = _S69;
    (&_S299)->differential_0 = 0.0f;
    s_bwd_prop_log_0(&_S299, _S298);
    float _S300 = _S299.differential_0 + s_diff_quat_norm_reg_T_0;
    DiffPair_float_0 _S301;
    (&_S301)->primal_0 = _S68;
    (&_S301)->differential_0 = 0.0f;
    s_bwd_prop_sqrt_0(&_S301, _S300);
    DiffPair_float_0 _S302;
    (&_S302)->primal_0 = _S67;
    (&_S302)->differential_0 = 0.0f;
    DiffPair_float_0 _S303;
    (&_S303)->primal_0 = 9.999999960041972e-13f;
    (&_S303)->differential_0 = 0.0f;
    _d_max_0(&_S302, &_S303, _S301.differential_0);
    float4  _S304 = make_float4 (0.0f);
    DiffPair_vectorx3Cfloatx2C4x3E_0 _S305;
    (&_S305)->primal_0 = quat_1;
    (&_S305)->differential_0 = _S304;
    DiffPair_vectorx3Cfloatx2C4x3E_0 _S306;
    (&_S306)->primal_0 = quat_1;
    (&_S306)->differential_0 = _S304;
    s_bwd_prop_dot_0(&_S305, &_S306, _S302.differential_0);
    float _S307 = mcmc_opacity_reg_weight_1 * _S72;
    DiffPair_float_0 _S308;
    (&_S308)->primal_0 = reg_0;
    (&_S308)->differential_0 = 0.0f;
    DiffPair_float_0 _S309;
    (&_S309)->primal_0 = _S66;
    (&_S309)->differential_0 = 0.0f;
    _d_max_0(&_S308, &_S309, _S307);
    float _S310 = 0.25f * _S309.differential_0;
    float _S311 = - (_S308.differential_0 / _S65);
    DiffPair_float_0 _S312;
    (&_S312)->primal_0 = _S63;
    (&_S312)->differential_0 = 0.0f;
    s_bwd_prop_exp_0(&_S312, _S311);
    float _S313 = _S310 + - _S312.differential_0;
    DiffPair_float_0 _S314;
    (&_S314)->primal_0 = opacity_1;
    (&_S314)->differential_0 = 0.0f;
    DiffPair_float_0 _S315;
    (&_S315)->primal_0 = -80.0f;
    (&_S315)->differential_0 = 0.0f;
    _d_max_0(&_S314, &_S315, _S313);
    DiffPair_float_0 _S316 = _S314;
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S317;
    (&_S317)->primal_0 = scales_1;
    (&_S317)->differential_0 = _S58;
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S318;
    (&_S318)->primal_0 = _S60;
    (&_S318)->differential_0 = _S58;
    s_bwd_prop_max_0(&_S317, &_S318, _S123);
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S319 = _S317;
    float4  _S320 = _S306.differential_0 + _S305.differential_0;
    *v_scales_0 = _S319.differential_0;
    *v_opacity_0 = _S316.differential_0;
    *v_quat_0 = _S320;
    return;
}

