#pragma once

#include "generated/slang.cuh"

inline __device__ Matrix<float, 3, 3>  transpose_0(Matrix<float, 3, 3>  x_0)
{
    Matrix<float, 3, 3>  result_0;
    int r_0 = int(0);
    for(;;)
    {
        if(r_0 < int(3))
        {
        }
        else
        {
            break;
        }
        int c_0 = int(0);
        for(;;)
        {
            if(c_0 < int(3))
            {
            }
            else
            {
                break;
            }
            *_slang_vector_get_element_ptr(((&result_0)->rows + (r_0)), c_0) = _slang_vector_get_element(x_0.rows[c_0], r_0);
            c_0 = c_0 + int(1);
        }
        r_0 = r_0 + int(1);
    }
    return result_0;
}

struct DiffPair_matrixx3Cfloatx2C3x2C3x3E_0
{
    Matrix<float, 3, 3>  primal_0;
    Matrix<float, 3, 3>  differential_0;
};

struct DiffPair_vectorx3Cfloatx2C3x3E_0
{
    float3  primal_0;
    float3  differential_0;
};

inline __device__ void _d_mul_0(DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 * left_0, DiffPair_vectorx3Cfloatx2C3x3E_0 * right_0, float3  dOut_0)
{
    float _S1 = (*left_0).primal_0.rows[int(0)].x * dOut_0.x;
    Matrix<float, 3, 3>  left_d_result_0;
    *&(((&left_d_result_0)->rows + (int(0)))->x) = (*right_0).primal_0.x * dOut_0.x;
    float sum_0 = _S1 + (*left_0).primal_0.rows[int(1)].x * dOut_0.y;
    *&(((&left_d_result_0)->rows + (int(1)))->x) = (*right_0).primal_0.x * dOut_0.y;
    float sum_1 = sum_0 + (*left_0).primal_0.rows[int(2)].x * dOut_0.z;
    *&(((&left_d_result_0)->rows + (int(2)))->x) = (*right_0).primal_0.x * dOut_0.z;
    float3  right_d_result_0;
    *&((&right_d_result_0)->x) = sum_1;
    float _S2 = (*left_0).primal_0.rows[int(0)].y * dOut_0.x;
    *&(((&left_d_result_0)->rows + (int(0)))->y) = (*right_0).primal_0.y * dOut_0.x;
    float sum_2 = _S2 + (*left_0).primal_0.rows[int(1)].y * dOut_0.y;
    *&(((&left_d_result_0)->rows + (int(1)))->y) = (*right_0).primal_0.y * dOut_0.y;
    float sum_3 = sum_2 + (*left_0).primal_0.rows[int(2)].y * dOut_0.z;
    *&(((&left_d_result_0)->rows + (int(2)))->y) = (*right_0).primal_0.y * dOut_0.z;
    *&((&right_d_result_0)->y) = sum_3;
    float _S3 = (*left_0).primal_0.rows[int(0)].z * dOut_0.x;
    *&(((&left_d_result_0)->rows + (int(0)))->z) = (*right_0).primal_0.z * dOut_0.x;
    float sum_4 = _S3 + (*left_0).primal_0.rows[int(1)].z * dOut_0.y;
    *&(((&left_d_result_0)->rows + (int(1)))->z) = (*right_0).primal_0.z * dOut_0.y;
    float sum_5 = sum_4 + (*left_0).primal_0.rows[int(2)].z * dOut_0.z;
    *&(((&left_d_result_0)->rows + (int(2)))->z) = (*right_0).primal_0.z * dOut_0.z;
    *&((&right_d_result_0)->z) = sum_5;
    left_0->primal_0 = (*left_0).primal_0;
    left_0->differential_0 = left_d_result_0;
    right_0->primal_0 = (*right_0).primal_0;
    right_0->differential_0 = right_d_result_0;
    return;
}

inline __device__ float3  mul_0(Matrix<float, 3, 3>  left_1, float3  right_1)
{
    float3  result_1;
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
        int j_0 = int(0);
        float sum_6 = 0.0f;
        for(;;)
        {
            if(j_0 < int(3))
            {
            }
            else
            {
                break;
            }
            float sum_7 = sum_6 + _slang_vector_get_element(left_1.rows[i_0], j_0) * _slang_vector_get_element(right_1, j_0);
            j_0 = j_0 + int(1);
            sum_6 = sum_7;
        }
        *_slang_vector_get_element_ptr(&result_1, i_0) = sum_6;
        i_0 = i_0 + int(1);
    }
    return result_1;
}

inline __device__ float3  max_0(float3  x_1, float3  y_0)
{
    float3  result_2;
    int i_1 = int(0);
    for(;;)
    {
        if(i_1 < int(3))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_2, i_1) = (F32_max((_slang_vector_get_element(x_1, i_1)), (_slang_vector_get_element(y_0, i_1))));
        i_1 = i_1 + int(1);
    }
    return result_2;
}

inline __device__ float3  sh0_to_color(float3  mean_0, Matrix<float, 3, 3>  R_0, float3  t_0, float3  coeff_dc_0, float3  * coeffs_0)
{
    return max_0(make_float3 (0.282094806432724f) * coeff_dc_0 + make_float3 (0.5f), make_float3 (0.0f));
}

inline __device__ float dot_0(float3  x_2, float3  y_1)
{
    int i_2 = int(0);
    float result_3 = 0.0f;
    for(;;)
    {
        if(i_2 < int(3))
        {
        }
        else
        {
            break;
        }
        float result_4 = result_3 + _slang_vector_get_element(x_2, i_2) * _slang_vector_get_element(y_1, i_2);
        i_2 = i_2 + int(1);
        result_3 = result_4;
    }
    return result_3;
}

inline __device__ void s_bwd_prop_mul_0(DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 * _S4, DiffPair_vectorx3Cfloatx2C3x3E_0 * _S5, float3  _S6)
{
    _d_mul_0(_S4, _S5, _S6);
    return;
}

inline __device__ void sh0_to_color_vjp_inplace(float3  mean_1, Matrix<float, 3, 3>  R_1, float3  t_1, float3  coeff_dc_1, float3  * coeffs_1, float3  v_colors_0, float3  * v_coeff_dc_0, float3  * v_coeffs_0, float3  * v_mean_0, Matrix<float, 3, 3>  * v_R_0, float3  * v_t_0)
{
    float3  colors_0 = make_float3 (0.282094806432724f) * coeff_dc_1;
    float3  v_viewdir_0 = make_float3 (0.0f);
    *v_coeff_dc_0 = *v_coeff_dc_0 + make_float3 (0.282094806432724f) * (v_colors_0 * make_float3 (float((colors_0.x) >= -0.5f), float((colors_0.y) >= -0.5f), float((colors_0.z) >= -0.5f)));
    Matrix<float, 3, 3>  _S7 = makeMatrix<float, 3, 3> (0.0f);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S8;
    (&_S8)->primal_0 = transpose_0(R_1);
    (&_S8)->differential_0 = _S7;
    float3  _S9 = make_float3 (0.0f);
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S10;
    (&_S10)->primal_0 = t_1;
    (&_S10)->differential_0 = _S9;
    s_bwd_prop_mul_0(&_S8, &_S10, v_viewdir_0);
    *v_R_0 = *v_R_0 + transpose_0(_S8.differential_0);
    *v_t_0 = *v_t_0 + _S10.differential_0;
    return;
}

inline __device__ void sh0_to_color_vjp_atomic(float3  mean_2, Matrix<float, 3, 3>  R_2, float3  t_2, float3  coeff_dc_2, float3  * coeffs_2, float3  v_colors_1, float3  * v_coeff_dc_1, float3  * v_coeffs_1, float3  * v_mean_1, Matrix<float, 3, 3>  * v_R_1, float3  * v_t_1)
{
    float3  colors_1 = make_float3 (0.282094806432724f) * coeff_dc_2;
    float3  v_viewdir_1 = make_float3 (0.0f);
    *v_coeff_dc_1 = *v_coeff_dc_1 + make_float3 (0.282094806432724f) * (v_colors_1 * make_float3 (float((colors_1.x) >= -0.5f), float((colors_1.y) >= -0.5f), float((colors_1.z) >= -0.5f)));
    Matrix<float, 3, 3>  _S11 = makeMatrix<float, 3, 3> (0.0f);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S12;
    (&_S12)->primal_0 = transpose_0(R_2);
    (&_S12)->differential_0 = _S11;
    float3  _S13 = make_float3 (0.0f);
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S14;
    (&_S14)->primal_0 = t_2;
    (&_S14)->differential_0 = _S13;
    s_bwd_prop_mul_0(&_S12, &_S14, v_viewdir_1);
    *v_R_1 = *v_R_1 + transpose_0(_S12.differential_0);
    *v_t_1 = *v_t_1 + _S14.differential_0;
    return;
}

inline __device__ float3  sh1_to_color(float3  mean_3, Matrix<float, 3, 3>  R_3, float3  t_3, float3  coeff_dc_3, float3  * coeffs_3)
{
    float3  _S15 = mean_3 + mul_0(transpose_0(R_3), t_3);
    float _S16 = _S15.x;
    float _S17 = _S15.y;
    float _S18 = _S15.z;
    float inv_norm_0 = (F32_rsqrt((_S16 * _S16 + _S17 * _S17 + _S18 * _S18)));
    return max_0(make_float3 (0.282094806432724f) * coeff_dc_3 + make_float3 (0.48860251903533936f) * (make_float3 (- (_S17 * inv_norm_0)) * *(coeffs_3 + int(0)) + make_float3 (_S18 * inv_norm_0) * *(coeffs_3 + int(1)) - make_float3 (_S16 * inv_norm_0) * *(coeffs_3 + int(2))) + make_float3 (0.5f), make_float3 (0.0f));
}

inline __device__ void sh1_to_color_vjp_inplace(float3  mean_4, Matrix<float, 3, 3>  R_4, float3  t_4, float3  coeff_dc_4, float3  * coeffs_4, float3  v_colors_2, float3  * v_coeff_dc_2, float3  * v_coeffs_2, float3  * v_mean_2, Matrix<float, 3, 3>  * v_R_2, float3  * v_t_2)
{
    Matrix<float, 3, 3>  _S19 = transpose_0(R_4);
    float3  _S20 = mean_4 + mul_0(_S19, t_4);
    float _S21 = _S20.x;
    float _S22 = _S20.y;
    float _S23 = _S20.z;
    float inv_norm_1 = (F32_rsqrt((_S21 * _S21 + _S22 * _S22 + _S23 * _S23)));
    float x_3 = _S21 * inv_norm_1;
    float y_2 = _S22 * inv_norm_1;
    float z_0 = _S23 * inv_norm_1;
    float3  * _S24 = coeffs_4 + int(0);
    float3  * _S25 = coeffs_4 + int(1);
    float3  * _S26 = coeffs_4 + int(2);
    float3  colors_2 = make_float3 (0.282094806432724f) * coeff_dc_4 + make_float3 (0.48860251903533936f) * (make_float3 (- y_2) * *_S24 + make_float3 (z_0) * *_S25 - make_float3 (x_3) * *_S26);
    float3  _S27 = v_colors_2 * make_float3 (float((colors_2.x) >= -0.5f), float((colors_2.y) >= -0.5f), float((colors_2.z) >= -0.5f));
    *v_coeff_dc_2 = *v_coeff_dc_2 + make_float3 (0.282094806432724f) * _S27;
    float3  * _S28 = v_coeffs_2 + int(0);
    *_S28 = *_S28 + make_float3 (-0.48860251903533936f * y_2) * _S27;
    float3  * _S29 = v_coeffs_2 + int(1);
    *_S29 = *_S29 + make_float3 (0.48860251903533936f * z_0) * _S27;
    float3  * _S30 = v_coeffs_2 + int(2);
    *_S30 = *_S30 + make_float3 (-0.48860251903533936f * x_3) * _S27;
    float3  dir_n_0 = make_float3 (x_3, y_2, z_0);
    float3  v_dir_n_0 = make_float3 (-0.48860251903533936f * dot_0(*_S26, _S27), -0.48860251903533936f * dot_0(*_S24, _S27), 0.48860251903533936f * dot_0(*_S25, _S27));
    float3  _S31 = (v_dir_n_0 - make_float3 (dot_0(v_dir_n_0, dir_n_0)) * dir_n_0) * make_float3 (inv_norm_1);
    Matrix<float, 3, 3>  _S32 = makeMatrix<float, 3, 3> (0.0f);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S33;
    (&_S33)->primal_0 = _S19;
    (&_S33)->differential_0 = _S32;
    float3  _S34 = make_float3 (0.0f);
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S35;
    (&_S35)->primal_0 = t_4;
    (&_S35)->differential_0 = _S34;
    s_bwd_prop_mul_0(&_S33, &_S35, _S31);
    Matrix<float, 3, 3>  _S36 = transpose_0(_S33.differential_0);
    *v_mean_2 = *v_mean_2 + _S31;
    *v_R_2 = *v_R_2 + _S36;
    *v_t_2 = *v_t_2 + _S35.differential_0;
    return;
}

inline __device__ void sh1_to_color_vjp_atomic(float3  mean_5, Matrix<float, 3, 3>  R_5, float3  t_5, float3  coeff_dc_5, float3  * coeffs_5, float3  v_colors_3, float3  * v_coeff_dc_3, float3  * v_coeffs_3, float3  * v_mean_3, Matrix<float, 3, 3>  * v_R_3, float3  * v_t_3)
{
    Matrix<float, 3, 3>  _S37 = transpose_0(R_5);
    float3  _S38 = mean_5 + mul_0(_S37, t_5);
    float _S39 = _S38.x;
    float _S40 = _S38.y;
    float _S41 = _S38.z;
    float inv_norm_2 = (F32_rsqrt((_S39 * _S39 + _S40 * _S40 + _S41 * _S41)));
    float x_4 = _S39 * inv_norm_2;
    float y_3 = _S40 * inv_norm_2;
    float z_1 = _S41 * inv_norm_2;
    float3  * _S42 = coeffs_5 + int(0);
    float3  * _S43 = coeffs_5 + int(1);
    float3  * _S44 = coeffs_5 + int(2);
    float3  colors_3 = make_float3 (0.282094806432724f) * coeff_dc_5 + make_float3 (0.48860251903533936f) * (make_float3 (- y_3) * *_S42 + make_float3 (z_1) * *_S43 - make_float3 (x_4) * *_S44);
    float3  _S45 = v_colors_3 * make_float3 (float((colors_3.x) >= -0.5f), float((colors_3.y) >= -0.5f), float((colors_3.z) >= -0.5f));
    *v_coeff_dc_3 = *v_coeff_dc_3 + make_float3 (0.282094806432724f) * _S45;
    float3  temp_0 = make_float3 (-0.48860251903533936f * y_3) * _S45;
    float _S46 = dot_0(temp_0, temp_0);
    bool _S47;
    if((F32_isfinite((_S46))))
    {
        _S47 = _S46 != 0.0f;
    }
    else
    {
        _S47 = false;
    }
    if(_S47)
    {
        float3  * _S48 = v_coeffs_3 + int(0);
        float _S49 = atomicAdd(&(_S48->x), temp_0.x);
        float _S50 = atomicAdd(&(_S48->y), temp_0.y);
        float _S51 = atomicAdd(&(_S48->z), temp_0.z);
    }
    float3  temp_1 = make_float3 (0.48860251903533936f * z_1) * _S45;
    float _S52 = dot_0(temp_1, temp_1);
    if((F32_isfinite((_S52))))
    {
        _S47 = _S52 != 0.0f;
    }
    else
    {
        _S47 = false;
    }
    if(_S47)
    {
        float3  * _S53 = v_coeffs_3 + int(1);
        float _S54 = atomicAdd(&(_S53->x), temp_1.x);
        float _S55 = atomicAdd(&(_S53->y), temp_1.y);
        float _S56 = atomicAdd(&(_S53->z), temp_1.z);
    }
    float3  temp_2 = make_float3 (-0.48860251903533936f * x_4) * _S45;
    float _S57 = dot_0(temp_2, temp_2);
    if((F32_isfinite((_S57))))
    {
        _S47 = _S57 != 0.0f;
    }
    else
    {
        _S47 = false;
    }
    if(_S47)
    {
        float3  * _S58 = v_coeffs_3 + int(2);
        float _S59 = atomicAdd(&(_S58->x), temp_2.x);
        float _S60 = atomicAdd(&(_S58->y), temp_2.y);
        float _S61 = atomicAdd(&(_S58->z), temp_2.z);
    }
    float3  dir_n_1 = make_float3 (x_4, y_3, z_1);
    float3  v_dir_n_1 = make_float3 (-0.48860251903533936f * dot_0(*_S44, _S45), -0.48860251903533936f * dot_0(*_S42, _S45), 0.48860251903533936f * dot_0(*_S43, _S45));
    float3  _S62 = (v_dir_n_1 - make_float3 (dot_0(v_dir_n_1, dir_n_1)) * dir_n_1) * make_float3 (inv_norm_2);
    Matrix<float, 3, 3>  _S63 = makeMatrix<float, 3, 3> (0.0f);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S64;
    (&_S64)->primal_0 = _S37;
    (&_S64)->differential_0 = _S63;
    float3  _S65 = make_float3 (0.0f);
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S66;
    (&_S66)->primal_0 = t_5;
    (&_S66)->differential_0 = _S65;
    s_bwd_prop_mul_0(&_S64, &_S66, _S62);
    Matrix<float, 3, 3>  _S67 = transpose_0(_S64.differential_0);
    *v_mean_3 = *v_mean_3 + _S62;
    *v_R_3 = *v_R_3 + _S67;
    *v_t_3 = *v_t_3 + _S66.differential_0;
    return;
}

inline __device__ float3  sh2_to_color(float3  mean_6, Matrix<float, 3, 3>  R_6, float3  t_6, float3  coeff_dc_6, float3  * coeffs_6)
{
    float3  _S68 = mean_6 + mul_0(transpose_0(R_6), t_6);
    float _S69 = _S68.x;
    float _S70 = _S68.y;
    float _S71 = _S68.z;
    float inv_norm_3 = (F32_rsqrt((_S69 * _S69 + _S70 * _S70 + _S71 * _S71)));
    float x_5 = _S69 * inv_norm_3;
    float y_4 = _S70 * inv_norm_3;
    float z_2 = _S71 * inv_norm_3;
    float fTmp0B_0 = -1.09254848957061768f * z_2;
    return max_0(make_float3 (0.282094806432724f) * coeff_dc_6 + make_float3 (0.48860251903533936f) * (make_float3 (- y_4) * *(coeffs_6 + int(0)) + make_float3 (z_2) * *(coeffs_6 + int(1)) - make_float3 (x_5) * *(coeffs_6 + int(2))) + (make_float3 (0.54627424478530884f * (2.0f * x_5 * y_4)) * *(coeffs_6 + int(3)) + make_float3 (fTmp0B_0 * y_4) * *(coeffs_6 + int(4)) + make_float3 (0.94617468118667603f * (z_2 * z_2) - 0.31539157032966614f) * *(coeffs_6 + int(5)) + make_float3 (fTmp0B_0 * x_5) * *(coeffs_6 + int(6)) + make_float3 (0.54627424478530884f * (x_5 * x_5 - y_4 * y_4)) * *(coeffs_6 + int(7))) + make_float3 (0.5f), make_float3 (0.0f));
}

inline __device__ void sh2_to_color_vjp_inplace(float3  mean_7, Matrix<float, 3, 3>  R_7, float3  t_7, float3  coeff_dc_7, float3  * coeffs_7, float3  v_colors_4, float3  * v_coeff_dc_4, float3  * v_coeffs_4, float3  * v_mean_4, Matrix<float, 3, 3>  * v_R_4, float3  * v_t_4)
{
    Matrix<float, 3, 3>  _S72 = transpose_0(R_7);
    float3  _S73 = mean_7 + mul_0(_S72, t_7);
    float _S74 = _S73.x;
    float _S75 = _S73.y;
    float _S76 = _S73.z;
    float inv_norm_4 = (F32_rsqrt((_S74 * _S74 + _S75 * _S75 + _S76 * _S76)));
    float x_6 = _S74 * inv_norm_4;
    float y_5 = _S75 * inv_norm_4;
    float z_3 = _S76 * inv_norm_4;
    float3  * _S77 = coeffs_7 + int(0);
    float3  * _S78 = coeffs_7 + int(1);
    float3  * _S79 = coeffs_7 + int(2);
    float fTmp0B_1 = -1.09254848957061768f * z_3;
    float _S80 = 2.0f * x_6;
    float pSH6_0 = 0.94617468118667603f * (z_3 * z_3) - 0.31539157032966614f;
    float pSH7_0 = fTmp0B_1 * x_6;
    float pSH5_0 = fTmp0B_1 * y_5;
    float pSH8_0 = 0.54627424478530884f * (x_6 * x_6 - y_5 * y_5);
    float pSH4_0 = 0.54627424478530884f * (_S80 * y_5);
    float3  * _S81 = coeffs_7 + int(3);
    float3  * _S82 = coeffs_7 + int(4);
    float3  * _S83 = coeffs_7 + int(5);
    float3  * _S84 = coeffs_7 + int(6);
    float3  * _S85 = coeffs_7 + int(7);
    float3  colors_4 = make_float3 (0.282094806432724f) * coeff_dc_7 + make_float3 (0.48860251903533936f) * (make_float3 (- y_5) * *_S77 + make_float3 (z_3) * *_S78 - make_float3 (x_6) * *_S79) + (make_float3 (pSH4_0) * *_S81 + make_float3 (pSH5_0) * *_S82 + make_float3 (pSH6_0) * *_S83 + make_float3 (pSH7_0) * *_S84 + make_float3 (pSH8_0) * *_S85);
    float3  _S86 = v_colors_4 * make_float3 (float((colors_4.x) >= -0.5f), float((colors_4.y) >= -0.5f), float((colors_4.z) >= -0.5f));
    *v_coeff_dc_4 = *v_coeff_dc_4 + make_float3 (0.282094806432724f) * _S86;
    float3  * _S87 = v_coeffs_4 + int(0);
    *_S87 = *_S87 + make_float3 (-0.48860251903533936f * y_5) * _S86;
    float3  * _S88 = v_coeffs_4 + int(1);
    *_S88 = *_S88 + make_float3 (0.48860251903533936f * z_3) * _S86;
    float3  * _S89 = v_coeffs_4 + int(2);
    *_S89 = *_S89 + make_float3 (-0.48860251903533936f * x_6) * _S86;
    float _S90 = -0.48860251903533936f * dot_0(*_S79, _S86);
    float _S91 = -0.48860251903533936f * dot_0(*_S77, _S86);
    float _S92 = 0.48860251903533936f * dot_0(*_S78, _S86);
    float3  * _S93 = v_coeffs_4 + int(3);
    *_S93 = *_S93 + make_float3 (pSH4_0) * _S86;
    float3  * _S94 = v_coeffs_4 + int(4);
    *_S94 = *_S94 + make_float3 (pSH5_0) * _S86;
    float3  * _S95 = v_coeffs_4 + int(5);
    *_S95 = *_S95 + make_float3 (pSH6_0) * _S86;
    float3  * _S96 = v_coeffs_4 + int(6);
    *_S96 = *_S96 + make_float3 (pSH7_0) * _S86;
    float3  * _S97 = v_coeffs_4 + int(7);
    *_S97 = *_S97 + make_float3 (pSH8_0) * _S86;
    float pSH8_x_0 = 0.54627424478530884f * _S80;
    float3  dir_n_2 = make_float3 (x_6, y_5, z_3);
    float3  v_dir_n_2 = make_float3 (_S90 + dot_0(_S86, make_float3 (0.54627424478530884f * (2.0f * y_5)) * *_S81 + make_float3 (pSH8_x_0) * *_S85 + make_float3 (fTmp0B_1) * *_S84), _S91 + dot_0(_S86, make_float3 (pSH8_x_0) * *_S81 + make_float3 (0.54627424478530884f * (-2.0f * y_5)) * *_S85 + make_float3 (fTmp0B_1) * *_S82), _S92 + dot_0(_S86, make_float3 (1.89234936237335205f * z_3) * *_S83 + make_float3 (-1.09254848957061768f * x_6) * *_S84 + make_float3 (-1.09254848957061768f * y_5) * *_S82));
    float3  _S98 = (v_dir_n_2 - make_float3 (dot_0(v_dir_n_2, dir_n_2)) * dir_n_2) * make_float3 (inv_norm_4);
    Matrix<float, 3, 3>  _S99 = makeMatrix<float, 3, 3> (0.0f);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S100;
    (&_S100)->primal_0 = _S72;
    (&_S100)->differential_0 = _S99;
    float3  _S101 = make_float3 (0.0f);
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S102;
    (&_S102)->primal_0 = t_7;
    (&_S102)->differential_0 = _S101;
    s_bwd_prop_mul_0(&_S100, &_S102, _S98);
    Matrix<float, 3, 3>  _S103 = transpose_0(_S100.differential_0);
    *v_mean_4 = *v_mean_4 + _S98;
    *v_R_4 = *v_R_4 + _S103;
    *v_t_4 = *v_t_4 + _S102.differential_0;
    return;
}

inline __device__ void sh2_to_color_vjp_atomic(float3  mean_8, Matrix<float, 3, 3>  R_8, float3  t_8, float3  coeff_dc_8, float3  * coeffs_8, float3  v_colors_5, float3  * v_coeff_dc_5, float3  * v_coeffs_5, float3  * v_mean_5, Matrix<float, 3, 3>  * v_R_5, float3  * v_t_5)
{
    Matrix<float, 3, 3>  _S104 = transpose_0(R_8);
    float3  _S105 = mean_8 + mul_0(_S104, t_8);
    float _S106 = _S105.x;
    float _S107 = _S105.y;
    float _S108 = _S105.z;
    float inv_norm_5 = (F32_rsqrt((_S106 * _S106 + _S107 * _S107 + _S108 * _S108)));
    float x_7 = _S106 * inv_norm_5;
    float y_6 = _S107 * inv_norm_5;
    float z_4 = _S108 * inv_norm_5;
    float3  * _S109 = coeffs_8 + int(0);
    float3  * _S110 = coeffs_8 + int(1);
    float3  * _S111 = coeffs_8 + int(2);
    float fTmp0B_2 = -1.09254848957061768f * z_4;
    float _S112 = 2.0f * x_7;
    float pSH6_1 = 0.94617468118667603f * (z_4 * z_4) - 0.31539157032966614f;
    float pSH7_1 = fTmp0B_2 * x_7;
    float pSH5_1 = fTmp0B_2 * y_6;
    float pSH8_1 = 0.54627424478530884f * (x_7 * x_7 - y_6 * y_6);
    float pSH4_1 = 0.54627424478530884f * (_S112 * y_6);
    float3  * _S113 = coeffs_8 + int(3);
    float3  * _S114 = coeffs_8 + int(4);
    float3  * _S115 = coeffs_8 + int(5);
    float3  * _S116 = coeffs_8 + int(6);
    float3  * _S117 = coeffs_8 + int(7);
    float3  colors_5 = make_float3 (0.282094806432724f) * coeff_dc_8 + make_float3 (0.48860251903533936f) * (make_float3 (- y_6) * *_S109 + make_float3 (z_4) * *_S110 - make_float3 (x_7) * *_S111) + (make_float3 (pSH4_1) * *_S113 + make_float3 (pSH5_1) * *_S114 + make_float3 (pSH6_1) * *_S115 + make_float3 (pSH7_1) * *_S116 + make_float3 (pSH8_1) * *_S117);
    float3  _S118 = v_colors_5 * make_float3 (float((colors_5.x) >= -0.5f), float((colors_5.y) >= -0.5f), float((colors_5.z) >= -0.5f));
    *v_coeff_dc_5 = *v_coeff_dc_5 + make_float3 (0.282094806432724f) * _S118;
    float3  temp_3 = make_float3 (-0.48860251903533936f * y_6) * _S118;
    float _S119 = dot_0(temp_3, temp_3);
    bool _S120;
    if((F32_isfinite((_S119))))
    {
        _S120 = _S119 != 0.0f;
    }
    else
    {
        _S120 = false;
    }
    if(_S120)
    {
        float3  * _S121 = v_coeffs_5 + int(0);
        float _S122 = atomicAdd(&(_S121->x), temp_3.x);
        float _S123 = atomicAdd(&(_S121->y), temp_3.y);
        float _S124 = atomicAdd(&(_S121->z), temp_3.z);
    }
    float3  temp_4 = make_float3 (0.48860251903533936f * z_4) * _S118;
    float _S125 = dot_0(temp_4, temp_4);
    if((F32_isfinite((_S125))))
    {
        _S120 = _S125 != 0.0f;
    }
    else
    {
        _S120 = false;
    }
    if(_S120)
    {
        float3  * _S126 = v_coeffs_5 + int(1);
        float _S127 = atomicAdd(&(_S126->x), temp_4.x);
        float _S128 = atomicAdd(&(_S126->y), temp_4.y);
        float _S129 = atomicAdd(&(_S126->z), temp_4.z);
    }
    float3  temp_5 = make_float3 (-0.48860251903533936f * x_7) * _S118;
    float _S130 = dot_0(temp_5, temp_5);
    if((F32_isfinite((_S130))))
    {
        _S120 = _S130 != 0.0f;
    }
    else
    {
        _S120 = false;
    }
    if(_S120)
    {
        float3  * _S131 = v_coeffs_5 + int(2);
        float _S132 = atomicAdd(&(_S131->x), temp_5.x);
        float _S133 = atomicAdd(&(_S131->y), temp_5.y);
        float _S134 = atomicAdd(&(_S131->z), temp_5.z);
    }
    float _S135 = -0.48860251903533936f * dot_0(*_S111, _S118);
    float _S136 = -0.48860251903533936f * dot_0(*_S109, _S118);
    float _S137 = 0.48860251903533936f * dot_0(*_S110, _S118);
    float3  temp_6 = make_float3 (pSH4_1) * _S118;
    float _S138 = dot_0(temp_6, temp_6);
    if((F32_isfinite((_S138))))
    {
        _S120 = _S138 != 0.0f;
    }
    else
    {
        _S120 = false;
    }
    if(_S120)
    {
        float3  * _S139 = v_coeffs_5 + int(3);
        float _S140 = atomicAdd(&(_S139->x), temp_6.x);
        float _S141 = atomicAdd(&(_S139->y), temp_6.y);
        float _S142 = atomicAdd(&(_S139->z), temp_6.z);
    }
    float3  temp_7 = make_float3 (pSH5_1) * _S118;
    float _S143 = dot_0(temp_7, temp_7);
    if((F32_isfinite((_S143))))
    {
        _S120 = _S143 != 0.0f;
    }
    else
    {
        _S120 = false;
    }
    if(_S120)
    {
        float3  * _S144 = v_coeffs_5 + int(4);
        float _S145 = atomicAdd(&(_S144->x), temp_7.x);
        float _S146 = atomicAdd(&(_S144->y), temp_7.y);
        float _S147 = atomicAdd(&(_S144->z), temp_7.z);
    }
    float3  temp_8 = make_float3 (pSH6_1) * _S118;
    float _S148 = dot_0(temp_8, temp_8);
    if((F32_isfinite((_S148))))
    {
        _S120 = _S148 != 0.0f;
    }
    else
    {
        _S120 = false;
    }
    if(_S120)
    {
        float3  * _S149 = v_coeffs_5 + int(5);
        float _S150 = atomicAdd(&(_S149->x), temp_8.x);
        float _S151 = atomicAdd(&(_S149->y), temp_8.y);
        float _S152 = atomicAdd(&(_S149->z), temp_8.z);
    }
    float3  temp_9 = make_float3 (pSH7_1) * _S118;
    float _S153 = dot_0(temp_9, temp_9);
    if((F32_isfinite((_S153))))
    {
        _S120 = _S153 != 0.0f;
    }
    else
    {
        _S120 = false;
    }
    if(_S120)
    {
        float3  * _S154 = v_coeffs_5 + int(6);
        float _S155 = atomicAdd(&(_S154->x), temp_9.x);
        float _S156 = atomicAdd(&(_S154->y), temp_9.y);
        float _S157 = atomicAdd(&(_S154->z), temp_9.z);
    }
    float3  temp_10 = make_float3 (pSH8_1) * _S118;
    float _S158 = dot_0(temp_10, temp_10);
    if((F32_isfinite((_S158))))
    {
        _S120 = _S158 != 0.0f;
    }
    else
    {
        _S120 = false;
    }
    if(_S120)
    {
        float3  * _S159 = v_coeffs_5 + int(7);
        float _S160 = atomicAdd(&(_S159->x), temp_10.x);
        float _S161 = atomicAdd(&(_S159->y), temp_10.y);
        float _S162 = atomicAdd(&(_S159->z), temp_10.z);
    }
    float pSH8_x_1 = 0.54627424478530884f * _S112;
    float3  dir_n_3 = make_float3 (x_7, y_6, z_4);
    float3  v_dir_n_3 = make_float3 (_S135 + dot_0(_S118, make_float3 (0.54627424478530884f * (2.0f * y_6)) * *_S113 + make_float3 (pSH8_x_1) * *_S117 + make_float3 (fTmp0B_2) * *_S116), _S136 + dot_0(_S118, make_float3 (pSH8_x_1) * *_S113 + make_float3 (0.54627424478530884f * (-2.0f * y_6)) * *_S117 + make_float3 (fTmp0B_2) * *_S114), _S137 + dot_0(_S118, make_float3 (1.89234936237335205f * z_4) * *_S115 + make_float3 (-1.09254848957061768f * x_7) * *_S116 + make_float3 (-1.09254848957061768f * y_6) * *_S114));
    float3  _S163 = (v_dir_n_3 - make_float3 (dot_0(v_dir_n_3, dir_n_3)) * dir_n_3) * make_float3 (inv_norm_5);
    Matrix<float, 3, 3>  _S164 = makeMatrix<float, 3, 3> (0.0f);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S165;
    (&_S165)->primal_0 = _S104;
    (&_S165)->differential_0 = _S164;
    float3  _S166 = make_float3 (0.0f);
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S167;
    (&_S167)->primal_0 = t_8;
    (&_S167)->differential_0 = _S166;
    s_bwd_prop_mul_0(&_S165, &_S167, _S163);
    Matrix<float, 3, 3>  _S168 = transpose_0(_S165.differential_0);
    *v_mean_5 = *v_mean_5 + _S163;
    *v_R_5 = *v_R_5 + _S168;
    *v_t_5 = *v_t_5 + _S167.differential_0;
    return;
}

inline __device__ float3  sh3_to_color(float3  mean_9, Matrix<float, 3, 3>  R_9, float3  t_9, float3  coeff_dc_9, float3  * coeffs_9)
{
    float3  _S169 = mean_9 + mul_0(transpose_0(R_9), t_9);
    float _S170 = _S169.x;
    float _S171 = _S169.y;
    float _S172 = _S169.z;
    float inv_norm_6 = (F32_rsqrt((_S170 * _S170 + _S171 * _S171 + _S172 * _S172)));
    float x_8 = _S170 * inv_norm_6;
    float y_7 = _S171 * inv_norm_6;
    float z_5 = _S172 * inv_norm_6;
    float z2_0 = z_5 * z_5;
    float fTmp0B_3 = -1.09254848957061768f * z_5;
    float fC1_0 = x_8 * x_8 - y_7 * y_7;
    float fS1_0 = 2.0f * x_8 * y_7;
    float fTmp0C_0 = -2.28522896766662598f * z2_0 + 0.4570457935333252f;
    float fTmp1B_0 = 1.44530570507049561f * z_5;
    return max_0(make_float3 (0.282094806432724f) * coeff_dc_9 + make_float3 (0.48860251903533936f) * (make_float3 (- y_7) * *(coeffs_9 + int(0)) + make_float3 (z_5) * *(coeffs_9 + int(1)) - make_float3 (x_8) * *(coeffs_9 + int(2))) + (make_float3 (0.54627424478530884f * fS1_0) * *(coeffs_9 + int(3)) + make_float3 (fTmp0B_3 * y_7) * *(coeffs_9 + int(4)) + make_float3 (0.94617468118667603f * z2_0 - 0.31539157032966614f) * *(coeffs_9 + int(5)) + make_float3 (fTmp0B_3 * x_8) * *(coeffs_9 + int(6)) + make_float3 (0.54627424478530884f * fC1_0) * *(coeffs_9 + int(7))) + (make_float3 (-0.59004360437393188f * (x_8 * fS1_0 + y_7 * fC1_0)) * *(coeffs_9 + int(8)) + make_float3 (fTmp1B_0 * fS1_0) * *(coeffs_9 + int(9)) + make_float3 (fTmp0C_0 * y_7) * *(coeffs_9 + int(10)) + make_float3 (z_5 * (1.86588168144226074f * z2_0 - 1.11952900886535645f)) * *(coeffs_9 + int(11)) + make_float3 (fTmp0C_0 * x_8) * *(coeffs_9 + int(12)) + make_float3 (fTmp1B_0 * fC1_0) * *(coeffs_9 + int(13)) + make_float3 (-0.59004360437393188f * (x_8 * fC1_0 - y_7 * fS1_0)) * *(coeffs_9 + int(14))) + make_float3 (0.5f), make_float3 (0.0f));
}

inline __device__ void sh3_to_color_vjp_inplace(float3  mean_10, Matrix<float, 3, 3>  R_10, float3  t_10, float3  coeff_dc_10, float3  * coeffs_10, float3  v_colors_6, float3  * v_coeff_dc_6, float3  * v_coeffs_6, float3  * v_mean_6, Matrix<float, 3, 3>  * v_R_6, float3  * v_t_6)
{
    Matrix<float, 3, 3>  _S173 = transpose_0(R_10);
    float3  _S174 = mean_10 + mul_0(_S173, t_10);
    float _S175 = _S174.x;
    float _S176 = _S174.y;
    float _S177 = _S174.z;
    float inv_norm_7 = (F32_rsqrt((_S175 * _S175 + _S176 * _S176 + _S177 * _S177)));
    float x_9 = _S175 * inv_norm_7;
    float y_8 = _S176 * inv_norm_7;
    float z_6 = _S177 * inv_norm_7;
    float3  * _S178 = coeffs_10 + int(0);
    float3  * _S179 = coeffs_10 + int(1);
    float3  * _S180 = coeffs_10 + int(2);
    float z2_1 = z_6 * z_6;
    float fTmp0B_4 = -1.09254848957061768f * z_6;
    float fC1_1 = x_9 * x_9 - y_8 * y_8;
    float _S181 = 2.0f * x_9;
    float fS1_1 = _S181 * y_8;
    float pSH6_2 = 0.94617468118667603f * z2_1 - 0.31539157032966614f;
    float pSH7_2 = fTmp0B_4 * x_9;
    float pSH5_2 = fTmp0B_4 * y_8;
    float pSH8_2 = 0.54627424478530884f * fC1_1;
    float pSH4_2 = 0.54627424478530884f * fS1_1;
    float3  * _S182 = coeffs_10 + int(3);
    float3  * _S183 = coeffs_10 + int(4);
    float3  * _S184 = coeffs_10 + int(5);
    float3  * _S185 = coeffs_10 + int(6);
    float3  * _S186 = coeffs_10 + int(7);
    float fTmp0C_1 = -2.28522896766662598f * z2_1 + 0.4570457935333252f;
    float fTmp1B_1 = 1.44530570507049561f * z_6;
    float pSH12_0 = z_6 * (1.86588168144226074f * z2_1 - 1.11952900886535645f);
    float pSH13_0 = fTmp0C_1 * x_9;
    float pSH11_0 = fTmp0C_1 * y_8;
    float pSH14_0 = fTmp1B_1 * fC1_1;
    float pSH10_0 = fTmp1B_1 * fS1_1;
    float pSH15_0 = -0.59004360437393188f * (x_9 * fC1_1 - y_8 * fS1_1);
    float pSH9_0 = -0.59004360437393188f * (x_9 * fS1_1 + y_8 * fC1_1);
    float3  * _S187 = coeffs_10 + int(8);
    float3  * _S188 = coeffs_10 + int(9);
    float3  * _S189 = coeffs_10 + int(10);
    float3  * _S190 = coeffs_10 + int(11);
    float3  * _S191 = coeffs_10 + int(12);
    float3  * _S192 = coeffs_10 + int(13);
    float3  * _S193 = coeffs_10 + int(14);
    float3  colors_6 = make_float3 (0.282094806432724f) * coeff_dc_10 + make_float3 (0.48860251903533936f) * (make_float3 (- y_8) * *_S178 + make_float3 (z_6) * *_S179 - make_float3 (x_9) * *_S180) + (make_float3 (pSH4_2) * *_S182 + make_float3 (pSH5_2) * *_S183 + make_float3 (pSH6_2) * *_S184 + make_float3 (pSH7_2) * *_S185 + make_float3 (pSH8_2) * *_S186) + (make_float3 (pSH9_0) * *_S187 + make_float3 (pSH10_0) * *_S188 + make_float3 (pSH11_0) * *_S189 + make_float3 (pSH12_0) * *_S190 + make_float3 (pSH13_0) * *_S191 + make_float3 (pSH14_0) * *_S192 + make_float3 (pSH15_0) * *_S193);
    float3  _S194 = v_colors_6 * make_float3 (float((colors_6.x) >= -0.5f), float((colors_6.y) >= -0.5f), float((colors_6.z) >= -0.5f));
    *v_coeff_dc_6 = *v_coeff_dc_6 + make_float3 (0.282094806432724f) * _S194;
    float3  * _S195 = v_coeffs_6 + int(0);
    *_S195 = *_S195 + make_float3 (-0.48860251903533936f * y_8) * _S194;
    float3  * _S196 = v_coeffs_6 + int(1);
    *_S196 = *_S196 + make_float3 (0.48860251903533936f * z_6) * _S194;
    float3  * _S197 = v_coeffs_6 + int(2);
    *_S197 = *_S197 + make_float3 (-0.48860251903533936f * x_9) * _S194;
    float _S198 = -0.48860251903533936f * dot_0(*_S180, _S194);
    float _S199 = -0.48860251903533936f * dot_0(*_S178, _S194);
    float _S200 = 0.48860251903533936f * dot_0(*_S179, _S194);
    float3  * _S201 = v_coeffs_6 + int(3);
    *_S201 = *_S201 + make_float3 (pSH4_2) * _S194;
    float3  * _S202 = v_coeffs_6 + int(4);
    *_S202 = *_S202 + make_float3 (pSH5_2) * _S194;
    float3  * _S203 = v_coeffs_6 + int(5);
    *_S203 = *_S203 + make_float3 (pSH6_2) * _S194;
    float3  * _S204 = v_coeffs_6 + int(6);
    *_S204 = *_S204 + make_float3 (pSH7_2) * _S194;
    float3  * _S205 = v_coeffs_6 + int(7);
    *_S205 = *_S205 + make_float3 (pSH8_2) * _S194;
    float fC1_y_0 = -2.0f * y_8;
    float fS1_x_0 = 2.0f * y_8;
    float pSH8_x_2 = 0.54627424478530884f * _S181;
    float v_x_0 = _S198 + dot_0(_S194, make_float3 (0.54627424478530884f * fS1_x_0) * *_S182 + make_float3 (pSH8_x_2) * *_S186 + make_float3 (fTmp0B_4) * *_S185);
    float v_y_0 = _S199 + dot_0(_S194, make_float3 (pSH8_x_2) * *_S182 + make_float3 (0.54627424478530884f * fC1_y_0) * *_S186 + make_float3 (fTmp0B_4) * *_S183);
    float v_z_0 = _S200 + dot_0(_S194, make_float3 (1.89234936237335205f * z_6) * *_S184 + make_float3 (-1.09254848957061768f * x_9) * *_S185 + make_float3 (-1.09254848957061768f * y_8) * *_S183);
    float3  * _S206 = v_coeffs_6 + int(8);
    *_S206 = *_S206 + make_float3 (pSH9_0) * _S194;
    float3  * _S207 = v_coeffs_6 + int(9);
    *_S207 = *_S207 + make_float3 (pSH10_0) * _S194;
    float3  * _S208 = v_coeffs_6 + int(10);
    *_S208 = *_S208 + make_float3 (pSH11_0) * _S194;
    float3  * _S209 = v_coeffs_6 + int(11);
    *_S209 = *_S209 + make_float3 (pSH12_0) * _S194;
    float3  * _S210 = v_coeffs_6 + int(12);
    *_S210 = *_S210 + make_float3 (pSH13_0) * _S194;
    float3  * _S211 = v_coeffs_6 + int(13);
    *_S211 = *_S211 + make_float3 (pSH14_0) * _S194;
    float3  * _S212 = v_coeffs_6 + int(14);
    *_S212 = *_S212 + make_float3 (pSH15_0) * _S194;
    float fTmp0C_z_0 = -4.57045793533325195f * z_6;
    float _S213 = x_9 * _S181;
    float _S214 = y_8 * _S181;
    float pSH14_x_0 = fTmp1B_1 * _S181;
    float3  dir_n_4 = make_float3 (x_9, y_8, z_6);
    float3  v_dir_n_4 = make_float3 (v_x_0 + dot_0(_S194, make_float3 (-0.59004360437393188f * (fS1_1 + x_9 * fS1_x_0 + _S214)) * *_S187 + make_float3 (-0.59004360437393188f * (fC1_1 + _S213 - y_8 * fS1_x_0)) * *_S193 + make_float3 (fTmp1B_1 * fS1_x_0) * *_S188 + make_float3 (pSH14_x_0) * *_S192 + make_float3 (fTmp0C_1) * *_S191), v_y_0 + dot_0(_S194, make_float3 (-0.59004360437393188f * (_S213 + fC1_1 + y_8 * fC1_y_0)) * *_S187 + make_float3 (-0.59004360437393188f * (x_9 * fC1_y_0 - fS1_1 - _S214)) * *_S193 + make_float3 (pSH14_x_0) * *_S188 + make_float3 (fTmp1B_1 * fC1_y_0) * *_S192 + make_float3 (fTmp0C_1) * *_S189), v_z_0 + dot_0(_S194, make_float3 (5.59764480590820312f * z2_1 - 1.11952900886535645f) * *_S190 + make_float3 (fTmp0C_z_0 * x_9) * *_S191 + make_float3 (fTmp0C_z_0 * y_8) * *_S189 + make_float3 (1.44530570507049561f * fC1_1) * *_S192 + make_float3 (1.44530570507049561f * fS1_1) * *_S188));
    float3  _S215 = (v_dir_n_4 - make_float3 (dot_0(v_dir_n_4, dir_n_4)) * dir_n_4) * make_float3 (inv_norm_7);
    Matrix<float, 3, 3>  _S216 = makeMatrix<float, 3, 3> (0.0f);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S217;
    (&_S217)->primal_0 = _S173;
    (&_S217)->differential_0 = _S216;
    float3  _S218 = make_float3 (0.0f);
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S219;
    (&_S219)->primal_0 = t_10;
    (&_S219)->differential_0 = _S218;
    s_bwd_prop_mul_0(&_S217, &_S219, _S215);
    Matrix<float, 3, 3>  _S220 = transpose_0(_S217.differential_0);
    *v_mean_6 = *v_mean_6 + _S215;
    *v_R_6 = *v_R_6 + _S220;
    *v_t_6 = *v_t_6 + _S219.differential_0;
    return;
}

inline __device__ void sh3_to_color_vjp_atomic(float3  mean_11, Matrix<float, 3, 3>  R_11, float3  t_11, float3  coeff_dc_11, float3  * coeffs_11, float3  v_colors_7, float3  * v_coeff_dc_7, float3  * v_coeffs_7, float3  * v_mean_7, Matrix<float, 3, 3>  * v_R_7, float3  * v_t_7)
{
    Matrix<float, 3, 3>  _S221 = transpose_0(R_11);
    float3  _S222 = mean_11 + mul_0(_S221, t_11);
    float _S223 = _S222.x;
    float _S224 = _S222.y;
    float _S225 = _S222.z;
    float inv_norm_8 = (F32_rsqrt((_S223 * _S223 + _S224 * _S224 + _S225 * _S225)));
    float x_10 = _S223 * inv_norm_8;
    float y_9 = _S224 * inv_norm_8;
    float z_7 = _S225 * inv_norm_8;
    float3  * _S226 = coeffs_11 + int(0);
    float3  * _S227 = coeffs_11 + int(1);
    float3  * _S228 = coeffs_11 + int(2);
    float z2_2 = z_7 * z_7;
    float fTmp0B_5 = -1.09254848957061768f * z_7;
    float fC1_2 = x_10 * x_10 - y_9 * y_9;
    float _S229 = 2.0f * x_10;
    float fS1_2 = _S229 * y_9;
    float pSH6_3 = 0.94617468118667603f * z2_2 - 0.31539157032966614f;
    float pSH7_3 = fTmp0B_5 * x_10;
    float pSH5_3 = fTmp0B_5 * y_9;
    float pSH8_3 = 0.54627424478530884f * fC1_2;
    float pSH4_3 = 0.54627424478530884f * fS1_2;
    float3  * _S230 = coeffs_11 + int(3);
    float3  * _S231 = coeffs_11 + int(4);
    float3  * _S232 = coeffs_11 + int(5);
    float3  * _S233 = coeffs_11 + int(6);
    float3  * _S234 = coeffs_11 + int(7);
    float fTmp0C_2 = -2.28522896766662598f * z2_2 + 0.4570457935333252f;
    float fTmp1B_2 = 1.44530570507049561f * z_7;
    float pSH12_1 = z_7 * (1.86588168144226074f * z2_2 - 1.11952900886535645f);
    float pSH13_1 = fTmp0C_2 * x_10;
    float pSH11_1 = fTmp0C_2 * y_9;
    float pSH14_1 = fTmp1B_2 * fC1_2;
    float pSH10_1 = fTmp1B_2 * fS1_2;
    float pSH15_1 = -0.59004360437393188f * (x_10 * fC1_2 - y_9 * fS1_2);
    float pSH9_1 = -0.59004360437393188f * (x_10 * fS1_2 + y_9 * fC1_2);
    float3  * _S235 = coeffs_11 + int(8);
    float3  * _S236 = coeffs_11 + int(9);
    float3  * _S237 = coeffs_11 + int(10);
    float3  * _S238 = coeffs_11 + int(11);
    float3  * _S239 = coeffs_11 + int(12);
    float3  * _S240 = coeffs_11 + int(13);
    float3  * _S241 = coeffs_11 + int(14);
    float3  colors_7 = make_float3 (0.282094806432724f) * coeff_dc_11 + make_float3 (0.48860251903533936f) * (make_float3 (- y_9) * *_S226 + make_float3 (z_7) * *_S227 - make_float3 (x_10) * *_S228) + (make_float3 (pSH4_3) * *_S230 + make_float3 (pSH5_3) * *_S231 + make_float3 (pSH6_3) * *_S232 + make_float3 (pSH7_3) * *_S233 + make_float3 (pSH8_3) * *_S234) + (make_float3 (pSH9_1) * *_S235 + make_float3 (pSH10_1) * *_S236 + make_float3 (pSH11_1) * *_S237 + make_float3 (pSH12_1) * *_S238 + make_float3 (pSH13_1) * *_S239 + make_float3 (pSH14_1) * *_S240 + make_float3 (pSH15_1) * *_S241);
    float3  _S242 = v_colors_7 * make_float3 (float((colors_7.x) >= -0.5f), float((colors_7.y) >= -0.5f), float((colors_7.z) >= -0.5f));
    *v_coeff_dc_7 = *v_coeff_dc_7 + make_float3 (0.282094806432724f) * _S242;
    float3  temp_11 = make_float3 (-0.48860251903533936f * y_9) * _S242;
    float _S243 = dot_0(temp_11, temp_11);
    bool _S244;
    if((F32_isfinite((_S243))))
    {
        _S244 = _S243 != 0.0f;
    }
    else
    {
        _S244 = false;
    }
    if(_S244)
    {
        float3  * _S245 = v_coeffs_7 + int(0);
        float _S246 = atomicAdd(&(_S245->x), temp_11.x);
        float _S247 = atomicAdd(&(_S245->y), temp_11.y);
        float _S248 = atomicAdd(&(_S245->z), temp_11.z);
    }
    float3  temp_12 = make_float3 (0.48860251903533936f * z_7) * _S242;
    float _S249 = dot_0(temp_12, temp_12);
    if((F32_isfinite((_S249))))
    {
        _S244 = _S249 != 0.0f;
    }
    else
    {
        _S244 = false;
    }
    if(_S244)
    {
        float3  * _S250 = v_coeffs_7 + int(1);
        float _S251 = atomicAdd(&(_S250->x), temp_12.x);
        float _S252 = atomicAdd(&(_S250->y), temp_12.y);
        float _S253 = atomicAdd(&(_S250->z), temp_12.z);
    }
    float3  temp_13 = make_float3 (-0.48860251903533936f * x_10) * _S242;
    float _S254 = dot_0(temp_13, temp_13);
    if((F32_isfinite((_S254))))
    {
        _S244 = _S254 != 0.0f;
    }
    else
    {
        _S244 = false;
    }
    if(_S244)
    {
        float3  * _S255 = v_coeffs_7 + int(2);
        float _S256 = atomicAdd(&(_S255->x), temp_13.x);
        float _S257 = atomicAdd(&(_S255->y), temp_13.y);
        float _S258 = atomicAdd(&(_S255->z), temp_13.z);
    }
    float _S259 = -0.48860251903533936f * dot_0(*_S228, _S242);
    float _S260 = -0.48860251903533936f * dot_0(*_S226, _S242);
    float _S261 = 0.48860251903533936f * dot_0(*_S227, _S242);
    float3  temp_14 = make_float3 (pSH4_3) * _S242;
    float _S262 = dot_0(temp_14, temp_14);
    if((F32_isfinite((_S262))))
    {
        _S244 = _S262 != 0.0f;
    }
    else
    {
        _S244 = false;
    }
    if(_S244)
    {
        float3  * _S263 = v_coeffs_7 + int(3);
        float _S264 = atomicAdd(&(_S263->x), temp_14.x);
        float _S265 = atomicAdd(&(_S263->y), temp_14.y);
        float _S266 = atomicAdd(&(_S263->z), temp_14.z);
    }
    float3  temp_15 = make_float3 (pSH5_3) * _S242;
    float _S267 = dot_0(temp_15, temp_15);
    if((F32_isfinite((_S267))))
    {
        _S244 = _S267 != 0.0f;
    }
    else
    {
        _S244 = false;
    }
    if(_S244)
    {
        float3  * _S268 = v_coeffs_7 + int(4);
        float _S269 = atomicAdd(&(_S268->x), temp_15.x);
        float _S270 = atomicAdd(&(_S268->y), temp_15.y);
        float _S271 = atomicAdd(&(_S268->z), temp_15.z);
    }
    float3  temp_16 = make_float3 (pSH6_3) * _S242;
    float _S272 = dot_0(temp_16, temp_16);
    if((F32_isfinite((_S272))))
    {
        _S244 = _S272 != 0.0f;
    }
    else
    {
        _S244 = false;
    }
    if(_S244)
    {
        float3  * _S273 = v_coeffs_7 + int(5);
        float _S274 = atomicAdd(&(_S273->x), temp_16.x);
        float _S275 = atomicAdd(&(_S273->y), temp_16.y);
        float _S276 = atomicAdd(&(_S273->z), temp_16.z);
    }
    float3  temp_17 = make_float3 (pSH7_3) * _S242;
    float _S277 = dot_0(temp_17, temp_17);
    if((F32_isfinite((_S277))))
    {
        _S244 = _S277 != 0.0f;
    }
    else
    {
        _S244 = false;
    }
    if(_S244)
    {
        float3  * _S278 = v_coeffs_7 + int(6);
        float _S279 = atomicAdd(&(_S278->x), temp_17.x);
        float _S280 = atomicAdd(&(_S278->y), temp_17.y);
        float _S281 = atomicAdd(&(_S278->z), temp_17.z);
    }
    float3  temp_18 = make_float3 (pSH8_3) * _S242;
    float _S282 = dot_0(temp_18, temp_18);
    if((F32_isfinite((_S282))))
    {
        _S244 = _S282 != 0.0f;
    }
    else
    {
        _S244 = false;
    }
    if(_S244)
    {
        float3  * _S283 = v_coeffs_7 + int(7);
        float _S284 = atomicAdd(&(_S283->x), temp_18.x);
        float _S285 = atomicAdd(&(_S283->y), temp_18.y);
        float _S286 = atomicAdd(&(_S283->z), temp_18.z);
    }
    float fC1_y_1 = -2.0f * y_9;
    float fS1_x_1 = 2.0f * y_9;
    float pSH8_x_3 = 0.54627424478530884f * _S229;
    float v_x_1 = _S259 + dot_0(_S242, make_float3 (0.54627424478530884f * fS1_x_1) * *_S230 + make_float3 (pSH8_x_3) * *_S234 + make_float3 (fTmp0B_5) * *_S233);
    float v_y_1 = _S260 + dot_0(_S242, make_float3 (pSH8_x_3) * *_S230 + make_float3 (0.54627424478530884f * fC1_y_1) * *_S234 + make_float3 (fTmp0B_5) * *_S231);
    float v_z_1 = _S261 + dot_0(_S242, make_float3 (1.89234936237335205f * z_7) * *_S232 + make_float3 (-1.09254848957061768f * x_10) * *_S233 + make_float3 (-1.09254848957061768f * y_9) * *_S231);
    float3  temp_19 = make_float3 (pSH9_1) * _S242;
    float _S287 = dot_0(temp_19, temp_19);
    if((F32_isfinite((_S287))))
    {
        _S244 = _S287 != 0.0f;
    }
    else
    {
        _S244 = false;
    }
    if(_S244)
    {
        float3  * _S288 = v_coeffs_7 + int(8);
        float _S289 = atomicAdd(&(_S288->x), temp_19.x);
        float _S290 = atomicAdd(&(_S288->y), temp_19.y);
        float _S291 = atomicAdd(&(_S288->z), temp_19.z);
    }
    float3  temp_20 = make_float3 (pSH10_1) * _S242;
    float _S292 = dot_0(temp_20, temp_20);
    if((F32_isfinite((_S292))))
    {
        _S244 = _S292 != 0.0f;
    }
    else
    {
        _S244 = false;
    }
    if(_S244)
    {
        float3  * _S293 = v_coeffs_7 + int(9);
        float _S294 = atomicAdd(&(_S293->x), temp_20.x);
        float _S295 = atomicAdd(&(_S293->y), temp_20.y);
        float _S296 = atomicAdd(&(_S293->z), temp_20.z);
    }
    float3  temp_21 = make_float3 (pSH11_1) * _S242;
    float _S297 = dot_0(temp_21, temp_21);
    if((F32_isfinite((_S297))))
    {
        _S244 = _S297 != 0.0f;
    }
    else
    {
        _S244 = false;
    }
    if(_S244)
    {
        float3  * _S298 = v_coeffs_7 + int(10);
        float _S299 = atomicAdd(&(_S298->x), temp_21.x);
        float _S300 = atomicAdd(&(_S298->y), temp_21.y);
        float _S301 = atomicAdd(&(_S298->z), temp_21.z);
    }
    float3  temp_22 = make_float3 (pSH12_1) * _S242;
    float _S302 = dot_0(temp_22, temp_22);
    if((F32_isfinite((_S302))))
    {
        _S244 = _S302 != 0.0f;
    }
    else
    {
        _S244 = false;
    }
    if(_S244)
    {
        float3  * _S303 = v_coeffs_7 + int(11);
        float _S304 = atomicAdd(&(_S303->x), temp_22.x);
        float _S305 = atomicAdd(&(_S303->y), temp_22.y);
        float _S306 = atomicAdd(&(_S303->z), temp_22.z);
    }
    float3  temp_23 = make_float3 (pSH13_1) * _S242;
    float _S307 = dot_0(temp_23, temp_23);
    if((F32_isfinite((_S307))))
    {
        _S244 = _S307 != 0.0f;
    }
    else
    {
        _S244 = false;
    }
    if(_S244)
    {
        float3  * _S308 = v_coeffs_7 + int(12);
        float _S309 = atomicAdd(&(_S308->x), temp_23.x);
        float _S310 = atomicAdd(&(_S308->y), temp_23.y);
        float _S311 = atomicAdd(&(_S308->z), temp_23.z);
    }
    float3  temp_24 = make_float3 (pSH14_1) * _S242;
    float _S312 = dot_0(temp_24, temp_24);
    if((F32_isfinite((_S312))))
    {
        _S244 = _S312 != 0.0f;
    }
    else
    {
        _S244 = false;
    }
    if(_S244)
    {
        float3  * _S313 = v_coeffs_7 + int(13);
        float _S314 = atomicAdd(&(_S313->x), temp_24.x);
        float _S315 = atomicAdd(&(_S313->y), temp_24.y);
        float _S316 = atomicAdd(&(_S313->z), temp_24.z);
    }
    float3  temp_25 = make_float3 (pSH15_1) * _S242;
    float _S317 = dot_0(temp_25, temp_25);
    if((F32_isfinite((_S317))))
    {
        _S244 = _S317 != 0.0f;
    }
    else
    {
        _S244 = false;
    }
    if(_S244)
    {
        float3  * _S318 = v_coeffs_7 + int(14);
        float _S319 = atomicAdd(&(_S318->x), temp_25.x);
        float _S320 = atomicAdd(&(_S318->y), temp_25.y);
        float _S321 = atomicAdd(&(_S318->z), temp_25.z);
    }
    float fTmp0C_z_1 = -4.57045793533325195f * z_7;
    float _S322 = x_10 * _S229;
    float _S323 = y_9 * _S229;
    float pSH14_x_1 = fTmp1B_2 * _S229;
    float3  dir_n_5 = make_float3 (x_10, y_9, z_7);
    float3  v_dir_n_5 = make_float3 (v_x_1 + dot_0(_S242, make_float3 (-0.59004360437393188f * (fS1_2 + x_10 * fS1_x_1 + _S323)) * *_S235 + make_float3 (-0.59004360437393188f * (fC1_2 + _S322 - y_9 * fS1_x_1)) * *_S241 + make_float3 (fTmp1B_2 * fS1_x_1) * *_S236 + make_float3 (pSH14_x_1) * *_S240 + make_float3 (fTmp0C_2) * *_S239), v_y_1 + dot_0(_S242, make_float3 (-0.59004360437393188f * (_S322 + fC1_2 + y_9 * fC1_y_1)) * *_S235 + make_float3 (-0.59004360437393188f * (x_10 * fC1_y_1 - fS1_2 - _S323)) * *_S241 + make_float3 (pSH14_x_1) * *_S236 + make_float3 (fTmp1B_2 * fC1_y_1) * *_S240 + make_float3 (fTmp0C_2) * *_S237), v_z_1 + dot_0(_S242, make_float3 (5.59764480590820312f * z2_2 - 1.11952900886535645f) * *_S238 + make_float3 (fTmp0C_z_1 * x_10) * *_S239 + make_float3 (fTmp0C_z_1 * y_9) * *_S237 + make_float3 (1.44530570507049561f * fC1_2) * *_S240 + make_float3 (1.44530570507049561f * fS1_2) * *_S236));
    float3  _S324 = (v_dir_n_5 - make_float3 (dot_0(v_dir_n_5, dir_n_5)) * dir_n_5) * make_float3 (inv_norm_8);
    Matrix<float, 3, 3>  _S325 = makeMatrix<float, 3, 3> (0.0f);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S326;
    (&_S326)->primal_0 = _S221;
    (&_S326)->differential_0 = _S325;
    float3  _S327 = make_float3 (0.0f);
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S328;
    (&_S328)->primal_0 = t_11;
    (&_S328)->differential_0 = _S327;
    s_bwd_prop_mul_0(&_S326, &_S328, _S324);
    Matrix<float, 3, 3>  _S329 = transpose_0(_S326.differential_0);
    *v_mean_7 = *v_mean_7 + _S324;
    *v_R_7 = *v_R_7 + _S329;
    *v_t_7 = *v_t_7 + _S328.differential_0;
    return;
}

inline __device__ float3  sh4_to_color(float3  mean_12, Matrix<float, 3, 3>  R_12, float3  t_12, float3  coeff_dc_12, float3  * coeffs_12)
{
    float3  _S330 = mean_12 + mul_0(transpose_0(R_12), t_12);
    float _S331 = _S330.x;
    float _S332 = _S330.y;
    float _S333 = _S330.z;
    float inv_norm_9 = (F32_rsqrt((_S331 * _S331 + _S332 * _S332 + _S333 * _S333)));
    float x_11 = _S331 * inv_norm_9;
    float y_10 = _S332 * inv_norm_9;
    float z_8 = _S333 * inv_norm_9;
    float z2_3 = z_8 * z_8;
    float fTmp0B_6 = -1.09254848957061768f * z_8;
    float fC1_3 = x_11 * x_11 - y_10 * y_10;
    float fS1_3 = 2.0f * x_11 * y_10;
    float pSH6_4 = 0.94617468118667603f * z2_3 - 0.31539157032966614f;
    float fTmp0C_3 = -2.28522896766662598f * z2_3 + 0.4570457935333252f;
    float fTmp1B_3 = 1.44530570507049561f * z_8;
    float fC2_0 = x_11 * fC1_3 - y_10 * fS1_3;
    float fS2_0 = x_11 * fS1_3 + y_10 * fC1_3;
    float pSH12_2 = z_8 * (1.86588168144226074f * z2_3 - 1.11952900886535645f);
    float fTmp0D_0 = z_8 * (-4.68332576751708984f * z2_3 + 2.00713968276977539f);
    float fTmp1C_0 = 3.31161141395568848f * z2_3 - 0.47308734059333801f;
    float fTmp2B_0 = -1.77013075351715088f * z_8;
    return max_0(make_float3 (0.282094806432724f) * coeff_dc_12 + make_float3 (0.48860251903533936f) * (make_float3 (- y_10) * *(coeffs_12 + int(0)) + make_float3 (z_8) * *(coeffs_12 + int(1)) - make_float3 (x_11) * *(coeffs_12 + int(2))) + (make_float3 (0.54627424478530884f * fS1_3) * *(coeffs_12 + int(3)) + make_float3 (fTmp0B_6 * y_10) * *(coeffs_12 + int(4)) + make_float3 (pSH6_4) * *(coeffs_12 + int(5)) + make_float3 (fTmp0B_6 * x_11) * *(coeffs_12 + int(6)) + make_float3 (0.54627424478530884f * fC1_3) * *(coeffs_12 + int(7))) + (make_float3 (-0.59004360437393188f * fS2_0) * *(coeffs_12 + int(8)) + make_float3 (fTmp1B_3 * fS1_3) * *(coeffs_12 + int(9)) + make_float3 (fTmp0C_3 * y_10) * *(coeffs_12 + int(10)) + make_float3 (pSH12_2) * *(coeffs_12 + int(11)) + make_float3 (fTmp0C_3 * x_11) * *(coeffs_12 + int(12)) + make_float3 (fTmp1B_3 * fC1_3) * *(coeffs_12 + int(13)) + make_float3 (-0.59004360437393188f * fC2_0) * *(coeffs_12 + int(14))) + (make_float3 (0.62583571672439575f * (x_11 * fS2_0 + y_10 * fC2_0)) * *(coeffs_12 + int(15)) + make_float3 (fTmp2B_0 * fS2_0) * *(coeffs_12 + int(16)) + make_float3 (fTmp1C_0 * fS1_3) * *(coeffs_12 + int(17)) + make_float3 (fTmp0D_0 * y_10) * *(coeffs_12 + int(18)) + make_float3 (1.9843134880065918f * z_8 * pSH12_2 - 1.00623059272766113f * pSH6_4) * *(coeffs_12 + int(19)) + make_float3 (fTmp0D_0 * x_11) * *(coeffs_12 + int(20)) + make_float3 (fTmp1C_0 * fC1_3) * *(coeffs_12 + int(21)) + make_float3 (fTmp2B_0 * fC2_0) * *(coeffs_12 + int(22)) + make_float3 (0.62583571672439575f * (x_11 * fC2_0 - y_10 * fS2_0)) * *(coeffs_12 + int(23))) + make_float3 (0.5f), make_float3 (0.0f));
}

inline __device__ void sh4_to_color_vjp_inplace(float3  mean_13, Matrix<float, 3, 3>  R_13, float3  t_13, float3  coeff_dc_13, float3  * coeffs_13, float3  v_colors_8, float3  * v_coeff_dc_8, float3  * v_coeffs_8, float3  * v_mean_8, Matrix<float, 3, 3>  * v_R_8, float3  * v_t_8)
{
    Matrix<float, 3, 3>  _S334 = transpose_0(R_13);
    float3  _S335 = mean_13 + mul_0(_S334, t_13);
    float _S336 = _S335.x;
    float _S337 = _S335.y;
    float _S338 = _S335.z;
    float inv_norm_10 = (F32_rsqrt((_S336 * _S336 + _S337 * _S337 + _S338 * _S338)));
    float x_12 = _S336 * inv_norm_10;
    float y_11 = _S337 * inv_norm_10;
    float z_9 = _S338 * inv_norm_10;
    float3  * _S339 = coeffs_13 + int(0);
    float3  * _S340 = coeffs_13 + int(1);
    float3  * _S341 = coeffs_13 + int(2);
    float z2_4 = z_9 * z_9;
    float fTmp0B_7 = -1.09254848957061768f * z_9;
    float fC1_4 = x_12 * x_12 - y_11 * y_11;
    float _S342 = 2.0f * x_12;
    float fS1_4 = _S342 * y_11;
    float pSH6_5 = 0.94617468118667603f * z2_4 - 0.31539157032966614f;
    float pSH7_4 = fTmp0B_7 * x_12;
    float pSH5_4 = fTmp0B_7 * y_11;
    float pSH8_4 = 0.54627424478530884f * fC1_4;
    float pSH4_4 = 0.54627424478530884f * fS1_4;
    float3  * _S343 = coeffs_13 + int(3);
    float3  * _S344 = coeffs_13 + int(4);
    float3  * _S345 = coeffs_13 + int(5);
    float3  * _S346 = coeffs_13 + int(6);
    float3  * _S347 = coeffs_13 + int(7);
    float fTmp0C_4 = -2.28522896766662598f * z2_4 + 0.4570457935333252f;
    float fTmp1B_4 = 1.44530570507049561f * z_9;
    float fC2_1 = x_12 * fC1_4 - y_11 * fS1_4;
    float fS2_1 = x_12 * fS1_4 + y_11 * fC1_4;
    float pSH12_3 = z_9 * (1.86588168144226074f * z2_4 - 1.11952900886535645f);
    float pSH13_2 = fTmp0C_4 * x_12;
    float pSH11_2 = fTmp0C_4 * y_11;
    float pSH14_2 = fTmp1B_4 * fC1_4;
    float pSH10_2 = fTmp1B_4 * fS1_4;
    float pSH15_2 = -0.59004360437393188f * fC2_1;
    float pSH9_2 = -0.59004360437393188f * fS2_1;
    float3  * _S348 = coeffs_13 + int(8);
    float3  * _S349 = coeffs_13 + int(9);
    float3  * _S350 = coeffs_13 + int(10);
    float3  * _S351 = coeffs_13 + int(11);
    float3  * _S352 = coeffs_13 + int(12);
    float3  * _S353 = coeffs_13 + int(13);
    float3  * _S354 = coeffs_13 + int(14);
    float fTmp0D_1 = z_9 * (-4.68332576751708984f * z2_4 + 2.00713968276977539f);
    float fTmp1C_1 = 3.31161141395568848f * z2_4 - 0.47308734059333801f;
    float fTmp2B_1 = -1.77013075351715088f * z_9;
    float _S355 = 1.9843134880065918f * z_9 * pSH12_3;
    float pSH21_0 = fTmp0D_1 * x_12;
    float pSH19_0 = fTmp0D_1 * y_11;
    float pSH22_0 = fTmp1C_1 * fC1_4;
    float pSH18_0 = fTmp1C_1 * fS1_4;
    float pSH23_0 = fTmp2B_1 * fC2_1;
    float pSH17_0 = fTmp2B_1 * fS2_1;
    float pSH24_0 = 0.62583571672439575f * (x_12 * fC2_1 - y_11 * fS2_1);
    float pSH16_0 = 0.62583571672439575f * (x_12 * fS2_1 + y_11 * fC2_1);
    float3  * _S356 = coeffs_13 + int(15);
    float3  * _S357 = coeffs_13 + int(16);
    float3  * _S358 = coeffs_13 + int(17);
    float3  * _S359 = coeffs_13 + int(18);
    float3  * _S360 = coeffs_13 + int(19);
    float3  * _S361 = coeffs_13 + int(20);
    float3  * _S362 = coeffs_13 + int(21);
    float3  * _S363 = coeffs_13 + int(22);
    float3  * _S364 = coeffs_13 + int(23);
    float3  colors_8 = make_float3 (0.282094806432724f) * coeff_dc_13 + make_float3 (0.48860251903533936f) * (make_float3 (- y_11) * *_S339 + make_float3 (z_9) * *_S340 - make_float3 (x_12) * *_S341) + (make_float3 (pSH4_4) * *_S343 + make_float3 (pSH5_4) * *_S344 + make_float3 (pSH6_5) * *_S345 + make_float3 (pSH7_4) * *_S346 + make_float3 (pSH8_4) * *_S347) + (make_float3 (pSH9_2) * *_S348 + make_float3 (pSH10_2) * *_S349 + make_float3 (pSH11_2) * *_S350 + make_float3 (pSH12_3) * *_S351 + make_float3 (pSH13_2) * *_S352 + make_float3 (pSH14_2) * *_S353 + make_float3 (pSH15_2) * *_S354) + (make_float3 (pSH16_0) * *_S356 + make_float3 (pSH17_0) * *_S357 + make_float3 (pSH18_0) * *_S358 + make_float3 (pSH19_0) * *_S359 + make_float3 (_S355 - 1.00623059272766113f * pSH6_5) * *_S360 + make_float3 (pSH21_0) * *_S361 + make_float3 (pSH22_0) * *_S362 + make_float3 (pSH23_0) * *_S363 + make_float3 (pSH24_0) * *_S364);
    float3  _S365 = v_colors_8 * make_float3 (float((colors_8.x) >= -0.5f), float((colors_8.y) >= -0.5f), float((colors_8.z) >= -0.5f));
    *v_coeff_dc_8 = *v_coeff_dc_8 + make_float3 (0.282094806432724f) * _S365;
    float3  * _S366 = v_coeffs_8 + int(0);
    *_S366 = *_S366 + make_float3 (-0.48860251903533936f * y_11) * _S365;
    float3  * _S367 = v_coeffs_8 + int(1);
    *_S367 = *_S367 + make_float3 (0.48860251903533936f * z_9) * _S365;
    float3  * _S368 = v_coeffs_8 + int(2);
    *_S368 = *_S368 + make_float3 (-0.48860251903533936f * x_12) * _S365;
    float _S369 = -0.48860251903533936f * dot_0(*_S341, _S365);
    float _S370 = -0.48860251903533936f * dot_0(*_S339, _S365);
    float _S371 = 0.48860251903533936f * dot_0(*_S340, _S365);
    float3  * _S372 = v_coeffs_8 + int(3);
    *_S372 = *_S372 + make_float3 (pSH4_4) * _S365;
    float3  * _S373 = v_coeffs_8 + int(4);
    *_S373 = *_S373 + make_float3 (pSH5_4) * _S365;
    float3  * _S374 = v_coeffs_8 + int(5);
    *_S374 = *_S374 + make_float3 (pSH6_5) * _S365;
    float3  * _S375 = v_coeffs_8 + int(6);
    *_S375 = *_S375 + make_float3 (pSH7_4) * _S365;
    float3  * _S376 = v_coeffs_8 + int(7);
    *_S376 = *_S376 + make_float3 (pSH8_4) * _S365;
    float fC1_y_2 = -2.0f * y_11;
    float fS1_x_2 = 2.0f * y_11;
    float pSH6_z_0 = 1.89234936237335205f * z_9;
    float pSH8_x_4 = 0.54627424478530884f * _S342;
    float v_x_2 = _S369 + dot_0(_S365, make_float3 (0.54627424478530884f * fS1_x_2) * *_S343 + make_float3 (pSH8_x_4) * *_S347 + make_float3 (fTmp0B_7) * *_S346);
    float v_y_2 = _S370 + dot_0(_S365, make_float3 (pSH8_x_4) * *_S343 + make_float3 (0.54627424478530884f * fC1_y_2) * *_S347 + make_float3 (fTmp0B_7) * *_S344);
    float v_z_2 = _S371 + dot_0(_S365, make_float3 (pSH6_z_0) * *_S345 + make_float3 (-1.09254848957061768f * x_12) * *_S346 + make_float3 (-1.09254848957061768f * y_11) * *_S344);
    float3  * _S377 = v_coeffs_8 + int(8);
    *_S377 = *_S377 + make_float3 (pSH9_2) * _S365;
    float3  * _S378 = v_coeffs_8 + int(9);
    *_S378 = *_S378 + make_float3 (pSH10_2) * _S365;
    float3  * _S379 = v_coeffs_8 + int(10);
    *_S379 = *_S379 + make_float3 (pSH11_2) * _S365;
    float3  * _S380 = v_coeffs_8 + int(11);
    *_S380 = *_S380 + make_float3 (pSH12_3) * _S365;
    float3  * _S381 = v_coeffs_8 + int(12);
    *_S381 = *_S381 + make_float3 (pSH13_2) * _S365;
    float3  * _S382 = v_coeffs_8 + int(13);
    *_S382 = *_S382 + make_float3 (pSH14_2) * _S365;
    float3  * _S383 = v_coeffs_8 + int(14);
    *_S383 = *_S383 + make_float3 (pSH15_2) * _S365;
    float fTmp0C_z_2 = -4.57045793533325195f * z_9;
    float _S384 = x_12 * _S342;
    float fC2_x_0 = fC1_4 + _S384 - y_11 * fS1_x_2;
    float _S385 = y_11 * _S342;
    float fC2_y_0 = x_12 * fC1_y_2 - fS1_4 - _S385;
    float fS2_x_0 = fS1_4 + x_12 * fS1_x_2 + _S385;
    float fS2_y_0 = _S384 + fC1_4 + y_11 * fC1_y_2;
    float pSH12_z_0 = 5.59764480590820312f * z2_4 - 1.11952900886535645f;
    float pSH14_x_2 = fTmp1B_4 * _S342;
    float v_x_3 = v_x_2 + dot_0(_S365, make_float3 (-0.59004360437393188f * fS2_x_0) * *_S348 + make_float3 (-0.59004360437393188f * fC2_x_0) * *_S354 + make_float3 (fTmp1B_4 * fS1_x_2) * *_S349 + make_float3 (pSH14_x_2) * *_S353 + make_float3 (fTmp0C_4) * *_S352);
    float v_y_3 = v_y_2 + dot_0(_S365, make_float3 (-0.59004360437393188f * fS2_y_0) * *_S348 + make_float3 (-0.59004360437393188f * fC2_y_0) * *_S354 + make_float3 (pSH14_x_2) * *_S349 + make_float3 (fTmp1B_4 * fC1_y_2) * *_S353 + make_float3 (fTmp0C_4) * *_S350);
    float v_z_3 = v_z_2 + dot_0(_S365, make_float3 (pSH12_z_0) * *_S351 + make_float3 (fTmp0C_z_2 * x_12) * *_S352 + make_float3 (fTmp0C_z_2 * y_11) * *_S350 + make_float3 (1.44530570507049561f * fC1_4) * *_S353 + make_float3 (1.44530570507049561f * fS1_4) * *_S349);
    float pSH20_0 = _S355 + -1.00623059272766113f * pSH6_5;
    float3  * _S386 = v_coeffs_8 + int(15);
    *_S386 = *_S386 + make_float3 (pSH16_0) * _S365;
    float3  * _S387 = v_coeffs_8 + int(16);
    *_S387 = *_S387 + make_float3 (pSH17_0) * _S365;
    float3  * _S388 = v_coeffs_8 + int(17);
    *_S388 = *_S388 + make_float3 (pSH18_0) * _S365;
    float3  * _S389 = v_coeffs_8 + int(18);
    *_S389 = *_S389 + make_float3 (pSH19_0) * _S365;
    float3  * _S390 = v_coeffs_8 + int(19);
    *_S390 = *_S390 + make_float3 (pSH20_0) * _S365;
    float3  * _S391 = v_coeffs_8 + int(20);
    *_S391 = *_S391 + make_float3 (pSH21_0) * _S365;
    float3  * _S392 = v_coeffs_8 + int(21);
    *_S392 = *_S392 + make_float3 (pSH22_0) * _S365;
    float3  * _S393 = v_coeffs_8 + int(22);
    *_S393 = *_S393 + make_float3 (pSH23_0) * _S365;
    float3  * _S394 = v_coeffs_8 + int(23);
    *_S394 = *_S394 + make_float3 (pSH24_0) * _S365;
    float fTmp0D_z_0 = -14.04997730255126953f * z2_4 + 2.00713968276977539f;
    float fTmp1C_z_0 = 6.62322282791137695f * z_9;
    float pSH22_x_0 = fTmp1C_1 * _S342;
    float3  dir_n_6 = make_float3 (x_12, y_11, z_9);
    float3  v_dir_n_6 = make_float3 (v_x_3 + dot_0(_S365, make_float3 (0.62583571672439575f * (fS2_1 + y_11 * fC2_x_0 + x_12 * fS2_x_0)) * *_S356 + make_float3 (0.62583571672439575f * (fC2_1 + x_12 * fC2_x_0 - y_11 * fS2_x_0)) * *_S364 + make_float3 (fTmp2B_1 * fS2_x_0) * *_S357 + make_float3 (fTmp2B_1 * fC2_x_0) * *_S363 + make_float3 (fTmp1C_1 * fS1_x_2) * *_S358 + make_float3 (pSH22_x_0) * *_S362 + make_float3 (fTmp0D_1) * *_S361), v_y_3 + dot_0(_S365, make_float3 (0.62583571672439575f * (x_12 * fS2_y_0 + fC2_1 + y_11 * fC2_y_0)) * *_S356 + make_float3 (0.62583571672439575f * (x_12 * fC2_y_0 - fS2_1 - y_11 * fS2_y_0)) * *_S364 + make_float3 (fTmp2B_1 * fS2_y_0) * *_S357 + make_float3 (fTmp2B_1 * fC2_y_0) * *_S363 + make_float3 (pSH22_x_0) * *_S358 + make_float3 (fTmp1C_1 * fC1_y_2) * *_S362 + make_float3 (fTmp0D_1) * *_S359), v_z_3 + dot_0(_S365, make_float3 (1.9843134880065918f * (pSH12_3 + z_9 * pSH12_z_0) + -1.00623059272766113f * pSH6_z_0) * *_S360 + make_float3 (fTmp0D_z_0 * x_12) * *_S361 + make_float3 (fTmp0D_z_0 * y_11) * *_S359 + make_float3 (fTmp1C_z_0 * fC1_4) * *_S362 + make_float3 (fTmp1C_z_0 * fS1_4) * *_S358 + make_float3 (-1.77013075351715088f * fC2_1) * *_S363 + make_float3 (-1.77013075351715088f * fS2_1) * *_S357));
    float3  _S395 = (v_dir_n_6 - make_float3 (dot_0(v_dir_n_6, dir_n_6)) * dir_n_6) * make_float3 (inv_norm_10);
    Matrix<float, 3, 3>  _S396 = makeMatrix<float, 3, 3> (0.0f);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S397;
    (&_S397)->primal_0 = _S334;
    (&_S397)->differential_0 = _S396;
    float3  _S398 = make_float3 (0.0f);
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S399;
    (&_S399)->primal_0 = t_13;
    (&_S399)->differential_0 = _S398;
    s_bwd_prop_mul_0(&_S397, &_S399, _S395);
    Matrix<float, 3, 3>  _S400 = transpose_0(_S397.differential_0);
    *v_mean_8 = *v_mean_8 + _S395;
    *v_R_8 = *v_R_8 + _S400;
    *v_t_8 = *v_t_8 + _S399.differential_0;
    return;
}

inline __device__ void sh4_to_color_vjp_atomic(float3  mean_14, Matrix<float, 3, 3>  R_14, float3  t_14, float3  coeff_dc_14, float3  * coeffs_14, float3  v_colors_9, float3  * v_coeff_dc_9, float3  * v_coeffs_9, float3  * v_mean_9, Matrix<float, 3, 3>  * v_R_9, float3  * v_t_9)
{
    Matrix<float, 3, 3>  _S401 = transpose_0(R_14);
    float3  _S402 = mean_14 + mul_0(_S401, t_14);
    float _S403 = _S402.x;
    float _S404 = _S402.y;
    float _S405 = _S402.z;
    float inv_norm_11 = (F32_rsqrt((_S403 * _S403 + _S404 * _S404 + _S405 * _S405)));
    float x_13 = _S403 * inv_norm_11;
    float y_12 = _S404 * inv_norm_11;
    float z_10 = _S405 * inv_norm_11;
    float3  * _S406 = coeffs_14 + int(0);
    float3  * _S407 = coeffs_14 + int(1);
    float3  * _S408 = coeffs_14 + int(2);
    float z2_5 = z_10 * z_10;
    float fTmp0B_8 = -1.09254848957061768f * z_10;
    float fC1_5 = x_13 * x_13 - y_12 * y_12;
    float _S409 = 2.0f * x_13;
    float fS1_5 = _S409 * y_12;
    float pSH6_6 = 0.94617468118667603f * z2_5 - 0.31539157032966614f;
    float pSH7_5 = fTmp0B_8 * x_13;
    float pSH5_5 = fTmp0B_8 * y_12;
    float pSH8_5 = 0.54627424478530884f * fC1_5;
    float pSH4_5 = 0.54627424478530884f * fS1_5;
    float3  * _S410 = coeffs_14 + int(3);
    float3  * _S411 = coeffs_14 + int(4);
    float3  * _S412 = coeffs_14 + int(5);
    float3  * _S413 = coeffs_14 + int(6);
    float3  * _S414 = coeffs_14 + int(7);
    float fTmp0C_5 = -2.28522896766662598f * z2_5 + 0.4570457935333252f;
    float fTmp1B_5 = 1.44530570507049561f * z_10;
    float fC2_2 = x_13 * fC1_5 - y_12 * fS1_5;
    float fS2_2 = x_13 * fS1_5 + y_12 * fC1_5;
    float pSH12_4 = z_10 * (1.86588168144226074f * z2_5 - 1.11952900886535645f);
    float pSH13_3 = fTmp0C_5 * x_13;
    float pSH11_3 = fTmp0C_5 * y_12;
    float pSH14_3 = fTmp1B_5 * fC1_5;
    float pSH10_3 = fTmp1B_5 * fS1_5;
    float pSH15_3 = -0.59004360437393188f * fC2_2;
    float pSH9_3 = -0.59004360437393188f * fS2_2;
    float3  * _S415 = coeffs_14 + int(8);
    float3  * _S416 = coeffs_14 + int(9);
    float3  * _S417 = coeffs_14 + int(10);
    float3  * _S418 = coeffs_14 + int(11);
    float3  * _S419 = coeffs_14 + int(12);
    float3  * _S420 = coeffs_14 + int(13);
    float3  * _S421 = coeffs_14 + int(14);
    float fTmp0D_2 = z_10 * (-4.68332576751708984f * z2_5 + 2.00713968276977539f);
    float fTmp1C_2 = 3.31161141395568848f * z2_5 - 0.47308734059333801f;
    float fTmp2B_2 = -1.77013075351715088f * z_10;
    float _S422 = 1.9843134880065918f * z_10 * pSH12_4;
    float pSH21_1 = fTmp0D_2 * x_13;
    float pSH19_1 = fTmp0D_2 * y_12;
    float pSH22_1 = fTmp1C_2 * fC1_5;
    float pSH18_1 = fTmp1C_2 * fS1_5;
    float pSH23_1 = fTmp2B_2 * fC2_2;
    float pSH17_1 = fTmp2B_2 * fS2_2;
    float pSH24_1 = 0.62583571672439575f * (x_13 * fC2_2 - y_12 * fS2_2);
    float pSH16_1 = 0.62583571672439575f * (x_13 * fS2_2 + y_12 * fC2_2);
    float3  * _S423 = coeffs_14 + int(15);
    float3  * _S424 = coeffs_14 + int(16);
    float3  * _S425 = coeffs_14 + int(17);
    float3  * _S426 = coeffs_14 + int(18);
    float3  * _S427 = coeffs_14 + int(19);
    float3  * _S428 = coeffs_14 + int(20);
    float3  * _S429 = coeffs_14 + int(21);
    float3  * _S430 = coeffs_14 + int(22);
    float3  * _S431 = coeffs_14 + int(23);
    float3  colors_9 = make_float3 (0.282094806432724f) * coeff_dc_14 + make_float3 (0.48860251903533936f) * (make_float3 (- y_12) * *_S406 + make_float3 (z_10) * *_S407 - make_float3 (x_13) * *_S408) + (make_float3 (pSH4_5) * *_S410 + make_float3 (pSH5_5) * *_S411 + make_float3 (pSH6_6) * *_S412 + make_float3 (pSH7_5) * *_S413 + make_float3 (pSH8_5) * *_S414) + (make_float3 (pSH9_3) * *_S415 + make_float3 (pSH10_3) * *_S416 + make_float3 (pSH11_3) * *_S417 + make_float3 (pSH12_4) * *_S418 + make_float3 (pSH13_3) * *_S419 + make_float3 (pSH14_3) * *_S420 + make_float3 (pSH15_3) * *_S421) + (make_float3 (pSH16_1) * *_S423 + make_float3 (pSH17_1) * *_S424 + make_float3 (pSH18_1) * *_S425 + make_float3 (pSH19_1) * *_S426 + make_float3 (_S422 - 1.00623059272766113f * pSH6_6) * *_S427 + make_float3 (pSH21_1) * *_S428 + make_float3 (pSH22_1) * *_S429 + make_float3 (pSH23_1) * *_S430 + make_float3 (pSH24_1) * *_S431);
    float3  _S432 = v_colors_9 * make_float3 (float((colors_9.x) >= -0.5f), float((colors_9.y) >= -0.5f), float((colors_9.z) >= -0.5f));
    *v_coeff_dc_9 = *v_coeff_dc_9 + make_float3 (0.282094806432724f) * _S432;
    float3  temp_26 = make_float3 (-0.48860251903533936f * y_12) * _S432;
    float _S433 = dot_0(temp_26, temp_26);
    bool _S434;
    if((F32_isfinite((_S433))))
    {
        _S434 = _S433 != 0.0f;
    }
    else
    {
        _S434 = false;
    }
    if(_S434)
    {
        float3  * _S435 = v_coeffs_9 + int(0);
        float _S436 = atomicAdd(&(_S435->x), temp_26.x);
        float _S437 = atomicAdd(&(_S435->y), temp_26.y);
        float _S438 = atomicAdd(&(_S435->z), temp_26.z);
    }
    float3  temp_27 = make_float3 (0.48860251903533936f * z_10) * _S432;
    float _S439 = dot_0(temp_27, temp_27);
    if((F32_isfinite((_S439))))
    {
        _S434 = _S439 != 0.0f;
    }
    else
    {
        _S434 = false;
    }
    if(_S434)
    {
        float3  * _S440 = v_coeffs_9 + int(1);
        float _S441 = atomicAdd(&(_S440->x), temp_27.x);
        float _S442 = atomicAdd(&(_S440->y), temp_27.y);
        float _S443 = atomicAdd(&(_S440->z), temp_27.z);
    }
    float3  temp_28 = make_float3 (-0.48860251903533936f * x_13) * _S432;
    float _S444 = dot_0(temp_28, temp_28);
    if((F32_isfinite((_S444))))
    {
        _S434 = _S444 != 0.0f;
    }
    else
    {
        _S434 = false;
    }
    if(_S434)
    {
        float3  * _S445 = v_coeffs_9 + int(2);
        float _S446 = atomicAdd(&(_S445->x), temp_28.x);
        float _S447 = atomicAdd(&(_S445->y), temp_28.y);
        float _S448 = atomicAdd(&(_S445->z), temp_28.z);
    }
    float _S449 = -0.48860251903533936f * dot_0(*_S408, _S432);
    float _S450 = -0.48860251903533936f * dot_0(*_S406, _S432);
    float _S451 = 0.48860251903533936f * dot_0(*_S407, _S432);
    float3  temp_29 = make_float3 (pSH4_5) * _S432;
    float _S452 = dot_0(temp_29, temp_29);
    if((F32_isfinite((_S452))))
    {
        _S434 = _S452 != 0.0f;
    }
    else
    {
        _S434 = false;
    }
    if(_S434)
    {
        float3  * _S453 = v_coeffs_9 + int(3);
        float _S454 = atomicAdd(&(_S453->x), temp_29.x);
        float _S455 = atomicAdd(&(_S453->y), temp_29.y);
        float _S456 = atomicAdd(&(_S453->z), temp_29.z);
    }
    float3  temp_30 = make_float3 (pSH5_5) * _S432;
    float _S457 = dot_0(temp_30, temp_30);
    if((F32_isfinite((_S457))))
    {
        _S434 = _S457 != 0.0f;
    }
    else
    {
        _S434 = false;
    }
    if(_S434)
    {
        float3  * _S458 = v_coeffs_9 + int(4);
        float _S459 = atomicAdd(&(_S458->x), temp_30.x);
        float _S460 = atomicAdd(&(_S458->y), temp_30.y);
        float _S461 = atomicAdd(&(_S458->z), temp_30.z);
    }
    float3  temp_31 = make_float3 (pSH6_6) * _S432;
    float _S462 = dot_0(temp_31, temp_31);
    if((F32_isfinite((_S462))))
    {
        _S434 = _S462 != 0.0f;
    }
    else
    {
        _S434 = false;
    }
    if(_S434)
    {
        float3  * _S463 = v_coeffs_9 + int(5);
        float _S464 = atomicAdd(&(_S463->x), temp_31.x);
        float _S465 = atomicAdd(&(_S463->y), temp_31.y);
        float _S466 = atomicAdd(&(_S463->z), temp_31.z);
    }
    float3  temp_32 = make_float3 (pSH7_5) * _S432;
    float _S467 = dot_0(temp_32, temp_32);
    if((F32_isfinite((_S467))))
    {
        _S434 = _S467 != 0.0f;
    }
    else
    {
        _S434 = false;
    }
    if(_S434)
    {
        float3  * _S468 = v_coeffs_9 + int(6);
        float _S469 = atomicAdd(&(_S468->x), temp_32.x);
        float _S470 = atomicAdd(&(_S468->y), temp_32.y);
        float _S471 = atomicAdd(&(_S468->z), temp_32.z);
    }
    float3  temp_33 = make_float3 (pSH8_5) * _S432;
    float _S472 = dot_0(temp_33, temp_33);
    if((F32_isfinite((_S472))))
    {
        _S434 = _S472 != 0.0f;
    }
    else
    {
        _S434 = false;
    }
    if(_S434)
    {
        float3  * _S473 = v_coeffs_9 + int(7);
        float _S474 = atomicAdd(&(_S473->x), temp_33.x);
        float _S475 = atomicAdd(&(_S473->y), temp_33.y);
        float _S476 = atomicAdd(&(_S473->z), temp_33.z);
    }
    float fC1_y_3 = -2.0f * y_12;
    float fS1_x_3 = 2.0f * y_12;
    float pSH6_z_1 = 1.89234936237335205f * z_10;
    float pSH8_x_5 = 0.54627424478530884f * _S409;
    float v_x_4 = _S449 + dot_0(_S432, make_float3 (0.54627424478530884f * fS1_x_3) * *_S410 + make_float3 (pSH8_x_5) * *_S414 + make_float3 (fTmp0B_8) * *_S413);
    float v_y_4 = _S450 + dot_0(_S432, make_float3 (pSH8_x_5) * *_S410 + make_float3 (0.54627424478530884f * fC1_y_3) * *_S414 + make_float3 (fTmp0B_8) * *_S411);
    float v_z_4 = _S451 + dot_0(_S432, make_float3 (pSH6_z_1) * *_S412 + make_float3 (-1.09254848957061768f * x_13) * *_S413 + make_float3 (-1.09254848957061768f * y_12) * *_S411);
    float3  temp_34 = make_float3 (pSH9_3) * _S432;
    float _S477 = dot_0(temp_34, temp_34);
    if((F32_isfinite((_S477))))
    {
        _S434 = _S477 != 0.0f;
    }
    else
    {
        _S434 = false;
    }
    if(_S434)
    {
        float3  * _S478 = v_coeffs_9 + int(8);
        float _S479 = atomicAdd(&(_S478->x), temp_34.x);
        float _S480 = atomicAdd(&(_S478->y), temp_34.y);
        float _S481 = atomicAdd(&(_S478->z), temp_34.z);
    }
    float3  temp_35 = make_float3 (pSH10_3) * _S432;
    float _S482 = dot_0(temp_35, temp_35);
    if((F32_isfinite((_S482))))
    {
        _S434 = _S482 != 0.0f;
    }
    else
    {
        _S434 = false;
    }
    if(_S434)
    {
        float3  * _S483 = v_coeffs_9 + int(9);
        float _S484 = atomicAdd(&(_S483->x), temp_35.x);
        float _S485 = atomicAdd(&(_S483->y), temp_35.y);
        float _S486 = atomicAdd(&(_S483->z), temp_35.z);
    }
    float3  temp_36 = make_float3 (pSH11_3) * _S432;
    float _S487 = dot_0(temp_36, temp_36);
    if((F32_isfinite((_S487))))
    {
        _S434 = _S487 != 0.0f;
    }
    else
    {
        _S434 = false;
    }
    if(_S434)
    {
        float3  * _S488 = v_coeffs_9 + int(10);
        float _S489 = atomicAdd(&(_S488->x), temp_36.x);
        float _S490 = atomicAdd(&(_S488->y), temp_36.y);
        float _S491 = atomicAdd(&(_S488->z), temp_36.z);
    }
    float3  temp_37 = make_float3 (pSH12_4) * _S432;
    float _S492 = dot_0(temp_37, temp_37);
    if((F32_isfinite((_S492))))
    {
        _S434 = _S492 != 0.0f;
    }
    else
    {
        _S434 = false;
    }
    if(_S434)
    {
        float3  * _S493 = v_coeffs_9 + int(11);
        float _S494 = atomicAdd(&(_S493->x), temp_37.x);
        float _S495 = atomicAdd(&(_S493->y), temp_37.y);
        float _S496 = atomicAdd(&(_S493->z), temp_37.z);
    }
    float3  temp_38 = make_float3 (pSH13_3) * _S432;
    float _S497 = dot_0(temp_38, temp_38);
    if((F32_isfinite((_S497))))
    {
        _S434 = _S497 != 0.0f;
    }
    else
    {
        _S434 = false;
    }
    if(_S434)
    {
        float3  * _S498 = v_coeffs_9 + int(12);
        float _S499 = atomicAdd(&(_S498->x), temp_38.x);
        float _S500 = atomicAdd(&(_S498->y), temp_38.y);
        float _S501 = atomicAdd(&(_S498->z), temp_38.z);
    }
    float3  temp_39 = make_float3 (pSH14_3) * _S432;
    float _S502 = dot_0(temp_39, temp_39);
    if((F32_isfinite((_S502))))
    {
        _S434 = _S502 != 0.0f;
    }
    else
    {
        _S434 = false;
    }
    if(_S434)
    {
        float3  * _S503 = v_coeffs_9 + int(13);
        float _S504 = atomicAdd(&(_S503->x), temp_39.x);
        float _S505 = atomicAdd(&(_S503->y), temp_39.y);
        float _S506 = atomicAdd(&(_S503->z), temp_39.z);
    }
    float3  temp_40 = make_float3 (pSH15_3) * _S432;
    float _S507 = dot_0(temp_40, temp_40);
    if((F32_isfinite((_S507))))
    {
        _S434 = _S507 != 0.0f;
    }
    else
    {
        _S434 = false;
    }
    if(_S434)
    {
        float3  * _S508 = v_coeffs_9 + int(14);
        float _S509 = atomicAdd(&(_S508->x), temp_40.x);
        float _S510 = atomicAdd(&(_S508->y), temp_40.y);
        float _S511 = atomicAdd(&(_S508->z), temp_40.z);
    }
    float fTmp0C_z_3 = -4.57045793533325195f * z_10;
    float _S512 = x_13 * _S409;
    float fC2_x_1 = fC1_5 + _S512 - y_12 * fS1_x_3;
    float _S513 = y_12 * _S409;
    float fC2_y_1 = x_13 * fC1_y_3 - fS1_5 - _S513;
    float fS2_x_1 = fS1_5 + x_13 * fS1_x_3 + _S513;
    float fS2_y_1 = _S512 + fC1_5 + y_12 * fC1_y_3;
    float pSH12_z_1 = 5.59764480590820312f * z2_5 - 1.11952900886535645f;
    float pSH14_x_3 = fTmp1B_5 * _S409;
    float v_x_5 = v_x_4 + dot_0(_S432, make_float3 (-0.59004360437393188f * fS2_x_1) * *_S415 + make_float3 (-0.59004360437393188f * fC2_x_1) * *_S421 + make_float3 (fTmp1B_5 * fS1_x_3) * *_S416 + make_float3 (pSH14_x_3) * *_S420 + make_float3 (fTmp0C_5) * *_S419);
    float v_y_5 = v_y_4 + dot_0(_S432, make_float3 (-0.59004360437393188f * fS2_y_1) * *_S415 + make_float3 (-0.59004360437393188f * fC2_y_1) * *_S421 + make_float3 (pSH14_x_3) * *_S416 + make_float3 (fTmp1B_5 * fC1_y_3) * *_S420 + make_float3 (fTmp0C_5) * *_S417);
    float v_z_5 = v_z_4 + dot_0(_S432, make_float3 (pSH12_z_1) * *_S418 + make_float3 (fTmp0C_z_3 * x_13) * *_S419 + make_float3 (fTmp0C_z_3 * y_12) * *_S417 + make_float3 (1.44530570507049561f * fC1_5) * *_S420 + make_float3 (1.44530570507049561f * fS1_5) * *_S416);
    float pSH20_1 = _S422 + -1.00623059272766113f * pSH6_6;
    float3  temp_41 = make_float3 (pSH16_1) * _S432;
    float _S514 = dot_0(temp_41, temp_41);
    if((F32_isfinite((_S514))))
    {
        _S434 = _S514 != 0.0f;
    }
    else
    {
        _S434 = false;
    }
    if(_S434)
    {
        float3  * _S515 = v_coeffs_9 + int(15);
        float _S516 = atomicAdd(&(_S515->x), temp_41.x);
        float _S517 = atomicAdd(&(_S515->y), temp_41.y);
        float _S518 = atomicAdd(&(_S515->z), temp_41.z);
    }
    float3  temp_42 = make_float3 (pSH17_1) * _S432;
    float _S519 = dot_0(temp_42, temp_42);
    if((F32_isfinite((_S519))))
    {
        _S434 = _S519 != 0.0f;
    }
    else
    {
        _S434 = false;
    }
    if(_S434)
    {
        float3  * _S520 = v_coeffs_9 + int(16);
        float _S521 = atomicAdd(&(_S520->x), temp_42.x);
        float _S522 = atomicAdd(&(_S520->y), temp_42.y);
        float _S523 = atomicAdd(&(_S520->z), temp_42.z);
    }
    float3  temp_43 = make_float3 (pSH18_1) * _S432;
    float _S524 = dot_0(temp_43, temp_43);
    if((F32_isfinite((_S524))))
    {
        _S434 = _S524 != 0.0f;
    }
    else
    {
        _S434 = false;
    }
    if(_S434)
    {
        float3  * _S525 = v_coeffs_9 + int(17);
        float _S526 = atomicAdd(&(_S525->x), temp_43.x);
        float _S527 = atomicAdd(&(_S525->y), temp_43.y);
        float _S528 = atomicAdd(&(_S525->z), temp_43.z);
    }
    float3  temp_44 = make_float3 (pSH19_1) * _S432;
    float _S529 = dot_0(temp_44, temp_44);
    if((F32_isfinite((_S529))))
    {
        _S434 = _S529 != 0.0f;
    }
    else
    {
        _S434 = false;
    }
    if(_S434)
    {
        float3  * _S530 = v_coeffs_9 + int(18);
        float _S531 = atomicAdd(&(_S530->x), temp_44.x);
        float _S532 = atomicAdd(&(_S530->y), temp_44.y);
        float _S533 = atomicAdd(&(_S530->z), temp_44.z);
    }
    float3  temp_45 = make_float3 (pSH20_1) * _S432;
    float _S534 = dot_0(temp_45, temp_45);
    if((F32_isfinite((_S534))))
    {
        _S434 = _S534 != 0.0f;
    }
    else
    {
        _S434 = false;
    }
    if(_S434)
    {
        float3  * _S535 = v_coeffs_9 + int(19);
        float _S536 = atomicAdd(&(_S535->x), temp_45.x);
        float _S537 = atomicAdd(&(_S535->y), temp_45.y);
        float _S538 = atomicAdd(&(_S535->z), temp_45.z);
    }
    float3  temp_46 = make_float3 (pSH21_1) * _S432;
    float _S539 = dot_0(temp_46, temp_46);
    if((F32_isfinite((_S539))))
    {
        _S434 = _S539 != 0.0f;
    }
    else
    {
        _S434 = false;
    }
    if(_S434)
    {
        float3  * _S540 = v_coeffs_9 + int(20);
        float _S541 = atomicAdd(&(_S540->x), temp_46.x);
        float _S542 = atomicAdd(&(_S540->y), temp_46.y);
        float _S543 = atomicAdd(&(_S540->z), temp_46.z);
    }
    float3  temp_47 = make_float3 (pSH22_1) * _S432;
    float _S544 = dot_0(temp_47, temp_47);
    if((F32_isfinite((_S544))))
    {
        _S434 = _S544 != 0.0f;
    }
    else
    {
        _S434 = false;
    }
    if(_S434)
    {
        float3  * _S545 = v_coeffs_9 + int(21);
        float _S546 = atomicAdd(&(_S545->x), temp_47.x);
        float _S547 = atomicAdd(&(_S545->y), temp_47.y);
        float _S548 = atomicAdd(&(_S545->z), temp_47.z);
    }
    float3  temp_48 = make_float3 (pSH23_1) * _S432;
    float _S549 = dot_0(temp_48, temp_48);
    if((F32_isfinite((_S549))))
    {
        _S434 = _S549 != 0.0f;
    }
    else
    {
        _S434 = false;
    }
    if(_S434)
    {
        float3  * _S550 = v_coeffs_9 + int(22);
        float _S551 = atomicAdd(&(_S550->x), temp_48.x);
        float _S552 = atomicAdd(&(_S550->y), temp_48.y);
        float _S553 = atomicAdd(&(_S550->z), temp_48.z);
    }
    float3  temp_49 = make_float3 (pSH24_1) * _S432;
    float _S554 = dot_0(temp_49, temp_49);
    if((F32_isfinite((_S554))))
    {
        _S434 = _S554 != 0.0f;
    }
    else
    {
        _S434 = false;
    }
    if(_S434)
    {
        float3  * _S555 = v_coeffs_9 + int(23);
        float _S556 = atomicAdd(&(_S555->x), temp_49.x);
        float _S557 = atomicAdd(&(_S555->y), temp_49.y);
        float _S558 = atomicAdd(&(_S555->z), temp_49.z);
    }
    float fTmp0D_z_1 = -14.04997730255126953f * z2_5 + 2.00713968276977539f;
    float fTmp1C_z_1 = 6.62322282791137695f * z_10;
    float pSH22_x_1 = fTmp1C_2 * _S409;
    float3  dir_n_7 = make_float3 (x_13, y_12, z_10);
    float3  v_dir_n_7 = make_float3 (v_x_5 + dot_0(_S432, make_float3 (0.62583571672439575f * (fS2_2 + y_12 * fC2_x_1 + x_13 * fS2_x_1)) * *_S423 + make_float3 (0.62583571672439575f * (fC2_2 + x_13 * fC2_x_1 - y_12 * fS2_x_1)) * *_S431 + make_float3 (fTmp2B_2 * fS2_x_1) * *_S424 + make_float3 (fTmp2B_2 * fC2_x_1) * *_S430 + make_float3 (fTmp1C_2 * fS1_x_3) * *_S425 + make_float3 (pSH22_x_1) * *_S429 + make_float3 (fTmp0D_2) * *_S428), v_y_5 + dot_0(_S432, make_float3 (0.62583571672439575f * (x_13 * fS2_y_1 + fC2_2 + y_12 * fC2_y_1)) * *_S423 + make_float3 (0.62583571672439575f * (x_13 * fC2_y_1 - fS2_2 - y_12 * fS2_y_1)) * *_S431 + make_float3 (fTmp2B_2 * fS2_y_1) * *_S424 + make_float3 (fTmp2B_2 * fC2_y_1) * *_S430 + make_float3 (pSH22_x_1) * *_S425 + make_float3 (fTmp1C_2 * fC1_y_3) * *_S429 + make_float3 (fTmp0D_2) * *_S426), v_z_5 + dot_0(_S432, make_float3 (1.9843134880065918f * (pSH12_4 + z_10 * pSH12_z_1) + -1.00623059272766113f * pSH6_z_1) * *_S427 + make_float3 (fTmp0D_z_1 * x_13) * *_S428 + make_float3 (fTmp0D_z_1 * y_12) * *_S426 + make_float3 (fTmp1C_z_1 * fC1_5) * *_S429 + make_float3 (fTmp1C_z_1 * fS1_5) * *_S425 + make_float3 (-1.77013075351715088f * fC2_2) * *_S430 + make_float3 (-1.77013075351715088f * fS2_2) * *_S424));
    float3  _S559 = (v_dir_n_7 - make_float3 (dot_0(v_dir_n_7, dir_n_7)) * dir_n_7) * make_float3 (inv_norm_11);
    Matrix<float, 3, 3>  _S560 = makeMatrix<float, 3, 3> (0.0f);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S561;
    (&_S561)->primal_0 = _S401;
    (&_S561)->differential_0 = _S560;
    float3  _S562 = make_float3 (0.0f);
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S563;
    (&_S563)->primal_0 = t_14;
    (&_S563)->differential_0 = _S562;
    s_bwd_prop_mul_0(&_S561, &_S563, _S559);
    Matrix<float, 3, 3>  _S564 = transpose_0(_S561.differential_0);
    *v_mean_9 = *v_mean_9 + _S559;
    *v_R_9 = *v_R_9 + _S564;
    *v_t_9 = *v_t_9 + _S563.differential_0;
    return;
}

inline __device__ float3  sh0_to_color(float3  mean_15, Matrix<float, 3, 3>  R_15, float3  t_15, float3  coeff_dc_15, float * coeffs_15)
{
    return max_0(make_float3 (0.282094806432724f * coeff_dc_15.x, 0.282094806432724f * coeff_dc_15.y, 0.282094806432724f * coeff_dc_15.z) + make_float3 (0.5f), make_float3 (0.0f));
}

inline __device__ void sh0_to_color_vjp_inplace(float3  mean_16, Matrix<float, 3, 3>  R_16, float3  t_16, float3  coeff_dc_16, float * coeffs_16, float3  v_colors_10, float3  * v_coeff_dc_10, float * v_coeffs_10, float3  * v_mean_10, Matrix<float, 3, 3>  * v_R_10, float3  * v_t_10)
{
    float3  _S565 = v_colors_10 * make_float3 (float((0.282094806432724f * coeff_dc_16.x) >= -0.5f), float((0.282094806432724f * coeff_dc_16.y) >= -0.5f), float((0.282094806432724f * coeff_dc_16.z) >= -0.5f));
    float3  v_viewdir_2 = make_float3 (0.0f);
    *&(v_coeff_dc_10->x) = *&(v_coeff_dc_10->x) + 0.282094806432724f * _S565.x;
    *&(v_coeff_dc_10->y) = *&(v_coeff_dc_10->y) + 0.282094806432724f * _S565.y;
    *&(v_coeff_dc_10->z) = *&(v_coeff_dc_10->z) + 0.282094806432724f * _S565.z;
    Matrix<float, 3, 3>  _S566 = makeMatrix<float, 3, 3> (0.0f);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S567;
    (&_S567)->primal_0 = transpose_0(R_16);
    (&_S567)->differential_0 = _S566;
    float3  _S568 = make_float3 (0.0f);
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S569;
    (&_S569)->primal_0 = t_16;
    (&_S569)->differential_0 = _S568;
    s_bwd_prop_mul_0(&_S567, &_S569, v_viewdir_2);
    *v_R_10 = *v_R_10 + transpose_0(_S567.differential_0);
    *v_t_10 = *v_t_10 + _S569.differential_0;
    return;
}

inline __device__ void sh0_to_color_vjp_atomic(float3  mean_17, Matrix<float, 3, 3>  R_17, float3  t_17, float3  coeff_dc_17, float * coeffs_17, float3  v_colors_11, float3  * v_coeff_dc_11, float * v_coeffs_11, float3  * v_mean_11, Matrix<float, 3, 3>  * v_R_11, float3  * v_t_11)
{
    float3  _S570 = v_colors_11 * make_float3 (float((0.282094806432724f * coeff_dc_17.x) >= -0.5f), float((0.282094806432724f * coeff_dc_17.y) >= -0.5f), float((0.282094806432724f * coeff_dc_17.z) >= -0.5f));
    float3  v_viewdir_3 = make_float3 (0.0f);
    *&(v_coeff_dc_11->x) = *&(v_coeff_dc_11->x) + 0.282094806432724f * _S570.x;
    *&(v_coeff_dc_11->y) = *&(v_coeff_dc_11->y) + 0.282094806432724f * _S570.y;
    *&(v_coeff_dc_11->z) = *&(v_coeff_dc_11->z) + 0.282094806432724f * _S570.z;
    Matrix<float, 3, 3>  _S571 = makeMatrix<float, 3, 3> (0.0f);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S572;
    (&_S572)->primal_0 = transpose_0(R_17);
    (&_S572)->differential_0 = _S571;
    float3  _S573 = make_float3 (0.0f);
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S574;
    (&_S574)->primal_0 = t_17;
    (&_S574)->differential_0 = _S573;
    s_bwd_prop_mul_0(&_S572, &_S574, v_viewdir_3);
    *v_R_11 = *v_R_11 + transpose_0(_S572.differential_0);
    *v_t_11 = *v_t_11 + _S574.differential_0;
    return;
}

inline __device__ float3  sh1_to_color(float3  mean_18, Matrix<float, 3, 3>  R_18, float3  t_18, float3  coeff_dc_18, float * coeffs_18)
{
    float3  _S575 = mean_18 + mul_0(transpose_0(R_18), t_18);
    float _S576 = _S575.x;
    float _S577 = _S575.y;
    float _S578 = _S575.z;
    float inv_norm_12 = (F32_rsqrt((_S576 * _S576 + _S577 * _S577 + _S578 * _S578)));
    float x_14 = _S576 * inv_norm_12;
    float z_11 = _S578 * inv_norm_12;
    float _S579 = - (_S577 * inv_norm_12);
    return max_0(make_float3 (0.282094806432724f * coeff_dc_18.x + 0.48860251903533936f * (_S579 * *(coeffs_18 + int(0)) + z_11 * *(coeffs_18 + int(3)) - x_14 * *(coeffs_18 + int(6))), 0.282094806432724f * coeff_dc_18.y + 0.48860251903533936f * (_S579 * *(coeffs_18 + int(1)) + z_11 * *(coeffs_18 + int(4)) - x_14 * *(coeffs_18 + int(7))), 0.282094806432724f * coeff_dc_18.z + 0.48860251903533936f * (_S579 * *(coeffs_18 + int(2)) + z_11 * *(coeffs_18 + int(5)) - x_14 * *(coeffs_18 + int(8)))) + make_float3 (0.5f), make_float3 (0.0f));
}

inline __device__ void sh1_to_color_vjp_inplace(float3  mean_19, Matrix<float, 3, 3>  R_19, float3  t_19, float3  coeff_dc_19, float * coeffs_19, float3  v_colors_12, float3  * v_coeff_dc_12, float * v_coeffs_12, float3  * v_mean_12, Matrix<float, 3, 3>  * v_R_12, float3  * v_t_12)
{
    Matrix<float, 3, 3>  _S580 = transpose_0(R_19);
    float3  _S581 = mean_19 + mul_0(_S580, t_19);
    float _S582 = _S581.x;
    float _S583 = _S581.y;
    float _S584 = _S581.z;
    float inv_norm_13 = (F32_rsqrt((_S582 * _S582 + _S583 * _S583 + _S584 * _S584)));
    float x_15 = _S582 * inv_norm_13;
    float y_13 = _S583 * inv_norm_13;
    float z_12 = _S584 * inv_norm_13;
    float _S585 = - y_13;
    float * _S586 = coeffs_19 + int(0);
    float * _S587 = coeffs_19 + int(3);
    float * _S588 = coeffs_19 + int(6);
    float * _S589 = coeffs_19 + int(1);
    float * _S590 = coeffs_19 + int(4);
    float * _S591 = coeffs_19 + int(7);
    float * _S592 = coeffs_19 + int(2);
    float * _S593 = coeffs_19 + int(5);
    float * _S594 = coeffs_19 + int(8);
    float3  _S595 = v_colors_12 * make_float3 (float((0.282094806432724f * coeff_dc_19.x + 0.48860251903533936f * (_S585 * *_S586 + z_12 * *_S587 - x_15 * *_S588)) >= -0.5f), float((0.282094806432724f * coeff_dc_19.y + 0.48860251903533936f * (_S585 * *_S589 + z_12 * *_S590 - x_15 * *_S591)) >= -0.5f), float((0.282094806432724f * coeff_dc_19.z + 0.48860251903533936f * (_S585 * *_S592 + z_12 * *_S593 - x_15 * *_S594)) >= -0.5f));
    float _S596 = _S595.x;
    *&(v_coeff_dc_12->x) = *&(v_coeff_dc_12->x) + 0.282094806432724f * _S596;
    float * _S597 = v_coeffs_12 + int(0);
    float _S598 = -0.48860251903533936f * y_13;
    *_S597 = *_S597 + _S598 * _S596;
    float * _S599 = v_coeffs_12 + int(3);
    float _S600 = 0.48860251903533936f * z_12;
    *_S599 = *_S599 + _S600 * _S596;
    float * _S601 = v_coeffs_12 + int(6);
    float _S602 = -0.48860251903533936f * x_15;
    *_S601 = *_S601 + _S602 * _S596;
    float3  dir_n_8 = make_float3 (x_15, y_13, z_12);
    float3  v_dir_n_8 = make_float3 (-0.48860251903533936f * *_S588 * _S596, -0.48860251903533936f * *_S586 * _S596, 0.48860251903533936f * *_S587 * _S596);
    float3  _S603 = (v_dir_n_8 - make_float3 (dot_0(v_dir_n_8, dir_n_8)) * dir_n_8) * make_float3 (inv_norm_13);
    float _S604 = _S595.y;
    *&(v_coeff_dc_12->y) = *&(v_coeff_dc_12->y) + 0.282094806432724f * _S604;
    float * _S605 = v_coeffs_12 + int(1);
    *_S605 = *_S605 + _S598 * _S604;
    float * _S606 = v_coeffs_12 + int(4);
    *_S606 = *_S606 + _S600 * _S604;
    float * _S607 = v_coeffs_12 + int(7);
    *_S607 = *_S607 + _S602 * _S604;
    float3  v_dir_n_9 = make_float3 (-0.48860251903533936f * *_S591 * _S604, -0.48860251903533936f * *_S589 * _S604, 0.48860251903533936f * *_S590 * _S604);
    float3  v_viewdir_4 = _S603 + (v_dir_n_9 - make_float3 (dot_0(v_dir_n_9, dir_n_8)) * dir_n_8) * make_float3 (inv_norm_13);
    float _S608 = _S595.z;
    *&(v_coeff_dc_12->z) = *&(v_coeff_dc_12->z) + 0.282094806432724f * _S608;
    float * _S609 = v_coeffs_12 + int(2);
    *_S609 = *_S609 + _S598 * _S608;
    float * _S610 = v_coeffs_12 + int(5);
    *_S610 = *_S610 + _S600 * _S608;
    float * _S611 = v_coeffs_12 + int(8);
    *_S611 = *_S611 + _S602 * _S608;
    float3  v_dir_n_10 = make_float3 (-0.48860251903533936f * *_S594 * _S608, -0.48860251903533936f * *_S592 * _S608, 0.48860251903533936f * *_S593 * _S608);
    float3  v_viewdir_5 = v_viewdir_4 + (v_dir_n_10 - make_float3 (dot_0(v_dir_n_10, dir_n_8)) * dir_n_8) * make_float3 (inv_norm_13);
    Matrix<float, 3, 3>  _S612 = makeMatrix<float, 3, 3> (0.0f);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S613;
    (&_S613)->primal_0 = _S580;
    (&_S613)->differential_0 = _S612;
    float3  _S614 = make_float3 (0.0f);
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S615;
    (&_S615)->primal_0 = t_19;
    (&_S615)->differential_0 = _S614;
    s_bwd_prop_mul_0(&_S613, &_S615, v_viewdir_5);
    Matrix<float, 3, 3>  _S616 = transpose_0(_S613.differential_0);
    *v_mean_12 = *v_mean_12 + v_viewdir_5;
    *v_R_12 = *v_R_12 + _S616;
    *v_t_12 = *v_t_12 + _S615.differential_0;
    return;
}

inline __device__ void sh1_to_color_vjp_atomic(float3  mean_20, Matrix<float, 3, 3>  R_20, float3  t_20, float3  coeff_dc_20, float * coeffs_20, float3  v_colors_13, float3  * v_coeff_dc_13, float * v_coeffs_13, float3  * v_mean_13, Matrix<float, 3, 3>  * v_R_13, float3  * v_t_13)
{
    Matrix<float, 3, 3>  _S617 = transpose_0(R_20);
    float3  _S618 = mean_20 + mul_0(_S617, t_20);
    float _S619 = _S618.x;
    float _S620 = _S618.y;
    float _S621 = _S618.z;
    float inv_norm_14 = (F32_rsqrt((_S619 * _S619 + _S620 * _S620 + _S621 * _S621)));
    float x_16 = _S619 * inv_norm_14;
    float y_14 = _S620 * inv_norm_14;
    float z_13 = _S621 * inv_norm_14;
    float _S622 = - y_14;
    float * _S623 = coeffs_20 + int(0);
    float * _S624 = coeffs_20 + int(3);
    float * _S625 = coeffs_20 + int(6);
    float * _S626 = coeffs_20 + int(1);
    float * _S627 = coeffs_20 + int(4);
    float * _S628 = coeffs_20 + int(7);
    float * _S629 = coeffs_20 + int(2);
    float * _S630 = coeffs_20 + int(5);
    float * _S631 = coeffs_20 + int(8);
    float3  _S632 = v_colors_13 * make_float3 (float((0.282094806432724f * coeff_dc_20.x + 0.48860251903533936f * (_S622 * *_S623 + z_13 * *_S624 - x_16 * *_S625)) >= -0.5f), float((0.282094806432724f * coeff_dc_20.y + 0.48860251903533936f * (_S622 * *_S626 + z_13 * *_S627 - x_16 * *_S628)) >= -0.5f), float((0.282094806432724f * coeff_dc_20.z + 0.48860251903533936f * (_S622 * *_S629 + z_13 * *_S630 - x_16 * *_S631)) >= -0.5f));
    float _S633 = _S632.x;
    *&(v_coeff_dc_13->x) = *&(v_coeff_dc_13->x) + 0.282094806432724f * _S633;
    float _S634 = -0.48860251903533936f * y_14;
    float temp_50 = _S634 * _S633;
    bool _S635;
    if((F32_isfinite((temp_50))))
    {
        _S635 = temp_50 != 0.0f;
    }
    else
    {
        _S635 = false;
    }
    if(_S635)
    {
        float _S636 = atomicAdd(v_coeffs_13 + int(0), temp_50);
    }
    float _S637 = 0.48860251903533936f * z_13;
    float temp_51 = _S637 * _S633;
    if((F32_isfinite((temp_51))))
    {
        _S635 = temp_51 != 0.0f;
    }
    else
    {
        _S635 = false;
    }
    if(_S635)
    {
        float _S638 = atomicAdd(v_coeffs_13 + int(3), temp_51);
    }
    float _S639 = -0.48860251903533936f * x_16;
    float temp_52 = _S639 * _S633;
    if((F32_isfinite((temp_52))))
    {
        _S635 = temp_52 != 0.0f;
    }
    else
    {
        _S635 = false;
    }
    if(_S635)
    {
        float _S640 = atomicAdd(v_coeffs_13 + int(6), temp_52);
    }
    float3  dir_n_9 = make_float3 (x_16, y_14, z_13);
    float3  v_dir_n_11 = make_float3 (-0.48860251903533936f * *_S625 * _S633, -0.48860251903533936f * *_S623 * _S633, 0.48860251903533936f * *_S624 * _S633);
    float3  _S641 = (v_dir_n_11 - make_float3 (dot_0(v_dir_n_11, dir_n_9)) * dir_n_9) * make_float3 (inv_norm_14);
    float _S642 = _S632.y;
    *&(v_coeff_dc_13->y) = *&(v_coeff_dc_13->y) + 0.282094806432724f * _S642;
    float temp_53 = _S634 * _S642;
    if((F32_isfinite((temp_53))))
    {
        _S635 = temp_53 != 0.0f;
    }
    else
    {
        _S635 = false;
    }
    if(_S635)
    {
        float _S643 = atomicAdd(v_coeffs_13 + int(1), temp_53);
    }
    float temp_54 = _S637 * _S642;
    if((F32_isfinite((temp_54))))
    {
        _S635 = temp_54 != 0.0f;
    }
    else
    {
        _S635 = false;
    }
    if(_S635)
    {
        float _S644 = atomicAdd(v_coeffs_13 + int(4), temp_54);
    }
    float temp_55 = _S639 * _S642;
    if((F32_isfinite((temp_55))))
    {
        _S635 = temp_55 != 0.0f;
    }
    else
    {
        _S635 = false;
    }
    if(_S635)
    {
        float _S645 = atomicAdd(v_coeffs_13 + int(7), temp_55);
    }
    float3  v_dir_n_12 = make_float3 (-0.48860251903533936f * *_S628 * _S642, -0.48860251903533936f * *_S626 * _S642, 0.48860251903533936f * *_S627 * _S642);
    float3  v_viewdir_6 = _S641 + (v_dir_n_12 - make_float3 (dot_0(v_dir_n_12, dir_n_9)) * dir_n_9) * make_float3 (inv_norm_14);
    float _S646 = _S632.z;
    *&(v_coeff_dc_13->z) = *&(v_coeff_dc_13->z) + 0.282094806432724f * _S646;
    float temp_56 = _S634 * _S646;
    if((F32_isfinite((temp_56))))
    {
        _S635 = temp_56 != 0.0f;
    }
    else
    {
        _S635 = false;
    }
    if(_S635)
    {
        float _S647 = atomicAdd(v_coeffs_13 + int(2), temp_56);
    }
    float temp_57 = _S637 * _S646;
    if((F32_isfinite((temp_57))))
    {
        _S635 = temp_57 != 0.0f;
    }
    else
    {
        _S635 = false;
    }
    if(_S635)
    {
        float _S648 = atomicAdd(v_coeffs_13 + int(5), temp_57);
    }
    float temp_58 = _S639 * _S646;
    if((F32_isfinite((temp_58))))
    {
        _S635 = temp_58 != 0.0f;
    }
    else
    {
        _S635 = false;
    }
    if(_S635)
    {
        float _S649 = atomicAdd(v_coeffs_13 + int(8), temp_58);
    }
    float3  v_dir_n_13 = make_float3 (-0.48860251903533936f * *_S631 * _S646, -0.48860251903533936f * *_S629 * _S646, 0.48860251903533936f * *_S630 * _S646);
    float3  v_viewdir_7 = v_viewdir_6 + (v_dir_n_13 - make_float3 (dot_0(v_dir_n_13, dir_n_9)) * dir_n_9) * make_float3 (inv_norm_14);
    Matrix<float, 3, 3>  _S650 = makeMatrix<float, 3, 3> (0.0f);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S651;
    (&_S651)->primal_0 = _S617;
    (&_S651)->differential_0 = _S650;
    float3  _S652 = make_float3 (0.0f);
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S653;
    (&_S653)->primal_0 = t_20;
    (&_S653)->differential_0 = _S652;
    s_bwd_prop_mul_0(&_S651, &_S653, v_viewdir_7);
    Matrix<float, 3, 3>  _S654 = transpose_0(_S651.differential_0);
    *v_mean_13 = *v_mean_13 + v_viewdir_7;
    *v_R_13 = *v_R_13 + _S654;
    *v_t_13 = *v_t_13 + _S653.differential_0;
    return;
}

inline __device__ float3  sh2_to_color(float3  mean_21, Matrix<float, 3, 3>  R_21, float3  t_21, float3  coeff_dc_21, float * coeffs_21)
{
    float3  _S655 = mean_21 + mul_0(transpose_0(R_21), t_21);
    float _S656 = _S655.x;
    float _S657 = _S655.y;
    float _S658 = _S655.z;
    float inv_norm_15 = (F32_rsqrt((_S656 * _S656 + _S657 * _S657 + _S658 * _S658)));
    float x_17 = _S656 * inv_norm_15;
    float y_15 = _S657 * inv_norm_15;
    float z_14 = _S658 * inv_norm_15;
    float _S659 = - y_15;
    float fTmp0B_9 = -1.09254848957061768f * z_14;
    float pSH6_7 = 0.94617468118667603f * (z_14 * z_14) - 0.31539157032966614f;
    float pSH7_6 = fTmp0B_9 * x_17;
    float pSH5_6 = fTmp0B_9 * y_15;
    float pSH8_6 = 0.54627424478530884f * (x_17 * x_17 - y_15 * y_15);
    float pSH4_6 = 0.54627424478530884f * (2.0f * x_17 * y_15);
    return max_0(make_float3 (0.282094806432724f * coeff_dc_21.x + 0.48860251903533936f * (_S659 * *(coeffs_21 + int(0)) + z_14 * *(coeffs_21 + int(3)) - x_17 * *(coeffs_21 + int(6))) + (pSH4_6 * *(coeffs_21 + int(9)) + pSH5_6 * *(coeffs_21 + int(12)) + pSH6_7 * *(coeffs_21 + int(15)) + pSH7_6 * *(coeffs_21 + int(18)) + pSH8_6 * *(coeffs_21 + int(21))), 0.282094806432724f * coeff_dc_21.y + 0.48860251903533936f * (_S659 * *(coeffs_21 + int(1)) + z_14 * *(coeffs_21 + int(4)) - x_17 * *(coeffs_21 + int(7))) + (pSH4_6 * *(coeffs_21 + int(10)) + pSH5_6 * *(coeffs_21 + int(13)) + pSH6_7 * *(coeffs_21 + int(16)) + pSH7_6 * *(coeffs_21 + int(19)) + pSH8_6 * *(coeffs_21 + int(22))), 0.282094806432724f * coeff_dc_21.z + 0.48860251903533936f * (_S659 * *(coeffs_21 + int(2)) + z_14 * *(coeffs_21 + int(5)) - x_17 * *(coeffs_21 + int(8))) + (pSH4_6 * *(coeffs_21 + int(11)) + pSH5_6 * *(coeffs_21 + int(14)) + pSH6_7 * *(coeffs_21 + int(17)) + pSH7_6 * *(coeffs_21 + int(20)) + pSH8_6 * *(coeffs_21 + int(23)))) + make_float3 (0.5f), make_float3 (0.0f));
}

inline __device__ void sh2_to_color_vjp_inplace(float3  mean_22, Matrix<float, 3, 3>  R_22, float3  t_22, float3  coeff_dc_22, float * coeffs_22, float3  v_colors_14, float3  * v_coeff_dc_14, float * v_coeffs_14, float3  * v_mean_14, Matrix<float, 3, 3>  * v_R_14, float3  * v_t_14)
{
    Matrix<float, 3, 3>  _S660 = transpose_0(R_22);
    float3  _S661 = mean_22 + mul_0(_S660, t_22);
    float _S662 = _S661.x;
    float _S663 = _S661.y;
    float _S664 = _S661.z;
    float inv_norm_16 = (F32_rsqrt((_S662 * _S662 + _S663 * _S663 + _S664 * _S664)));
    float x_18 = _S662 * inv_norm_16;
    float y_16 = _S663 * inv_norm_16;
    float z_15 = _S664 * inv_norm_16;
    float _S665 = - y_16;
    float * _S666 = coeffs_22 + int(0);
    float * _S667 = coeffs_22 + int(3);
    float * _S668 = coeffs_22 + int(6);
    float fTmp0B_10 = -1.09254848957061768f * z_15;
    float _S669 = 2.0f * x_18;
    float pSH6_8 = 0.94617468118667603f * (z_15 * z_15) - 0.31539157032966614f;
    float pSH7_7 = fTmp0B_10 * x_18;
    float pSH5_7 = fTmp0B_10 * y_16;
    float pSH8_7 = 0.54627424478530884f * (x_18 * x_18 - y_16 * y_16);
    float pSH4_7 = 0.54627424478530884f * (_S669 * y_16);
    float * _S670 = coeffs_22 + int(9);
    float * _S671 = coeffs_22 + int(12);
    float * _S672 = coeffs_22 + int(15);
    float * _S673 = coeffs_22 + int(18);
    float * _S674 = coeffs_22 + int(21);
    float * _S675 = coeffs_22 + int(1);
    float * _S676 = coeffs_22 + int(4);
    float * _S677 = coeffs_22 + int(7);
    float * _S678 = coeffs_22 + int(10);
    float * _S679 = coeffs_22 + int(13);
    float * _S680 = coeffs_22 + int(16);
    float * _S681 = coeffs_22 + int(19);
    float * _S682 = coeffs_22 + int(22);
    float * _S683 = coeffs_22 + int(2);
    float * _S684 = coeffs_22 + int(5);
    float * _S685 = coeffs_22 + int(8);
    float * _S686 = coeffs_22 + int(11);
    float * _S687 = coeffs_22 + int(14);
    float * _S688 = coeffs_22 + int(17);
    float * _S689 = coeffs_22 + int(20);
    float * _S690 = coeffs_22 + int(23);
    float3  _S691 = v_colors_14 * make_float3 (float((0.282094806432724f * coeff_dc_22.x + 0.48860251903533936f * (_S665 * *_S666 + z_15 * *_S667 - x_18 * *_S668) + (pSH4_7 * *_S670 + pSH5_7 * *_S671 + pSH6_8 * *_S672 + pSH7_7 * *_S673 + pSH8_7 * *_S674)) >= -0.5f), float((0.282094806432724f * coeff_dc_22.y + 0.48860251903533936f * (_S665 * *_S675 + z_15 * *_S676 - x_18 * *_S677) + (pSH4_7 * *_S678 + pSH5_7 * *_S679 + pSH6_8 * *_S680 + pSH7_7 * *_S681 + pSH8_7 * *_S682)) >= -0.5f), float((0.282094806432724f * coeff_dc_22.z + 0.48860251903533936f * (_S665 * *_S683 + z_15 * *_S684 - x_18 * *_S685) + (pSH4_7 * *_S686 + pSH5_7 * *_S687 + pSH6_8 * *_S688 + pSH7_7 * *_S689 + pSH8_7 * *_S690)) >= -0.5f));
    float _S692 = _S691.x;
    *&(v_coeff_dc_14->x) = *&(v_coeff_dc_14->x) + 0.282094806432724f * _S692;
    float * _S693 = v_coeffs_14 + int(0);
    float _S694 = -0.48860251903533936f * y_16;
    *_S693 = *_S693 + _S694 * _S692;
    float * _S695 = v_coeffs_14 + int(3);
    float _S696 = 0.48860251903533936f * z_15;
    *_S695 = *_S695 + _S696 * _S692;
    float * _S697 = v_coeffs_14 + int(6);
    float _S698 = -0.48860251903533936f * x_18;
    *_S697 = *_S697 + _S698 * _S692;
    float _S699 = -0.48860251903533936f * *_S668 * _S692;
    float _S700 = -0.48860251903533936f * *_S666 * _S692;
    float _S701 = 0.48860251903533936f * *_S667 * _S692;
    float * _S702 = v_coeffs_14 + int(9);
    *_S702 = *_S702 + pSH4_7 * _S692;
    float * _S703 = v_coeffs_14 + int(12);
    *_S703 = *_S703 + pSH5_7 * _S692;
    float * _S704 = v_coeffs_14 + int(15);
    *_S704 = *_S704 + pSH6_8 * _S692;
    float * _S705 = v_coeffs_14 + int(18);
    *_S705 = *_S705 + pSH7_7 * _S692;
    float * _S706 = v_coeffs_14 + int(21);
    *_S706 = *_S706 + pSH8_7 * _S692;
    float pSH6_z_2 = 1.89234936237335205f * z_15;
    float pSH7_z_0 = -1.09254848957061768f * x_18;
    float pSH5_z_0 = -1.09254848957061768f * y_16;
    float pSH8_x_6 = 0.54627424478530884f * _S669;
    float pSH8_y_0 = 0.54627424478530884f * (-2.0f * y_16);
    float pSH4_x_0 = 0.54627424478530884f * (2.0f * y_16);
    float3  dir_n_10 = make_float3 (x_18, y_16, z_15);
    float3  v_dir_n_14 = make_float3 (_S699 + _S692 * (pSH4_x_0 * *_S670 + pSH8_x_6 * *_S674 + fTmp0B_10 * *_S673), _S700 + _S692 * (pSH8_x_6 * *_S670 + pSH8_y_0 * *_S674 + fTmp0B_10 * *_S671), _S701 + _S692 * (pSH6_z_2 * *_S672 + pSH7_z_0 * *_S673 + pSH5_z_0 * *_S671));
    float3  _S707 = (v_dir_n_14 - make_float3 (dot_0(v_dir_n_14, dir_n_10)) * dir_n_10) * make_float3 (inv_norm_16);
    float _S708 = _S691.y;
    *&(v_coeff_dc_14->y) = *&(v_coeff_dc_14->y) + 0.282094806432724f * _S708;
    float * _S709 = v_coeffs_14 + int(1);
    *_S709 = *_S709 + _S694 * _S708;
    float * _S710 = v_coeffs_14 + int(4);
    *_S710 = *_S710 + _S696 * _S708;
    float * _S711 = v_coeffs_14 + int(7);
    *_S711 = *_S711 + _S698 * _S708;
    float _S712 = -0.48860251903533936f * *_S677 * _S708;
    float _S713 = -0.48860251903533936f * *_S675 * _S708;
    float _S714 = 0.48860251903533936f * *_S676 * _S708;
    float * _S715 = v_coeffs_14 + int(10);
    *_S715 = *_S715 + pSH4_7 * _S708;
    float * _S716 = v_coeffs_14 + int(13);
    *_S716 = *_S716 + pSH5_7 * _S708;
    float * _S717 = v_coeffs_14 + int(16);
    *_S717 = *_S717 + pSH6_8 * _S708;
    float * _S718 = v_coeffs_14 + int(19);
    *_S718 = *_S718 + pSH7_7 * _S708;
    float * _S719 = v_coeffs_14 + int(22);
    *_S719 = *_S719 + pSH8_7 * _S708;
    float3  v_dir_n_15 = make_float3 (_S712 + _S708 * (pSH4_x_0 * *_S678 + pSH8_x_6 * *_S682 + fTmp0B_10 * *_S681), _S713 + _S708 * (pSH8_x_6 * *_S678 + pSH8_y_0 * *_S682 + fTmp0B_10 * *_S679), _S714 + _S708 * (pSH6_z_2 * *_S680 + pSH7_z_0 * *_S681 + pSH5_z_0 * *_S679));
    float3  v_viewdir_8 = _S707 + (v_dir_n_15 - make_float3 (dot_0(v_dir_n_15, dir_n_10)) * dir_n_10) * make_float3 (inv_norm_16);
    float _S720 = _S691.z;
    *&(v_coeff_dc_14->z) = *&(v_coeff_dc_14->z) + 0.282094806432724f * _S720;
    float * _S721 = v_coeffs_14 + int(2);
    *_S721 = *_S721 + _S694 * _S720;
    float * _S722 = v_coeffs_14 + int(5);
    *_S722 = *_S722 + _S696 * _S720;
    float * _S723 = v_coeffs_14 + int(8);
    *_S723 = *_S723 + _S698 * _S720;
    float _S724 = -0.48860251903533936f * *_S685 * _S720;
    float _S725 = -0.48860251903533936f * *_S683 * _S720;
    float _S726 = 0.48860251903533936f * *_S684 * _S720;
    float * _S727 = v_coeffs_14 + int(11);
    *_S727 = *_S727 + pSH4_7 * _S720;
    float * _S728 = v_coeffs_14 + int(14);
    *_S728 = *_S728 + pSH5_7 * _S720;
    float * _S729 = v_coeffs_14 + int(17);
    *_S729 = *_S729 + pSH6_8 * _S720;
    float * _S730 = v_coeffs_14 + int(20);
    *_S730 = *_S730 + pSH7_7 * _S720;
    float * _S731 = v_coeffs_14 + int(23);
    *_S731 = *_S731 + pSH8_7 * _S720;
    float3  v_dir_n_16 = make_float3 (_S724 + _S720 * (pSH4_x_0 * *_S686 + pSH8_x_6 * *_S690 + fTmp0B_10 * *_S689), _S725 + _S720 * (pSH8_x_6 * *_S686 + pSH8_y_0 * *_S690 + fTmp0B_10 * *_S687), _S726 + _S720 * (pSH6_z_2 * *_S688 + pSH7_z_0 * *_S689 + pSH5_z_0 * *_S687));
    float3  v_viewdir_9 = v_viewdir_8 + (v_dir_n_16 - make_float3 (dot_0(v_dir_n_16, dir_n_10)) * dir_n_10) * make_float3 (inv_norm_16);
    Matrix<float, 3, 3>  _S732 = makeMatrix<float, 3, 3> (0.0f);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S733;
    (&_S733)->primal_0 = _S660;
    (&_S733)->differential_0 = _S732;
    float3  _S734 = make_float3 (0.0f);
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S735;
    (&_S735)->primal_0 = t_22;
    (&_S735)->differential_0 = _S734;
    s_bwd_prop_mul_0(&_S733, &_S735, v_viewdir_9);
    Matrix<float, 3, 3>  _S736 = transpose_0(_S733.differential_0);
    *v_mean_14 = *v_mean_14 + v_viewdir_9;
    *v_R_14 = *v_R_14 + _S736;
    *v_t_14 = *v_t_14 + _S735.differential_0;
    return;
}

inline __device__ void sh2_to_color_vjp_atomic(float3  mean_23, Matrix<float, 3, 3>  R_23, float3  t_23, float3  coeff_dc_23, float * coeffs_23, float3  v_colors_15, float3  * v_coeff_dc_15, float * v_coeffs_15, float3  * v_mean_15, Matrix<float, 3, 3>  * v_R_15, float3  * v_t_15)
{
    Matrix<float, 3, 3>  _S737 = transpose_0(R_23);
    float3  _S738 = mean_23 + mul_0(_S737, t_23);
    float _S739 = _S738.x;
    float _S740 = _S738.y;
    float _S741 = _S738.z;
    float inv_norm_17 = (F32_rsqrt((_S739 * _S739 + _S740 * _S740 + _S741 * _S741)));
    float x_19 = _S739 * inv_norm_17;
    float y_17 = _S740 * inv_norm_17;
    float z_16 = _S741 * inv_norm_17;
    float _S742 = - y_17;
    float * _S743 = coeffs_23 + int(0);
    float * _S744 = coeffs_23 + int(3);
    float * _S745 = coeffs_23 + int(6);
    float fTmp0B_11 = -1.09254848957061768f * z_16;
    float _S746 = 2.0f * x_19;
    float pSH6_9 = 0.94617468118667603f * (z_16 * z_16) - 0.31539157032966614f;
    float pSH7_8 = fTmp0B_11 * x_19;
    float pSH5_8 = fTmp0B_11 * y_17;
    float pSH8_8 = 0.54627424478530884f * (x_19 * x_19 - y_17 * y_17);
    float pSH4_8 = 0.54627424478530884f * (_S746 * y_17);
    float * _S747 = coeffs_23 + int(9);
    float * _S748 = coeffs_23 + int(12);
    float * _S749 = coeffs_23 + int(15);
    float * _S750 = coeffs_23 + int(18);
    float * _S751 = coeffs_23 + int(21);
    float * _S752 = coeffs_23 + int(1);
    float * _S753 = coeffs_23 + int(4);
    float * _S754 = coeffs_23 + int(7);
    float * _S755 = coeffs_23 + int(10);
    float * _S756 = coeffs_23 + int(13);
    float * _S757 = coeffs_23 + int(16);
    float * _S758 = coeffs_23 + int(19);
    float * _S759 = coeffs_23 + int(22);
    float * _S760 = coeffs_23 + int(2);
    float * _S761 = coeffs_23 + int(5);
    float * _S762 = coeffs_23 + int(8);
    float * _S763 = coeffs_23 + int(11);
    float * _S764 = coeffs_23 + int(14);
    float * _S765 = coeffs_23 + int(17);
    float * _S766 = coeffs_23 + int(20);
    float * _S767 = coeffs_23 + int(23);
    float3  _S768 = v_colors_15 * make_float3 (float((0.282094806432724f * coeff_dc_23.x + 0.48860251903533936f * (_S742 * *_S743 + z_16 * *_S744 - x_19 * *_S745) + (pSH4_8 * *_S747 + pSH5_8 * *_S748 + pSH6_9 * *_S749 + pSH7_8 * *_S750 + pSH8_8 * *_S751)) >= -0.5f), float((0.282094806432724f * coeff_dc_23.y + 0.48860251903533936f * (_S742 * *_S752 + z_16 * *_S753 - x_19 * *_S754) + (pSH4_8 * *_S755 + pSH5_8 * *_S756 + pSH6_9 * *_S757 + pSH7_8 * *_S758 + pSH8_8 * *_S759)) >= -0.5f), float((0.282094806432724f * coeff_dc_23.z + 0.48860251903533936f * (_S742 * *_S760 + z_16 * *_S761 - x_19 * *_S762) + (pSH4_8 * *_S763 + pSH5_8 * *_S764 + pSH6_9 * *_S765 + pSH7_8 * *_S766 + pSH8_8 * *_S767)) >= -0.5f));
    float _S769 = _S768.x;
    *&(v_coeff_dc_15->x) = *&(v_coeff_dc_15->x) + 0.282094806432724f * _S769;
    float _S770 = -0.48860251903533936f * y_17;
    float temp_59 = _S770 * _S769;
    bool _S771;
    if((F32_isfinite((temp_59))))
    {
        _S771 = temp_59 != 0.0f;
    }
    else
    {
        _S771 = false;
    }
    if(_S771)
    {
        float _S772 = atomicAdd(v_coeffs_15 + int(0), temp_59);
    }
    float _S773 = 0.48860251903533936f * z_16;
    float temp_60 = _S773 * _S769;
    if((F32_isfinite((temp_60))))
    {
        _S771 = temp_60 != 0.0f;
    }
    else
    {
        _S771 = false;
    }
    if(_S771)
    {
        float _S774 = atomicAdd(v_coeffs_15 + int(3), temp_60);
    }
    float _S775 = -0.48860251903533936f * x_19;
    float temp_61 = _S775 * _S769;
    if((F32_isfinite((temp_61))))
    {
        _S771 = temp_61 != 0.0f;
    }
    else
    {
        _S771 = false;
    }
    if(_S771)
    {
        float _S776 = atomicAdd(v_coeffs_15 + int(6), temp_61);
    }
    float _S777 = -0.48860251903533936f * *_S745 * _S769;
    float _S778 = -0.48860251903533936f * *_S743 * _S769;
    float _S779 = 0.48860251903533936f * *_S744 * _S769;
    float temp_62 = pSH4_8 * _S769;
    if((F32_isfinite((temp_62))))
    {
        _S771 = temp_62 != 0.0f;
    }
    else
    {
        _S771 = false;
    }
    if(_S771)
    {
        float _S780 = atomicAdd(v_coeffs_15 + int(9), temp_62);
    }
    float temp_63 = pSH5_8 * _S769;
    if((F32_isfinite((temp_63))))
    {
        _S771 = temp_63 != 0.0f;
    }
    else
    {
        _S771 = false;
    }
    if(_S771)
    {
        float _S781 = atomicAdd(v_coeffs_15 + int(12), temp_63);
    }
    float temp_64 = pSH6_9 * _S769;
    if((F32_isfinite((temp_64))))
    {
        _S771 = temp_64 != 0.0f;
    }
    else
    {
        _S771 = false;
    }
    if(_S771)
    {
        float _S782 = atomicAdd(v_coeffs_15 + int(15), temp_64);
    }
    float temp_65 = pSH7_8 * _S769;
    if((F32_isfinite((temp_65))))
    {
        _S771 = temp_65 != 0.0f;
    }
    else
    {
        _S771 = false;
    }
    if(_S771)
    {
        float _S783 = atomicAdd(v_coeffs_15 + int(18), temp_65);
    }
    float temp_66 = pSH8_8 * _S769;
    if((F32_isfinite((temp_66))))
    {
        _S771 = temp_66 != 0.0f;
    }
    else
    {
        _S771 = false;
    }
    if(_S771)
    {
        float _S784 = atomicAdd(v_coeffs_15 + int(21), temp_66);
    }
    float pSH6_z_3 = 1.89234936237335205f * z_16;
    float pSH7_z_1 = -1.09254848957061768f * x_19;
    float pSH5_z_1 = -1.09254848957061768f * y_17;
    float pSH8_x_7 = 0.54627424478530884f * _S746;
    float pSH8_y_1 = 0.54627424478530884f * (-2.0f * y_17);
    float pSH4_x_1 = 0.54627424478530884f * (2.0f * y_17);
    float3  dir_n_11 = make_float3 (x_19, y_17, z_16);
    float3  v_dir_n_17 = make_float3 (_S777 + _S769 * (pSH4_x_1 * *_S747 + pSH8_x_7 * *_S751 + fTmp0B_11 * *_S750), _S778 + _S769 * (pSH8_x_7 * *_S747 + pSH8_y_1 * *_S751 + fTmp0B_11 * *_S748), _S779 + _S769 * (pSH6_z_3 * *_S749 + pSH7_z_1 * *_S750 + pSH5_z_1 * *_S748));
    float3  _S785 = (v_dir_n_17 - make_float3 (dot_0(v_dir_n_17, dir_n_11)) * dir_n_11) * make_float3 (inv_norm_17);
    float _S786 = _S768.y;
    *&(v_coeff_dc_15->y) = *&(v_coeff_dc_15->y) + 0.282094806432724f * _S786;
    float temp_67 = _S770 * _S786;
    if((F32_isfinite((temp_67))))
    {
        _S771 = temp_67 != 0.0f;
    }
    else
    {
        _S771 = false;
    }
    if(_S771)
    {
        float _S787 = atomicAdd(v_coeffs_15 + int(1), temp_67);
    }
    float temp_68 = _S773 * _S786;
    if((F32_isfinite((temp_68))))
    {
        _S771 = temp_68 != 0.0f;
    }
    else
    {
        _S771 = false;
    }
    if(_S771)
    {
        float _S788 = atomicAdd(v_coeffs_15 + int(4), temp_68);
    }
    float temp_69 = _S775 * _S786;
    if((F32_isfinite((temp_69))))
    {
        _S771 = temp_69 != 0.0f;
    }
    else
    {
        _S771 = false;
    }
    if(_S771)
    {
        float _S789 = atomicAdd(v_coeffs_15 + int(7), temp_69);
    }
    float _S790 = -0.48860251903533936f * *_S754 * _S786;
    float _S791 = -0.48860251903533936f * *_S752 * _S786;
    float _S792 = 0.48860251903533936f * *_S753 * _S786;
    float temp_70 = pSH4_8 * _S786;
    if((F32_isfinite((temp_70))))
    {
        _S771 = temp_70 != 0.0f;
    }
    else
    {
        _S771 = false;
    }
    if(_S771)
    {
        float _S793 = atomicAdd(v_coeffs_15 + int(10), temp_70);
    }
    float temp_71 = pSH5_8 * _S786;
    if((F32_isfinite((temp_71))))
    {
        _S771 = temp_71 != 0.0f;
    }
    else
    {
        _S771 = false;
    }
    if(_S771)
    {
        float _S794 = atomicAdd(v_coeffs_15 + int(13), temp_71);
    }
    float temp_72 = pSH6_9 * _S786;
    if((F32_isfinite((temp_72))))
    {
        _S771 = temp_72 != 0.0f;
    }
    else
    {
        _S771 = false;
    }
    if(_S771)
    {
        float _S795 = atomicAdd(v_coeffs_15 + int(16), temp_72);
    }
    float temp_73 = pSH7_8 * _S786;
    if((F32_isfinite((temp_73))))
    {
        _S771 = temp_73 != 0.0f;
    }
    else
    {
        _S771 = false;
    }
    if(_S771)
    {
        float _S796 = atomicAdd(v_coeffs_15 + int(19), temp_73);
    }
    float temp_74 = pSH8_8 * _S786;
    if((F32_isfinite((temp_74))))
    {
        _S771 = temp_74 != 0.0f;
    }
    else
    {
        _S771 = false;
    }
    if(_S771)
    {
        float _S797 = atomicAdd(v_coeffs_15 + int(22), temp_74);
    }
    float3  v_dir_n_18 = make_float3 (_S790 + _S786 * (pSH4_x_1 * *_S755 + pSH8_x_7 * *_S759 + fTmp0B_11 * *_S758), _S791 + _S786 * (pSH8_x_7 * *_S755 + pSH8_y_1 * *_S759 + fTmp0B_11 * *_S756), _S792 + _S786 * (pSH6_z_3 * *_S757 + pSH7_z_1 * *_S758 + pSH5_z_1 * *_S756));
    float3  v_viewdir_10 = _S785 + (v_dir_n_18 - make_float3 (dot_0(v_dir_n_18, dir_n_11)) * dir_n_11) * make_float3 (inv_norm_17);
    float _S798 = _S768.z;
    *&(v_coeff_dc_15->z) = *&(v_coeff_dc_15->z) + 0.282094806432724f * _S798;
    float temp_75 = _S770 * _S798;
    if((F32_isfinite((temp_75))))
    {
        _S771 = temp_75 != 0.0f;
    }
    else
    {
        _S771 = false;
    }
    if(_S771)
    {
        float _S799 = atomicAdd(v_coeffs_15 + int(2), temp_75);
    }
    float temp_76 = _S773 * _S798;
    if((F32_isfinite((temp_76))))
    {
        _S771 = temp_76 != 0.0f;
    }
    else
    {
        _S771 = false;
    }
    if(_S771)
    {
        float _S800 = atomicAdd(v_coeffs_15 + int(5), temp_76);
    }
    float temp_77 = _S775 * _S798;
    if((F32_isfinite((temp_77))))
    {
        _S771 = temp_77 != 0.0f;
    }
    else
    {
        _S771 = false;
    }
    if(_S771)
    {
        float _S801 = atomicAdd(v_coeffs_15 + int(8), temp_77);
    }
    float _S802 = -0.48860251903533936f * *_S762 * _S798;
    float _S803 = -0.48860251903533936f * *_S760 * _S798;
    float _S804 = 0.48860251903533936f * *_S761 * _S798;
    float temp_78 = pSH4_8 * _S798;
    if((F32_isfinite((temp_78))))
    {
        _S771 = temp_78 != 0.0f;
    }
    else
    {
        _S771 = false;
    }
    if(_S771)
    {
        float _S805 = atomicAdd(v_coeffs_15 + int(11), temp_78);
    }
    float temp_79 = pSH5_8 * _S798;
    if((F32_isfinite((temp_79))))
    {
        _S771 = temp_79 != 0.0f;
    }
    else
    {
        _S771 = false;
    }
    if(_S771)
    {
        float _S806 = atomicAdd(v_coeffs_15 + int(14), temp_79);
    }
    float temp_80 = pSH6_9 * _S798;
    if((F32_isfinite((temp_80))))
    {
        _S771 = temp_80 != 0.0f;
    }
    else
    {
        _S771 = false;
    }
    if(_S771)
    {
        float _S807 = atomicAdd(v_coeffs_15 + int(17), temp_80);
    }
    float temp_81 = pSH7_8 * _S798;
    if((F32_isfinite((temp_81))))
    {
        _S771 = temp_81 != 0.0f;
    }
    else
    {
        _S771 = false;
    }
    if(_S771)
    {
        float _S808 = atomicAdd(v_coeffs_15 + int(20), temp_81);
    }
    float temp_82 = pSH8_8 * _S798;
    if((F32_isfinite((temp_82))))
    {
        _S771 = temp_82 != 0.0f;
    }
    else
    {
        _S771 = false;
    }
    if(_S771)
    {
        float _S809 = atomicAdd(v_coeffs_15 + int(23), temp_82);
    }
    float3  v_dir_n_19 = make_float3 (_S802 + _S798 * (pSH4_x_1 * *_S763 + pSH8_x_7 * *_S767 + fTmp0B_11 * *_S766), _S803 + _S798 * (pSH8_x_7 * *_S763 + pSH8_y_1 * *_S767 + fTmp0B_11 * *_S764), _S804 + _S798 * (pSH6_z_3 * *_S765 + pSH7_z_1 * *_S766 + pSH5_z_1 * *_S764));
    float3  v_viewdir_11 = v_viewdir_10 + (v_dir_n_19 - make_float3 (dot_0(v_dir_n_19, dir_n_11)) * dir_n_11) * make_float3 (inv_norm_17);
    Matrix<float, 3, 3>  _S810 = makeMatrix<float, 3, 3> (0.0f);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S811;
    (&_S811)->primal_0 = _S737;
    (&_S811)->differential_0 = _S810;
    float3  _S812 = make_float3 (0.0f);
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S813;
    (&_S813)->primal_0 = t_23;
    (&_S813)->differential_0 = _S812;
    s_bwd_prop_mul_0(&_S811, &_S813, v_viewdir_11);
    Matrix<float, 3, 3>  _S814 = transpose_0(_S811.differential_0);
    *v_mean_15 = *v_mean_15 + v_viewdir_11;
    *v_R_15 = *v_R_15 + _S814;
    *v_t_15 = *v_t_15 + _S813.differential_0;
    return;
}

inline __device__ float3  sh3_to_color(float3  mean_24, Matrix<float, 3, 3>  R_24, float3  t_24, float3  coeff_dc_24, float * coeffs_24)
{
    float3  _S815 = mean_24 + mul_0(transpose_0(R_24), t_24);
    float _S816 = _S815.x;
    float _S817 = _S815.y;
    float _S818 = _S815.z;
    float inv_norm_18 = (F32_rsqrt((_S816 * _S816 + _S817 * _S817 + _S818 * _S818)));
    float x_20 = _S816 * inv_norm_18;
    float y_18 = _S817 * inv_norm_18;
    float z_17 = _S818 * inv_norm_18;
    float _S819 = - y_18;
    float z2_6 = z_17 * z_17;
    float fTmp0B_12 = -1.09254848957061768f * z_17;
    float fC1_6 = x_20 * x_20 - y_18 * y_18;
    float fS1_6 = 2.0f * x_20 * y_18;
    float pSH6_10 = 0.94617468118667603f * z2_6 - 0.31539157032966614f;
    float pSH7_9 = fTmp0B_12 * x_20;
    float pSH5_9 = fTmp0B_12 * y_18;
    float pSH8_9 = 0.54627424478530884f * fC1_6;
    float pSH4_9 = 0.54627424478530884f * fS1_6;
    float fTmp0C_6 = -2.28522896766662598f * z2_6 + 0.4570457935333252f;
    float fTmp1B_6 = 1.44530570507049561f * z_17;
    float pSH12_5 = z_17 * (1.86588168144226074f * z2_6 - 1.11952900886535645f);
    float pSH13_4 = fTmp0C_6 * x_20;
    float pSH11_4 = fTmp0C_6 * y_18;
    float pSH14_4 = fTmp1B_6 * fC1_6;
    float pSH10_4 = fTmp1B_6 * fS1_6;
    float pSH15_4 = -0.59004360437393188f * (x_20 * fC1_6 - y_18 * fS1_6);
    float pSH9_4 = -0.59004360437393188f * (x_20 * fS1_6 + y_18 * fC1_6);
    return max_0(make_float3 (0.282094806432724f * coeff_dc_24.x + 0.48860251903533936f * (_S819 * *(coeffs_24 + int(0)) + z_17 * *(coeffs_24 + int(3)) - x_20 * *(coeffs_24 + int(6))) + (pSH4_9 * *(coeffs_24 + int(9)) + pSH5_9 * *(coeffs_24 + int(12)) + pSH6_10 * *(coeffs_24 + int(15)) + pSH7_9 * *(coeffs_24 + int(18)) + pSH8_9 * *(coeffs_24 + int(21))) + (pSH9_4 * *(coeffs_24 + int(24)) + pSH10_4 * *(coeffs_24 + int(27)) + pSH11_4 * *(coeffs_24 + int(30)) + pSH12_5 * *(coeffs_24 + int(33)) + pSH13_4 * *(coeffs_24 + int(36)) + pSH14_4 * *(coeffs_24 + int(39)) + pSH15_4 * *(coeffs_24 + int(42))), 0.282094806432724f * coeff_dc_24.y + 0.48860251903533936f * (_S819 * *(coeffs_24 + int(1)) + z_17 * *(coeffs_24 + int(4)) - x_20 * *(coeffs_24 + int(7))) + (pSH4_9 * *(coeffs_24 + int(10)) + pSH5_9 * *(coeffs_24 + int(13)) + pSH6_10 * *(coeffs_24 + int(16)) + pSH7_9 * *(coeffs_24 + int(19)) + pSH8_9 * *(coeffs_24 + int(22))) + (pSH9_4 * *(coeffs_24 + int(25)) + pSH10_4 * *(coeffs_24 + int(28)) + pSH11_4 * *(coeffs_24 + int(31)) + pSH12_5 * *(coeffs_24 + int(34)) + pSH13_4 * *(coeffs_24 + int(37)) + pSH14_4 * *(coeffs_24 + int(40)) + pSH15_4 * *(coeffs_24 + int(43))), 0.282094806432724f * coeff_dc_24.z + 0.48860251903533936f * (_S819 * *(coeffs_24 + int(2)) + z_17 * *(coeffs_24 + int(5)) - x_20 * *(coeffs_24 + int(8))) + (pSH4_9 * *(coeffs_24 + int(11)) + pSH5_9 * *(coeffs_24 + int(14)) + pSH6_10 * *(coeffs_24 + int(17)) + pSH7_9 * *(coeffs_24 + int(20)) + pSH8_9 * *(coeffs_24 + int(23))) + (pSH9_4 * *(coeffs_24 + int(26)) + pSH10_4 * *(coeffs_24 + int(29)) + pSH11_4 * *(coeffs_24 + int(32)) + pSH12_5 * *(coeffs_24 + int(35)) + pSH13_4 * *(coeffs_24 + int(38)) + pSH14_4 * *(coeffs_24 + int(41)) + pSH15_4 * *(coeffs_24 + int(44)))) + make_float3 (0.5f), make_float3 (0.0f));
}

inline __device__ void sh3_to_color_vjp_inplace(float3  mean_25, Matrix<float, 3, 3>  R_25, float3  t_25, float3  coeff_dc_25, float * coeffs_25, float3  v_colors_16, float3  * v_coeff_dc_16, float * v_coeffs_16, float3  * v_mean_16, Matrix<float, 3, 3>  * v_R_16, float3  * v_t_16)
{
    Matrix<float, 3, 3>  _S820 = transpose_0(R_25);
    float3  _S821 = mean_25 + mul_0(_S820, t_25);
    float _S822 = _S821.x;
    float _S823 = _S821.y;
    float _S824 = _S821.z;
    float inv_norm_19 = (F32_rsqrt((_S822 * _S822 + _S823 * _S823 + _S824 * _S824)));
    float x_21 = _S822 * inv_norm_19;
    float y_19 = _S823 * inv_norm_19;
    float z_18 = _S824 * inv_norm_19;
    float _S825 = - y_19;
    float * _S826 = coeffs_25 + int(0);
    float * _S827 = coeffs_25 + int(3);
    float * _S828 = coeffs_25 + int(6);
    float z2_7 = z_18 * z_18;
    float fTmp0B_13 = -1.09254848957061768f * z_18;
    float fC1_7 = x_21 * x_21 - y_19 * y_19;
    float _S829 = 2.0f * x_21;
    float fS1_7 = _S829 * y_19;
    float pSH6_11 = 0.94617468118667603f * z2_7 - 0.31539157032966614f;
    float pSH7_10 = fTmp0B_13 * x_21;
    float pSH5_10 = fTmp0B_13 * y_19;
    float pSH8_10 = 0.54627424478530884f * fC1_7;
    float pSH4_10 = 0.54627424478530884f * fS1_7;
    float * _S830 = coeffs_25 + int(9);
    float * _S831 = coeffs_25 + int(12);
    float * _S832 = coeffs_25 + int(15);
    float * _S833 = coeffs_25 + int(18);
    float * _S834 = coeffs_25 + int(21);
    float fTmp0C_7 = -2.28522896766662598f * z2_7 + 0.4570457935333252f;
    float fTmp1B_7 = 1.44530570507049561f * z_18;
    float pSH12_6 = z_18 * (1.86588168144226074f * z2_7 - 1.11952900886535645f);
    float pSH13_5 = fTmp0C_7 * x_21;
    float pSH11_5 = fTmp0C_7 * y_19;
    float pSH14_5 = fTmp1B_7 * fC1_7;
    float pSH10_5 = fTmp1B_7 * fS1_7;
    float pSH15_5 = -0.59004360437393188f * (x_21 * fC1_7 - y_19 * fS1_7);
    float pSH9_5 = -0.59004360437393188f * (x_21 * fS1_7 + y_19 * fC1_7);
    float * _S835 = coeffs_25 + int(24);
    float * _S836 = coeffs_25 + int(27);
    float * _S837 = coeffs_25 + int(30);
    float * _S838 = coeffs_25 + int(33);
    float * _S839 = coeffs_25 + int(36);
    float * _S840 = coeffs_25 + int(39);
    float * _S841 = coeffs_25 + int(42);
    float * _S842 = coeffs_25 + int(1);
    float * _S843 = coeffs_25 + int(4);
    float * _S844 = coeffs_25 + int(7);
    float * _S845 = coeffs_25 + int(10);
    float * _S846 = coeffs_25 + int(13);
    float * _S847 = coeffs_25 + int(16);
    float * _S848 = coeffs_25 + int(19);
    float * _S849 = coeffs_25 + int(22);
    float * _S850 = coeffs_25 + int(25);
    float * _S851 = coeffs_25 + int(28);
    float * _S852 = coeffs_25 + int(31);
    float * _S853 = coeffs_25 + int(34);
    float * _S854 = coeffs_25 + int(37);
    float * _S855 = coeffs_25 + int(40);
    float * _S856 = coeffs_25 + int(43);
    float * _S857 = coeffs_25 + int(2);
    float * _S858 = coeffs_25 + int(5);
    float * _S859 = coeffs_25 + int(8);
    float * _S860 = coeffs_25 + int(11);
    float * _S861 = coeffs_25 + int(14);
    float * _S862 = coeffs_25 + int(17);
    float * _S863 = coeffs_25 + int(20);
    float * _S864 = coeffs_25 + int(23);
    float * _S865 = coeffs_25 + int(26);
    float * _S866 = coeffs_25 + int(29);
    float * _S867 = coeffs_25 + int(32);
    float * _S868 = coeffs_25 + int(35);
    float * _S869 = coeffs_25 + int(38);
    float * _S870 = coeffs_25 + int(41);
    float * _S871 = coeffs_25 + int(44);
    float3  _S872 = v_colors_16 * make_float3 (float((0.282094806432724f * coeff_dc_25.x + 0.48860251903533936f * (_S825 * *_S826 + z_18 * *_S827 - x_21 * *_S828) + (pSH4_10 * *_S830 + pSH5_10 * *_S831 + pSH6_11 * *_S832 + pSH7_10 * *_S833 + pSH8_10 * *_S834) + (pSH9_5 * *_S835 + pSH10_5 * *_S836 + pSH11_5 * *_S837 + pSH12_6 * *_S838 + pSH13_5 * *_S839 + pSH14_5 * *_S840 + pSH15_5 * *_S841)) >= -0.5f), float((0.282094806432724f * coeff_dc_25.y + 0.48860251903533936f * (_S825 * *_S842 + z_18 * *_S843 - x_21 * *_S844) + (pSH4_10 * *_S845 + pSH5_10 * *_S846 + pSH6_11 * *_S847 + pSH7_10 * *_S848 + pSH8_10 * *_S849) + (pSH9_5 * *_S850 + pSH10_5 * *_S851 + pSH11_5 * *_S852 + pSH12_6 * *_S853 + pSH13_5 * *_S854 + pSH14_5 * *_S855 + pSH15_5 * *_S856)) >= -0.5f), float((0.282094806432724f * coeff_dc_25.z + 0.48860251903533936f * (_S825 * *_S857 + z_18 * *_S858 - x_21 * *_S859) + (pSH4_10 * *_S860 + pSH5_10 * *_S861 + pSH6_11 * *_S862 + pSH7_10 * *_S863 + pSH8_10 * *_S864) + (pSH9_5 * *_S865 + pSH10_5 * *_S866 + pSH11_5 * *_S867 + pSH12_6 * *_S868 + pSH13_5 * *_S869 + pSH14_5 * *_S870 + pSH15_5 * *_S871)) >= -0.5f));
    float _S873 = _S872.x;
    *&(v_coeff_dc_16->x) = *&(v_coeff_dc_16->x) + 0.282094806432724f * _S873;
    float * _S874 = v_coeffs_16 + int(0);
    float _S875 = -0.48860251903533936f * y_19;
    *_S874 = *_S874 + _S875 * _S873;
    float * _S876 = v_coeffs_16 + int(3);
    float _S877 = 0.48860251903533936f * z_18;
    *_S876 = *_S876 + _S877 * _S873;
    float * _S878 = v_coeffs_16 + int(6);
    float _S879 = -0.48860251903533936f * x_21;
    *_S878 = *_S878 + _S879 * _S873;
    float _S880 = -0.48860251903533936f * *_S828 * _S873;
    float _S881 = -0.48860251903533936f * *_S826 * _S873;
    float _S882 = 0.48860251903533936f * *_S827 * _S873;
    float * _S883 = v_coeffs_16 + int(9);
    *_S883 = *_S883 + pSH4_10 * _S873;
    float * _S884 = v_coeffs_16 + int(12);
    *_S884 = *_S884 + pSH5_10 * _S873;
    float * _S885 = v_coeffs_16 + int(15);
    *_S885 = *_S885 + pSH6_11 * _S873;
    float * _S886 = v_coeffs_16 + int(18);
    *_S886 = *_S886 + pSH7_10 * _S873;
    float * _S887 = v_coeffs_16 + int(21);
    *_S887 = *_S887 + pSH8_10 * _S873;
    float fC1_y_4 = -2.0f * y_19;
    float fS1_x_4 = 2.0f * y_19;
    float pSH6_z_4 = 1.89234936237335205f * z_18;
    float pSH7_z_2 = -1.09254848957061768f * x_21;
    float pSH5_z_2 = -1.09254848957061768f * y_19;
    float pSH8_x_8 = 0.54627424478530884f * _S829;
    float pSH8_y_2 = 0.54627424478530884f * fC1_y_4;
    float pSH4_x_2 = 0.54627424478530884f * fS1_x_4;
    float v_x_6 = _S880 + _S873 * (pSH4_x_2 * *_S830 + pSH8_x_8 * *_S834 + fTmp0B_13 * *_S833);
    float v_y_6 = _S881 + _S873 * (pSH8_x_8 * *_S830 + pSH8_y_2 * *_S834 + fTmp0B_13 * *_S831);
    float v_z_6 = _S882 + _S873 * (pSH6_z_4 * *_S832 + pSH7_z_2 * *_S833 + pSH5_z_2 * *_S831);
    float * _S888 = v_coeffs_16 + int(24);
    *_S888 = *_S888 + pSH9_5 * _S873;
    float * _S889 = v_coeffs_16 + int(27);
    *_S889 = *_S889 + pSH10_5 * _S873;
    float * _S890 = v_coeffs_16 + int(30);
    *_S890 = *_S890 + pSH11_5 * _S873;
    float * _S891 = v_coeffs_16 + int(33);
    *_S891 = *_S891 + pSH12_6 * _S873;
    float * _S892 = v_coeffs_16 + int(36);
    *_S892 = *_S892 + pSH13_5 * _S873;
    float * _S893 = v_coeffs_16 + int(39);
    *_S893 = *_S893 + pSH14_5 * _S873;
    float * _S894 = v_coeffs_16 + int(42);
    *_S894 = *_S894 + pSH15_5 * _S873;
    float fTmp0C_z_4 = -4.57045793533325195f * z_18;
    float _S895 = x_21 * _S829;
    float _S896 = y_19 * _S829;
    float pSH12_z_2 = 5.59764480590820312f * z2_7 - 1.11952900886535645f;
    float pSH13_z_0 = fTmp0C_z_4 * x_21;
    float pSH11_z_0 = fTmp0C_z_4 * y_19;
    float pSH14_x_4 = fTmp1B_7 * _S829;
    float pSH14_y_0 = fTmp1B_7 * fC1_y_4;
    float pSH14_z_0 = 1.44530570507049561f * fC1_7;
    float pSH10_x_0 = fTmp1B_7 * fS1_x_4;
    float pSH10_z_0 = 1.44530570507049561f * fS1_7;
    float pSH15_x_0 = -0.59004360437393188f * (fC1_7 + _S895 - y_19 * fS1_x_4);
    float pSH15_y_0 = -0.59004360437393188f * (x_21 * fC1_y_4 - fS1_7 - _S896);
    float pSH9_x_0 = -0.59004360437393188f * (fS1_7 + x_21 * fS1_x_4 + _S896);
    float pSH9_y_0 = -0.59004360437393188f * (_S895 + fC1_7 + y_19 * fC1_y_4);
    float3  dir_n_12 = make_float3 (x_21, y_19, z_18);
    float3  v_dir_n_20 = make_float3 (v_x_6 + _S873 * (pSH9_x_0 * *_S835 + pSH15_x_0 * *_S841 + pSH10_x_0 * *_S836 + pSH14_x_4 * *_S840 + fTmp0C_7 * *_S839), v_y_6 + _S873 * (pSH9_y_0 * *_S835 + pSH15_y_0 * *_S841 + pSH14_x_4 * *_S836 + pSH14_y_0 * *_S840 + fTmp0C_7 * *_S837), v_z_6 + _S873 * (pSH12_z_2 * *_S838 + pSH13_z_0 * *_S839 + pSH11_z_0 * *_S837 + pSH14_z_0 * *_S840 + pSH10_z_0 * *_S836));
    float3  _S897 = (v_dir_n_20 - make_float3 (dot_0(v_dir_n_20, dir_n_12)) * dir_n_12) * make_float3 (inv_norm_19);
    float _S898 = _S872.y;
    *&(v_coeff_dc_16->y) = *&(v_coeff_dc_16->y) + 0.282094806432724f * _S898;
    float * _S899 = v_coeffs_16 + int(1);
    *_S899 = *_S899 + _S875 * _S898;
    float * _S900 = v_coeffs_16 + int(4);
    *_S900 = *_S900 + _S877 * _S898;
    float * _S901 = v_coeffs_16 + int(7);
    *_S901 = *_S901 + _S879 * _S898;
    float _S902 = -0.48860251903533936f * *_S844 * _S898;
    float _S903 = -0.48860251903533936f * *_S842 * _S898;
    float _S904 = 0.48860251903533936f * *_S843 * _S898;
    float * _S905 = v_coeffs_16 + int(10);
    *_S905 = *_S905 + pSH4_10 * _S898;
    float * _S906 = v_coeffs_16 + int(13);
    *_S906 = *_S906 + pSH5_10 * _S898;
    float * _S907 = v_coeffs_16 + int(16);
    *_S907 = *_S907 + pSH6_11 * _S898;
    float * _S908 = v_coeffs_16 + int(19);
    *_S908 = *_S908 + pSH7_10 * _S898;
    float * _S909 = v_coeffs_16 + int(22);
    *_S909 = *_S909 + pSH8_10 * _S898;
    float v_x_7 = _S902 + _S898 * (pSH4_x_2 * *_S845 + pSH8_x_8 * *_S849 + fTmp0B_13 * *_S848);
    float v_y_7 = _S903 + _S898 * (pSH8_x_8 * *_S845 + pSH8_y_2 * *_S849 + fTmp0B_13 * *_S846);
    float v_z_7 = _S904 + _S898 * (pSH6_z_4 * *_S847 + pSH7_z_2 * *_S848 + pSH5_z_2 * *_S846);
    float * _S910 = v_coeffs_16 + int(25);
    *_S910 = *_S910 + pSH9_5 * _S898;
    float * _S911 = v_coeffs_16 + int(28);
    *_S911 = *_S911 + pSH10_5 * _S898;
    float * _S912 = v_coeffs_16 + int(31);
    *_S912 = *_S912 + pSH11_5 * _S898;
    float * _S913 = v_coeffs_16 + int(34);
    *_S913 = *_S913 + pSH12_6 * _S898;
    float * _S914 = v_coeffs_16 + int(37);
    *_S914 = *_S914 + pSH13_5 * _S898;
    float * _S915 = v_coeffs_16 + int(40);
    *_S915 = *_S915 + pSH14_5 * _S898;
    float * _S916 = v_coeffs_16 + int(43);
    *_S916 = *_S916 + pSH15_5 * _S898;
    float3  v_dir_n_21 = make_float3 (v_x_7 + _S898 * (pSH9_x_0 * *_S850 + pSH15_x_0 * *_S856 + pSH10_x_0 * *_S851 + pSH14_x_4 * *_S855 + fTmp0C_7 * *_S854), v_y_7 + _S898 * (pSH9_y_0 * *_S850 + pSH15_y_0 * *_S856 + pSH14_x_4 * *_S851 + pSH14_y_0 * *_S855 + fTmp0C_7 * *_S852), v_z_7 + _S898 * (pSH12_z_2 * *_S853 + pSH13_z_0 * *_S854 + pSH11_z_0 * *_S852 + pSH14_z_0 * *_S855 + pSH10_z_0 * *_S851));
    float3  v_viewdir_12 = _S897 + (v_dir_n_21 - make_float3 (dot_0(v_dir_n_21, dir_n_12)) * dir_n_12) * make_float3 (inv_norm_19);
    float _S917 = _S872.z;
    *&(v_coeff_dc_16->z) = *&(v_coeff_dc_16->z) + 0.282094806432724f * _S917;
    float * _S918 = v_coeffs_16 + int(2);
    *_S918 = *_S918 + _S875 * _S917;
    float * _S919 = v_coeffs_16 + int(5);
    *_S919 = *_S919 + _S877 * _S917;
    float * _S920 = v_coeffs_16 + int(8);
    *_S920 = *_S920 + _S879 * _S917;
    float _S921 = -0.48860251903533936f * *_S859 * _S917;
    float _S922 = -0.48860251903533936f * *_S857 * _S917;
    float _S923 = 0.48860251903533936f * *_S858 * _S917;
    float * _S924 = v_coeffs_16 + int(11);
    *_S924 = *_S924 + pSH4_10 * _S917;
    float * _S925 = v_coeffs_16 + int(14);
    *_S925 = *_S925 + pSH5_10 * _S917;
    float * _S926 = v_coeffs_16 + int(17);
    *_S926 = *_S926 + pSH6_11 * _S917;
    float * _S927 = v_coeffs_16 + int(20);
    *_S927 = *_S927 + pSH7_10 * _S917;
    float * _S928 = v_coeffs_16 + int(23);
    *_S928 = *_S928 + pSH8_10 * _S917;
    float v_x_8 = _S921 + _S917 * (pSH4_x_2 * *_S860 + pSH8_x_8 * *_S864 + fTmp0B_13 * *_S863);
    float v_y_8 = _S922 + _S917 * (pSH8_x_8 * *_S860 + pSH8_y_2 * *_S864 + fTmp0B_13 * *_S861);
    float v_z_8 = _S923 + _S917 * (pSH6_z_4 * *_S862 + pSH7_z_2 * *_S863 + pSH5_z_2 * *_S861);
    float * _S929 = v_coeffs_16 + int(26);
    *_S929 = *_S929 + pSH9_5 * _S917;
    float * _S930 = v_coeffs_16 + int(29);
    *_S930 = *_S930 + pSH10_5 * _S917;
    float * _S931 = v_coeffs_16 + int(32);
    *_S931 = *_S931 + pSH11_5 * _S917;
    float * _S932 = v_coeffs_16 + int(35);
    *_S932 = *_S932 + pSH12_6 * _S917;
    float * _S933 = v_coeffs_16 + int(38);
    *_S933 = *_S933 + pSH13_5 * _S917;
    float * _S934 = v_coeffs_16 + int(41);
    *_S934 = *_S934 + pSH14_5 * _S917;
    float * _S935 = v_coeffs_16 + int(44);
    *_S935 = *_S935 + pSH15_5 * _S917;
    float3  v_dir_n_22 = make_float3 (v_x_8 + _S917 * (pSH9_x_0 * *_S865 + pSH15_x_0 * *_S871 + pSH10_x_0 * *_S866 + pSH14_x_4 * *_S870 + fTmp0C_7 * *_S869), v_y_8 + _S917 * (pSH9_y_0 * *_S865 + pSH15_y_0 * *_S871 + pSH14_x_4 * *_S866 + pSH14_y_0 * *_S870 + fTmp0C_7 * *_S867), v_z_8 + _S917 * (pSH12_z_2 * *_S868 + pSH13_z_0 * *_S869 + pSH11_z_0 * *_S867 + pSH14_z_0 * *_S870 + pSH10_z_0 * *_S866));
    float3  v_viewdir_13 = v_viewdir_12 + (v_dir_n_22 - make_float3 (dot_0(v_dir_n_22, dir_n_12)) * dir_n_12) * make_float3 (inv_norm_19);
    Matrix<float, 3, 3>  _S936 = makeMatrix<float, 3, 3> (0.0f);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S937;
    (&_S937)->primal_0 = _S820;
    (&_S937)->differential_0 = _S936;
    float3  _S938 = make_float3 (0.0f);
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S939;
    (&_S939)->primal_0 = t_25;
    (&_S939)->differential_0 = _S938;
    s_bwd_prop_mul_0(&_S937, &_S939, v_viewdir_13);
    Matrix<float, 3, 3>  _S940 = transpose_0(_S937.differential_0);
    *v_mean_16 = *v_mean_16 + v_viewdir_13;
    *v_R_16 = *v_R_16 + _S940;
    *v_t_16 = *v_t_16 + _S939.differential_0;
    return;
}

inline __device__ void sh3_to_color_vjp_atomic(float3  mean_26, Matrix<float, 3, 3>  R_26, float3  t_26, float3  coeff_dc_26, float * coeffs_26, float3  v_colors_17, float3  * v_coeff_dc_17, float * v_coeffs_17, float3  * v_mean_17, Matrix<float, 3, 3>  * v_R_17, float3  * v_t_17)
{
    Matrix<float, 3, 3>  _S941 = transpose_0(R_26);
    float3  _S942 = mean_26 + mul_0(_S941, t_26);
    float _S943 = _S942.x;
    float _S944 = _S942.y;
    float _S945 = _S942.z;
    float inv_norm_20 = (F32_rsqrt((_S943 * _S943 + _S944 * _S944 + _S945 * _S945)));
    float x_22 = _S943 * inv_norm_20;
    float y_20 = _S944 * inv_norm_20;
    float z_19 = _S945 * inv_norm_20;
    float _S946 = - y_20;
    float * _S947 = coeffs_26 + int(0);
    float * _S948 = coeffs_26 + int(3);
    float * _S949 = coeffs_26 + int(6);
    float z2_8 = z_19 * z_19;
    float fTmp0B_14 = -1.09254848957061768f * z_19;
    float fC1_8 = x_22 * x_22 - y_20 * y_20;
    float _S950 = 2.0f * x_22;
    float fS1_8 = _S950 * y_20;
    float pSH6_12 = 0.94617468118667603f * z2_8 - 0.31539157032966614f;
    float pSH7_11 = fTmp0B_14 * x_22;
    float pSH5_11 = fTmp0B_14 * y_20;
    float pSH8_11 = 0.54627424478530884f * fC1_8;
    float pSH4_11 = 0.54627424478530884f * fS1_8;
    float * _S951 = coeffs_26 + int(9);
    float * _S952 = coeffs_26 + int(12);
    float * _S953 = coeffs_26 + int(15);
    float * _S954 = coeffs_26 + int(18);
    float * _S955 = coeffs_26 + int(21);
    float fTmp0C_8 = -2.28522896766662598f * z2_8 + 0.4570457935333252f;
    float fTmp1B_8 = 1.44530570507049561f * z_19;
    float pSH12_7 = z_19 * (1.86588168144226074f * z2_8 - 1.11952900886535645f);
    float pSH13_6 = fTmp0C_8 * x_22;
    float pSH11_6 = fTmp0C_8 * y_20;
    float pSH14_6 = fTmp1B_8 * fC1_8;
    float pSH10_6 = fTmp1B_8 * fS1_8;
    float pSH15_6 = -0.59004360437393188f * (x_22 * fC1_8 - y_20 * fS1_8);
    float pSH9_6 = -0.59004360437393188f * (x_22 * fS1_8 + y_20 * fC1_8);
    float * _S956 = coeffs_26 + int(24);
    float * _S957 = coeffs_26 + int(27);
    float * _S958 = coeffs_26 + int(30);
    float * _S959 = coeffs_26 + int(33);
    float * _S960 = coeffs_26 + int(36);
    float * _S961 = coeffs_26 + int(39);
    float * _S962 = coeffs_26 + int(42);
    float * _S963 = coeffs_26 + int(1);
    float * _S964 = coeffs_26 + int(4);
    float * _S965 = coeffs_26 + int(7);
    float * _S966 = coeffs_26 + int(10);
    float * _S967 = coeffs_26 + int(13);
    float * _S968 = coeffs_26 + int(16);
    float * _S969 = coeffs_26 + int(19);
    float * _S970 = coeffs_26 + int(22);
    float * _S971 = coeffs_26 + int(25);
    float * _S972 = coeffs_26 + int(28);
    float * _S973 = coeffs_26 + int(31);
    float * _S974 = coeffs_26 + int(34);
    float * _S975 = coeffs_26 + int(37);
    float * _S976 = coeffs_26 + int(40);
    float * _S977 = coeffs_26 + int(43);
    float * _S978 = coeffs_26 + int(2);
    float * _S979 = coeffs_26 + int(5);
    float * _S980 = coeffs_26 + int(8);
    float * _S981 = coeffs_26 + int(11);
    float * _S982 = coeffs_26 + int(14);
    float * _S983 = coeffs_26 + int(17);
    float * _S984 = coeffs_26 + int(20);
    float * _S985 = coeffs_26 + int(23);
    float * _S986 = coeffs_26 + int(26);
    float * _S987 = coeffs_26 + int(29);
    float * _S988 = coeffs_26 + int(32);
    float * _S989 = coeffs_26 + int(35);
    float * _S990 = coeffs_26 + int(38);
    float * _S991 = coeffs_26 + int(41);
    float * _S992 = coeffs_26 + int(44);
    float3  _S993 = v_colors_17 * make_float3 (float((0.282094806432724f * coeff_dc_26.x + 0.48860251903533936f * (_S946 * *_S947 + z_19 * *_S948 - x_22 * *_S949) + (pSH4_11 * *_S951 + pSH5_11 * *_S952 + pSH6_12 * *_S953 + pSH7_11 * *_S954 + pSH8_11 * *_S955) + (pSH9_6 * *_S956 + pSH10_6 * *_S957 + pSH11_6 * *_S958 + pSH12_7 * *_S959 + pSH13_6 * *_S960 + pSH14_6 * *_S961 + pSH15_6 * *_S962)) >= -0.5f), float((0.282094806432724f * coeff_dc_26.y + 0.48860251903533936f * (_S946 * *_S963 + z_19 * *_S964 - x_22 * *_S965) + (pSH4_11 * *_S966 + pSH5_11 * *_S967 + pSH6_12 * *_S968 + pSH7_11 * *_S969 + pSH8_11 * *_S970) + (pSH9_6 * *_S971 + pSH10_6 * *_S972 + pSH11_6 * *_S973 + pSH12_7 * *_S974 + pSH13_6 * *_S975 + pSH14_6 * *_S976 + pSH15_6 * *_S977)) >= -0.5f), float((0.282094806432724f * coeff_dc_26.z + 0.48860251903533936f * (_S946 * *_S978 + z_19 * *_S979 - x_22 * *_S980) + (pSH4_11 * *_S981 + pSH5_11 * *_S982 + pSH6_12 * *_S983 + pSH7_11 * *_S984 + pSH8_11 * *_S985) + (pSH9_6 * *_S986 + pSH10_6 * *_S987 + pSH11_6 * *_S988 + pSH12_7 * *_S989 + pSH13_6 * *_S990 + pSH14_6 * *_S991 + pSH15_6 * *_S992)) >= -0.5f));
    float _S994 = _S993.x;
    *&(v_coeff_dc_17->x) = *&(v_coeff_dc_17->x) + 0.282094806432724f * _S994;
    float _S995 = -0.48860251903533936f * y_20;
    float temp_83 = _S995 * _S994;
    bool _S996;
    if((F32_isfinite((temp_83))))
    {
        _S996 = temp_83 != 0.0f;
    }
    else
    {
        _S996 = false;
    }
    if(_S996)
    {
        float _S997 = atomicAdd(v_coeffs_17 + int(0), temp_83);
    }
    float _S998 = 0.48860251903533936f * z_19;
    float temp_84 = _S998 * _S994;
    if((F32_isfinite((temp_84))))
    {
        _S996 = temp_84 != 0.0f;
    }
    else
    {
        _S996 = false;
    }
    if(_S996)
    {
        float _S999 = atomicAdd(v_coeffs_17 + int(3), temp_84);
    }
    float _S1000 = -0.48860251903533936f * x_22;
    float temp_85 = _S1000 * _S994;
    if((F32_isfinite((temp_85))))
    {
        _S996 = temp_85 != 0.0f;
    }
    else
    {
        _S996 = false;
    }
    if(_S996)
    {
        float _S1001 = atomicAdd(v_coeffs_17 + int(6), temp_85);
    }
    float _S1002 = -0.48860251903533936f * *_S949 * _S994;
    float _S1003 = -0.48860251903533936f * *_S947 * _S994;
    float _S1004 = 0.48860251903533936f * *_S948 * _S994;
    float temp_86 = pSH4_11 * _S994;
    if((F32_isfinite((temp_86))))
    {
        _S996 = temp_86 != 0.0f;
    }
    else
    {
        _S996 = false;
    }
    if(_S996)
    {
        float _S1005 = atomicAdd(v_coeffs_17 + int(9), temp_86);
    }
    float temp_87 = pSH5_11 * _S994;
    if((F32_isfinite((temp_87))))
    {
        _S996 = temp_87 != 0.0f;
    }
    else
    {
        _S996 = false;
    }
    if(_S996)
    {
        float _S1006 = atomicAdd(v_coeffs_17 + int(12), temp_87);
    }
    float temp_88 = pSH6_12 * _S994;
    if((F32_isfinite((temp_88))))
    {
        _S996 = temp_88 != 0.0f;
    }
    else
    {
        _S996 = false;
    }
    if(_S996)
    {
        float _S1007 = atomicAdd(v_coeffs_17 + int(15), temp_88);
    }
    float temp_89 = pSH7_11 * _S994;
    if((F32_isfinite((temp_89))))
    {
        _S996 = temp_89 != 0.0f;
    }
    else
    {
        _S996 = false;
    }
    if(_S996)
    {
        float _S1008 = atomicAdd(v_coeffs_17 + int(18), temp_89);
    }
    float temp_90 = pSH8_11 * _S994;
    if((F32_isfinite((temp_90))))
    {
        _S996 = temp_90 != 0.0f;
    }
    else
    {
        _S996 = false;
    }
    if(_S996)
    {
        float _S1009 = atomicAdd(v_coeffs_17 + int(21), temp_90);
    }
    float fC1_y_5 = -2.0f * y_20;
    float fS1_x_5 = 2.0f * y_20;
    float pSH6_z_5 = 1.89234936237335205f * z_19;
    float pSH7_z_3 = -1.09254848957061768f * x_22;
    float pSH5_z_3 = -1.09254848957061768f * y_20;
    float pSH8_x_9 = 0.54627424478530884f * _S950;
    float pSH8_y_3 = 0.54627424478530884f * fC1_y_5;
    float pSH4_x_3 = 0.54627424478530884f * fS1_x_5;
    float v_x_9 = _S1002 + _S994 * (pSH4_x_3 * *_S951 + pSH8_x_9 * *_S955 + fTmp0B_14 * *_S954);
    float v_y_9 = _S1003 + _S994 * (pSH8_x_9 * *_S951 + pSH8_y_3 * *_S955 + fTmp0B_14 * *_S952);
    float v_z_9 = _S1004 + _S994 * (pSH6_z_5 * *_S953 + pSH7_z_3 * *_S954 + pSH5_z_3 * *_S952);
    float temp_91 = pSH9_6 * _S994;
    if((F32_isfinite((temp_91))))
    {
        _S996 = temp_91 != 0.0f;
    }
    else
    {
        _S996 = false;
    }
    if(_S996)
    {
        float _S1010 = atomicAdd(v_coeffs_17 + int(24), temp_91);
    }
    float temp_92 = pSH10_6 * _S994;
    if((F32_isfinite((temp_92))))
    {
        _S996 = temp_92 != 0.0f;
    }
    else
    {
        _S996 = false;
    }
    if(_S996)
    {
        float _S1011 = atomicAdd(v_coeffs_17 + int(27), temp_92);
    }
    float temp_93 = pSH11_6 * _S994;
    if((F32_isfinite((temp_93))))
    {
        _S996 = temp_93 != 0.0f;
    }
    else
    {
        _S996 = false;
    }
    if(_S996)
    {
        float _S1012 = atomicAdd(v_coeffs_17 + int(30), temp_93);
    }
    float temp_94 = pSH12_7 * _S994;
    if((F32_isfinite((temp_94))))
    {
        _S996 = temp_94 != 0.0f;
    }
    else
    {
        _S996 = false;
    }
    if(_S996)
    {
        float _S1013 = atomicAdd(v_coeffs_17 + int(33), temp_94);
    }
    float temp_95 = pSH13_6 * _S994;
    if((F32_isfinite((temp_95))))
    {
        _S996 = temp_95 != 0.0f;
    }
    else
    {
        _S996 = false;
    }
    if(_S996)
    {
        float _S1014 = atomicAdd(v_coeffs_17 + int(36), temp_95);
    }
    float temp_96 = pSH14_6 * _S994;
    if((F32_isfinite((temp_96))))
    {
        _S996 = temp_96 != 0.0f;
    }
    else
    {
        _S996 = false;
    }
    if(_S996)
    {
        float _S1015 = atomicAdd(v_coeffs_17 + int(39), temp_96);
    }
    float temp_97 = pSH15_6 * _S994;
    if((F32_isfinite((temp_97))))
    {
        _S996 = temp_97 != 0.0f;
    }
    else
    {
        _S996 = false;
    }
    if(_S996)
    {
        float _S1016 = atomicAdd(v_coeffs_17 + int(42), temp_97);
    }
    float fTmp0C_z_5 = -4.57045793533325195f * z_19;
    float _S1017 = x_22 * _S950;
    float _S1018 = y_20 * _S950;
    float pSH12_z_3 = 5.59764480590820312f * z2_8 - 1.11952900886535645f;
    float pSH13_z_1 = fTmp0C_z_5 * x_22;
    float pSH11_z_1 = fTmp0C_z_5 * y_20;
    float pSH14_x_5 = fTmp1B_8 * _S950;
    float pSH14_y_1 = fTmp1B_8 * fC1_y_5;
    float pSH14_z_1 = 1.44530570507049561f * fC1_8;
    float pSH10_x_1 = fTmp1B_8 * fS1_x_5;
    float pSH10_z_1 = 1.44530570507049561f * fS1_8;
    float pSH15_x_1 = -0.59004360437393188f * (fC1_8 + _S1017 - y_20 * fS1_x_5);
    float pSH15_y_1 = -0.59004360437393188f * (x_22 * fC1_y_5 - fS1_8 - _S1018);
    float pSH9_x_1 = -0.59004360437393188f * (fS1_8 + x_22 * fS1_x_5 + _S1018);
    float pSH9_y_1 = -0.59004360437393188f * (_S1017 + fC1_8 + y_20 * fC1_y_5);
    float3  dir_n_13 = make_float3 (x_22, y_20, z_19);
    float3  v_dir_n_23 = make_float3 (v_x_9 + _S994 * (pSH9_x_1 * *_S956 + pSH15_x_1 * *_S962 + pSH10_x_1 * *_S957 + pSH14_x_5 * *_S961 + fTmp0C_8 * *_S960), v_y_9 + _S994 * (pSH9_y_1 * *_S956 + pSH15_y_1 * *_S962 + pSH14_x_5 * *_S957 + pSH14_y_1 * *_S961 + fTmp0C_8 * *_S958), v_z_9 + _S994 * (pSH12_z_3 * *_S959 + pSH13_z_1 * *_S960 + pSH11_z_1 * *_S958 + pSH14_z_1 * *_S961 + pSH10_z_1 * *_S957));
    float3  _S1019 = (v_dir_n_23 - make_float3 (dot_0(v_dir_n_23, dir_n_13)) * dir_n_13) * make_float3 (inv_norm_20);
    float _S1020 = _S993.y;
    *&(v_coeff_dc_17->y) = *&(v_coeff_dc_17->y) + 0.282094806432724f * _S1020;
    float temp_98 = _S995 * _S1020;
    if((F32_isfinite((temp_98))))
    {
        _S996 = temp_98 != 0.0f;
    }
    else
    {
        _S996 = false;
    }
    if(_S996)
    {
        float _S1021 = atomicAdd(v_coeffs_17 + int(1), temp_98);
    }
    float temp_99 = _S998 * _S1020;
    if((F32_isfinite((temp_99))))
    {
        _S996 = temp_99 != 0.0f;
    }
    else
    {
        _S996 = false;
    }
    if(_S996)
    {
        float _S1022 = atomicAdd(v_coeffs_17 + int(4), temp_99);
    }
    float temp_100 = _S1000 * _S1020;
    if((F32_isfinite((temp_100))))
    {
        _S996 = temp_100 != 0.0f;
    }
    else
    {
        _S996 = false;
    }
    if(_S996)
    {
        float _S1023 = atomicAdd(v_coeffs_17 + int(7), temp_100);
    }
    float _S1024 = -0.48860251903533936f * *_S965 * _S1020;
    float _S1025 = -0.48860251903533936f * *_S963 * _S1020;
    float _S1026 = 0.48860251903533936f * *_S964 * _S1020;
    float temp_101 = pSH4_11 * _S1020;
    if((F32_isfinite((temp_101))))
    {
        _S996 = temp_101 != 0.0f;
    }
    else
    {
        _S996 = false;
    }
    if(_S996)
    {
        float _S1027 = atomicAdd(v_coeffs_17 + int(10), temp_101);
    }
    float temp_102 = pSH5_11 * _S1020;
    if((F32_isfinite((temp_102))))
    {
        _S996 = temp_102 != 0.0f;
    }
    else
    {
        _S996 = false;
    }
    if(_S996)
    {
        float _S1028 = atomicAdd(v_coeffs_17 + int(13), temp_102);
    }
    float temp_103 = pSH6_12 * _S1020;
    if((F32_isfinite((temp_103))))
    {
        _S996 = temp_103 != 0.0f;
    }
    else
    {
        _S996 = false;
    }
    if(_S996)
    {
        float _S1029 = atomicAdd(v_coeffs_17 + int(16), temp_103);
    }
    float temp_104 = pSH7_11 * _S1020;
    if((F32_isfinite((temp_104))))
    {
        _S996 = temp_104 != 0.0f;
    }
    else
    {
        _S996 = false;
    }
    if(_S996)
    {
        float _S1030 = atomicAdd(v_coeffs_17 + int(19), temp_104);
    }
    float temp_105 = pSH8_11 * _S1020;
    if((F32_isfinite((temp_105))))
    {
        _S996 = temp_105 != 0.0f;
    }
    else
    {
        _S996 = false;
    }
    if(_S996)
    {
        float _S1031 = atomicAdd(v_coeffs_17 + int(22), temp_105);
    }
    float v_x_10 = _S1024 + _S1020 * (pSH4_x_3 * *_S966 + pSH8_x_9 * *_S970 + fTmp0B_14 * *_S969);
    float v_y_10 = _S1025 + _S1020 * (pSH8_x_9 * *_S966 + pSH8_y_3 * *_S970 + fTmp0B_14 * *_S967);
    float v_z_10 = _S1026 + _S1020 * (pSH6_z_5 * *_S968 + pSH7_z_3 * *_S969 + pSH5_z_3 * *_S967);
    float temp_106 = pSH9_6 * _S1020;
    if((F32_isfinite((temp_106))))
    {
        _S996 = temp_106 != 0.0f;
    }
    else
    {
        _S996 = false;
    }
    if(_S996)
    {
        float _S1032 = atomicAdd(v_coeffs_17 + int(25), temp_106);
    }
    float temp_107 = pSH10_6 * _S1020;
    if((F32_isfinite((temp_107))))
    {
        _S996 = temp_107 != 0.0f;
    }
    else
    {
        _S996 = false;
    }
    if(_S996)
    {
        float _S1033 = atomicAdd(v_coeffs_17 + int(28), temp_107);
    }
    float temp_108 = pSH11_6 * _S1020;
    if((F32_isfinite((temp_108))))
    {
        _S996 = temp_108 != 0.0f;
    }
    else
    {
        _S996 = false;
    }
    if(_S996)
    {
        float _S1034 = atomicAdd(v_coeffs_17 + int(31), temp_108);
    }
    float temp_109 = pSH12_7 * _S1020;
    if((F32_isfinite((temp_109))))
    {
        _S996 = temp_109 != 0.0f;
    }
    else
    {
        _S996 = false;
    }
    if(_S996)
    {
        float _S1035 = atomicAdd(v_coeffs_17 + int(34), temp_109);
    }
    float temp_110 = pSH13_6 * _S1020;
    if((F32_isfinite((temp_110))))
    {
        _S996 = temp_110 != 0.0f;
    }
    else
    {
        _S996 = false;
    }
    if(_S996)
    {
        float _S1036 = atomicAdd(v_coeffs_17 + int(37), temp_110);
    }
    float temp_111 = pSH14_6 * _S1020;
    if((F32_isfinite((temp_111))))
    {
        _S996 = temp_111 != 0.0f;
    }
    else
    {
        _S996 = false;
    }
    if(_S996)
    {
        float _S1037 = atomicAdd(v_coeffs_17 + int(40), temp_111);
    }
    float temp_112 = pSH15_6 * _S1020;
    if((F32_isfinite((temp_112))))
    {
        _S996 = temp_112 != 0.0f;
    }
    else
    {
        _S996 = false;
    }
    if(_S996)
    {
        float _S1038 = atomicAdd(v_coeffs_17 + int(43), temp_112);
    }
    float3  v_dir_n_24 = make_float3 (v_x_10 + _S1020 * (pSH9_x_1 * *_S971 + pSH15_x_1 * *_S977 + pSH10_x_1 * *_S972 + pSH14_x_5 * *_S976 + fTmp0C_8 * *_S975), v_y_10 + _S1020 * (pSH9_y_1 * *_S971 + pSH15_y_1 * *_S977 + pSH14_x_5 * *_S972 + pSH14_y_1 * *_S976 + fTmp0C_8 * *_S973), v_z_10 + _S1020 * (pSH12_z_3 * *_S974 + pSH13_z_1 * *_S975 + pSH11_z_1 * *_S973 + pSH14_z_1 * *_S976 + pSH10_z_1 * *_S972));
    float3  v_viewdir_14 = _S1019 + (v_dir_n_24 - make_float3 (dot_0(v_dir_n_24, dir_n_13)) * dir_n_13) * make_float3 (inv_norm_20);
    float _S1039 = _S993.z;
    *&(v_coeff_dc_17->z) = *&(v_coeff_dc_17->z) + 0.282094806432724f * _S1039;
    float temp_113 = _S995 * _S1039;
    if((F32_isfinite((temp_113))))
    {
        _S996 = temp_113 != 0.0f;
    }
    else
    {
        _S996 = false;
    }
    if(_S996)
    {
        float _S1040 = atomicAdd(v_coeffs_17 + int(2), temp_113);
    }
    float temp_114 = _S998 * _S1039;
    if((F32_isfinite((temp_114))))
    {
        _S996 = temp_114 != 0.0f;
    }
    else
    {
        _S996 = false;
    }
    if(_S996)
    {
        float _S1041 = atomicAdd(v_coeffs_17 + int(5), temp_114);
    }
    float temp_115 = _S1000 * _S1039;
    if((F32_isfinite((temp_115))))
    {
        _S996 = temp_115 != 0.0f;
    }
    else
    {
        _S996 = false;
    }
    if(_S996)
    {
        float _S1042 = atomicAdd(v_coeffs_17 + int(8), temp_115);
    }
    float _S1043 = -0.48860251903533936f * *_S980 * _S1039;
    float _S1044 = -0.48860251903533936f * *_S978 * _S1039;
    float _S1045 = 0.48860251903533936f * *_S979 * _S1039;
    float temp_116 = pSH4_11 * _S1039;
    if((F32_isfinite((temp_116))))
    {
        _S996 = temp_116 != 0.0f;
    }
    else
    {
        _S996 = false;
    }
    if(_S996)
    {
        float _S1046 = atomicAdd(v_coeffs_17 + int(11), temp_116);
    }
    float temp_117 = pSH5_11 * _S1039;
    if((F32_isfinite((temp_117))))
    {
        _S996 = temp_117 != 0.0f;
    }
    else
    {
        _S996 = false;
    }
    if(_S996)
    {
        float _S1047 = atomicAdd(v_coeffs_17 + int(14), temp_117);
    }
    float temp_118 = pSH6_12 * _S1039;
    if((F32_isfinite((temp_118))))
    {
        _S996 = temp_118 != 0.0f;
    }
    else
    {
        _S996 = false;
    }
    if(_S996)
    {
        float _S1048 = atomicAdd(v_coeffs_17 + int(17), temp_118);
    }
    float temp_119 = pSH7_11 * _S1039;
    if((F32_isfinite((temp_119))))
    {
        _S996 = temp_119 != 0.0f;
    }
    else
    {
        _S996 = false;
    }
    if(_S996)
    {
        float _S1049 = atomicAdd(v_coeffs_17 + int(20), temp_119);
    }
    float temp_120 = pSH8_11 * _S1039;
    if((F32_isfinite((temp_120))))
    {
        _S996 = temp_120 != 0.0f;
    }
    else
    {
        _S996 = false;
    }
    if(_S996)
    {
        float _S1050 = atomicAdd(v_coeffs_17 + int(23), temp_120);
    }
    float v_x_11 = _S1043 + _S1039 * (pSH4_x_3 * *_S981 + pSH8_x_9 * *_S985 + fTmp0B_14 * *_S984);
    float v_y_11 = _S1044 + _S1039 * (pSH8_x_9 * *_S981 + pSH8_y_3 * *_S985 + fTmp0B_14 * *_S982);
    float v_z_11 = _S1045 + _S1039 * (pSH6_z_5 * *_S983 + pSH7_z_3 * *_S984 + pSH5_z_3 * *_S982);
    float temp_121 = pSH9_6 * _S1039;
    if((F32_isfinite((temp_121))))
    {
        _S996 = temp_121 != 0.0f;
    }
    else
    {
        _S996 = false;
    }
    if(_S996)
    {
        float _S1051 = atomicAdd(v_coeffs_17 + int(26), temp_121);
    }
    float temp_122 = pSH10_6 * _S1039;
    if((F32_isfinite((temp_122))))
    {
        _S996 = temp_122 != 0.0f;
    }
    else
    {
        _S996 = false;
    }
    if(_S996)
    {
        float _S1052 = atomicAdd(v_coeffs_17 + int(29), temp_122);
    }
    float temp_123 = pSH11_6 * _S1039;
    if((F32_isfinite((temp_123))))
    {
        _S996 = temp_123 != 0.0f;
    }
    else
    {
        _S996 = false;
    }
    if(_S996)
    {
        float _S1053 = atomicAdd(v_coeffs_17 + int(32), temp_123);
    }
    float temp_124 = pSH12_7 * _S1039;
    if((F32_isfinite((temp_124))))
    {
        _S996 = temp_124 != 0.0f;
    }
    else
    {
        _S996 = false;
    }
    if(_S996)
    {
        float _S1054 = atomicAdd(v_coeffs_17 + int(35), temp_124);
    }
    float temp_125 = pSH13_6 * _S1039;
    if((F32_isfinite((temp_125))))
    {
        _S996 = temp_125 != 0.0f;
    }
    else
    {
        _S996 = false;
    }
    if(_S996)
    {
        float _S1055 = atomicAdd(v_coeffs_17 + int(38), temp_125);
    }
    float temp_126 = pSH14_6 * _S1039;
    if((F32_isfinite((temp_126))))
    {
        _S996 = temp_126 != 0.0f;
    }
    else
    {
        _S996 = false;
    }
    if(_S996)
    {
        float _S1056 = atomicAdd(v_coeffs_17 + int(41), temp_126);
    }
    float temp_127 = pSH15_6 * _S1039;
    if((F32_isfinite((temp_127))))
    {
        _S996 = temp_127 != 0.0f;
    }
    else
    {
        _S996 = false;
    }
    if(_S996)
    {
        float _S1057 = atomicAdd(v_coeffs_17 + int(44), temp_127);
    }
    float3  v_dir_n_25 = make_float3 (v_x_11 + _S1039 * (pSH9_x_1 * *_S986 + pSH15_x_1 * *_S992 + pSH10_x_1 * *_S987 + pSH14_x_5 * *_S991 + fTmp0C_8 * *_S990), v_y_11 + _S1039 * (pSH9_y_1 * *_S986 + pSH15_y_1 * *_S992 + pSH14_x_5 * *_S987 + pSH14_y_1 * *_S991 + fTmp0C_8 * *_S988), v_z_11 + _S1039 * (pSH12_z_3 * *_S989 + pSH13_z_1 * *_S990 + pSH11_z_1 * *_S988 + pSH14_z_1 * *_S991 + pSH10_z_1 * *_S987));
    float3  v_viewdir_15 = v_viewdir_14 + (v_dir_n_25 - make_float3 (dot_0(v_dir_n_25, dir_n_13)) * dir_n_13) * make_float3 (inv_norm_20);
    Matrix<float, 3, 3>  _S1058 = makeMatrix<float, 3, 3> (0.0f);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S1059;
    (&_S1059)->primal_0 = _S941;
    (&_S1059)->differential_0 = _S1058;
    float3  _S1060 = make_float3 (0.0f);
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S1061;
    (&_S1061)->primal_0 = t_26;
    (&_S1061)->differential_0 = _S1060;
    s_bwd_prop_mul_0(&_S1059, &_S1061, v_viewdir_15);
    Matrix<float, 3, 3>  _S1062 = transpose_0(_S1059.differential_0);
    *v_mean_17 = *v_mean_17 + v_viewdir_15;
    *v_R_17 = *v_R_17 + _S1062;
    *v_t_17 = *v_t_17 + _S1061.differential_0;
    return;
}

inline __device__ float3  sh4_to_color(float3  mean_27, Matrix<float, 3, 3>  R_27, float3  t_27, float3  coeff_dc_27, float * coeffs_27)
{
    float3  _S1063 = mean_27 + mul_0(transpose_0(R_27), t_27);
    float _S1064 = _S1063.x;
    float _S1065 = _S1063.y;
    float _S1066 = _S1063.z;
    float inv_norm_21 = (F32_rsqrt((_S1064 * _S1064 + _S1065 * _S1065 + _S1066 * _S1066)));
    float x_23 = _S1064 * inv_norm_21;
    float y_21 = _S1065 * inv_norm_21;
    float z_20 = _S1066 * inv_norm_21;
    float _S1067 = - y_21;
    float z2_9 = z_20 * z_20;
    float fTmp0B_15 = -1.09254848957061768f * z_20;
    float fC1_9 = x_23 * x_23 - y_21 * y_21;
    float fS1_9 = 2.0f * x_23 * y_21;
    float pSH6_13 = 0.94617468118667603f * z2_9 - 0.31539157032966614f;
    float pSH7_12 = fTmp0B_15 * x_23;
    float pSH5_12 = fTmp0B_15 * y_21;
    float pSH8_12 = 0.54627424478530884f * fC1_9;
    float pSH4_12 = 0.54627424478530884f * fS1_9;
    float fTmp0C_9 = -2.28522896766662598f * z2_9 + 0.4570457935333252f;
    float fTmp1B_9 = 1.44530570507049561f * z_20;
    float fC2_3 = x_23 * fC1_9 - y_21 * fS1_9;
    float fS2_3 = x_23 * fS1_9 + y_21 * fC1_9;
    float pSH12_8 = z_20 * (1.86588168144226074f * z2_9 - 1.11952900886535645f);
    float pSH13_7 = fTmp0C_9 * x_23;
    float pSH11_7 = fTmp0C_9 * y_21;
    float pSH14_7 = fTmp1B_9 * fC1_9;
    float pSH10_7 = fTmp1B_9 * fS1_9;
    float pSH15_7 = -0.59004360437393188f * fC2_3;
    float pSH9_7 = -0.59004360437393188f * fS2_3;
    float fTmp0D_3 = z_20 * (-4.68332576751708984f * z2_9 + 2.00713968276977539f);
    float fTmp1C_3 = 3.31161141395568848f * z2_9 - 0.47308734059333801f;
    float fTmp2B_3 = -1.77013075351715088f * z_20;
    float pSH20_2 = 1.9843134880065918f * z_20 * pSH12_8 - 1.00623059272766113f * pSH6_13;
    float pSH21_2 = fTmp0D_3 * x_23;
    float pSH19_2 = fTmp0D_3 * y_21;
    float pSH22_2 = fTmp1C_3 * fC1_9;
    float pSH18_2 = fTmp1C_3 * fS1_9;
    float pSH23_2 = fTmp2B_3 * fC2_3;
    float pSH17_2 = fTmp2B_3 * fS2_3;
    float pSH24_2 = 0.62583571672439575f * (x_23 * fC2_3 - y_21 * fS2_3);
    float pSH16_2 = 0.62583571672439575f * (x_23 * fS2_3 + y_21 * fC2_3);
    return max_0(make_float3 (0.282094806432724f * coeff_dc_27.x + 0.48860251903533936f * (_S1067 * *(coeffs_27 + int(0)) + z_20 * *(coeffs_27 + int(3)) - x_23 * *(coeffs_27 + int(6))) + (pSH4_12 * *(coeffs_27 + int(9)) + pSH5_12 * *(coeffs_27 + int(12)) + pSH6_13 * *(coeffs_27 + int(15)) + pSH7_12 * *(coeffs_27 + int(18)) + pSH8_12 * *(coeffs_27 + int(21))) + (pSH9_7 * *(coeffs_27 + int(24)) + pSH10_7 * *(coeffs_27 + int(27)) + pSH11_7 * *(coeffs_27 + int(30)) + pSH12_8 * *(coeffs_27 + int(33)) + pSH13_7 * *(coeffs_27 + int(36)) + pSH14_7 * *(coeffs_27 + int(39)) + pSH15_7 * *(coeffs_27 + int(42))) + (pSH16_2 * *(coeffs_27 + int(45)) + pSH17_2 * *(coeffs_27 + int(48)) + pSH18_2 * *(coeffs_27 + int(51)) + pSH19_2 * *(coeffs_27 + int(54)) + pSH20_2 * *(coeffs_27 + int(57)) + pSH21_2 * *(coeffs_27 + int(60)) + pSH22_2 * *(coeffs_27 + int(63)) + pSH23_2 * *(coeffs_27 + int(66)) + pSH24_2 * *(coeffs_27 + int(69))), 0.282094806432724f * coeff_dc_27.y + 0.48860251903533936f * (_S1067 * *(coeffs_27 + int(1)) + z_20 * *(coeffs_27 + int(4)) - x_23 * *(coeffs_27 + int(7))) + (pSH4_12 * *(coeffs_27 + int(10)) + pSH5_12 * *(coeffs_27 + int(13)) + pSH6_13 * *(coeffs_27 + int(16)) + pSH7_12 * *(coeffs_27 + int(19)) + pSH8_12 * *(coeffs_27 + int(22))) + (pSH9_7 * *(coeffs_27 + int(25)) + pSH10_7 * *(coeffs_27 + int(28)) + pSH11_7 * *(coeffs_27 + int(31)) + pSH12_8 * *(coeffs_27 + int(34)) + pSH13_7 * *(coeffs_27 + int(37)) + pSH14_7 * *(coeffs_27 + int(40)) + pSH15_7 * *(coeffs_27 + int(43))) + (pSH16_2 * *(coeffs_27 + int(46)) + pSH17_2 * *(coeffs_27 + int(49)) + pSH18_2 * *(coeffs_27 + int(52)) + pSH19_2 * *(coeffs_27 + int(55)) + pSH20_2 * *(coeffs_27 + int(58)) + pSH21_2 * *(coeffs_27 + int(61)) + pSH22_2 * *(coeffs_27 + int(64)) + pSH23_2 * *(coeffs_27 + int(67)) + pSH24_2 * *(coeffs_27 + int(70))), 0.282094806432724f * coeff_dc_27.z + 0.48860251903533936f * (_S1067 * *(coeffs_27 + int(2)) + z_20 * *(coeffs_27 + int(5)) - x_23 * *(coeffs_27 + int(8))) + (pSH4_12 * *(coeffs_27 + int(11)) + pSH5_12 * *(coeffs_27 + int(14)) + pSH6_13 * *(coeffs_27 + int(17)) + pSH7_12 * *(coeffs_27 + int(20)) + pSH8_12 * *(coeffs_27 + int(23))) + (pSH9_7 * *(coeffs_27 + int(26)) + pSH10_7 * *(coeffs_27 + int(29)) + pSH11_7 * *(coeffs_27 + int(32)) + pSH12_8 * *(coeffs_27 + int(35)) + pSH13_7 * *(coeffs_27 + int(38)) + pSH14_7 * *(coeffs_27 + int(41)) + pSH15_7 * *(coeffs_27 + int(44))) + (pSH16_2 * *(coeffs_27 + int(47)) + pSH17_2 * *(coeffs_27 + int(50)) + pSH18_2 * *(coeffs_27 + int(53)) + pSH19_2 * *(coeffs_27 + int(56)) + pSH20_2 * *(coeffs_27 + int(59)) + pSH21_2 * *(coeffs_27 + int(62)) + pSH22_2 * *(coeffs_27 + int(65)) + pSH23_2 * *(coeffs_27 + int(68)) + pSH24_2 * *(coeffs_27 + int(71)))) + make_float3 (0.5f), make_float3 (0.0f));
}

inline __device__ void sh4_to_color_vjp_inplace(float3  mean_28, Matrix<float, 3, 3>  R_28, float3  t_28, float3  coeff_dc_28, float * coeffs_28, float3  v_colors_18, float3  * v_coeff_dc_18, float * v_coeffs_18, float3  * v_mean_18, Matrix<float, 3, 3>  * v_R_18, float3  * v_t_18)
{
    Matrix<float, 3, 3>  _S1068 = transpose_0(R_28);
    float3  _S1069 = mean_28 + mul_0(_S1068, t_28);
    float _S1070 = _S1069.x;
    float _S1071 = _S1069.y;
    float _S1072 = _S1069.z;
    float inv_norm_22 = (F32_rsqrt((_S1070 * _S1070 + _S1071 * _S1071 + _S1072 * _S1072)));
    float x_24 = _S1070 * inv_norm_22;
    float y_22 = _S1071 * inv_norm_22;
    float z_21 = _S1072 * inv_norm_22;
    float _S1073 = - y_22;
    float * _S1074 = coeffs_28 + int(0);
    float * _S1075 = coeffs_28 + int(3);
    float * _S1076 = coeffs_28 + int(6);
    float z2_10 = z_21 * z_21;
    float fTmp0B_16 = -1.09254848957061768f * z_21;
    float fC1_10 = x_24 * x_24 - y_22 * y_22;
    float _S1077 = 2.0f * x_24;
    float fS1_10 = _S1077 * y_22;
    float pSH6_14 = 0.94617468118667603f * z2_10 - 0.31539157032966614f;
    float pSH7_13 = fTmp0B_16 * x_24;
    float pSH5_13 = fTmp0B_16 * y_22;
    float pSH8_13 = 0.54627424478530884f * fC1_10;
    float pSH4_13 = 0.54627424478530884f * fS1_10;
    float * _S1078 = coeffs_28 + int(9);
    float * _S1079 = coeffs_28 + int(12);
    float * _S1080 = coeffs_28 + int(15);
    float * _S1081 = coeffs_28 + int(18);
    float * _S1082 = coeffs_28 + int(21);
    float fTmp0C_10 = -2.28522896766662598f * z2_10 + 0.4570457935333252f;
    float fTmp1B_10 = 1.44530570507049561f * z_21;
    float fC2_4 = x_24 * fC1_10 - y_22 * fS1_10;
    float fS2_4 = x_24 * fS1_10 + y_22 * fC1_10;
    float pSH12_9 = z_21 * (1.86588168144226074f * z2_10 - 1.11952900886535645f);
    float pSH13_8 = fTmp0C_10 * x_24;
    float pSH11_8 = fTmp0C_10 * y_22;
    float pSH14_8 = fTmp1B_10 * fC1_10;
    float pSH10_8 = fTmp1B_10 * fS1_10;
    float pSH15_8 = -0.59004360437393188f * fC2_4;
    float pSH9_8 = -0.59004360437393188f * fS2_4;
    float * _S1083 = coeffs_28 + int(24);
    float * _S1084 = coeffs_28 + int(27);
    float * _S1085 = coeffs_28 + int(30);
    float * _S1086 = coeffs_28 + int(33);
    float * _S1087 = coeffs_28 + int(36);
    float * _S1088 = coeffs_28 + int(39);
    float * _S1089 = coeffs_28 + int(42);
    float fTmp0D_4 = z_21 * (-4.68332576751708984f * z2_10 + 2.00713968276977539f);
    float fTmp1C_4 = 3.31161141395568848f * z2_10 - 0.47308734059333801f;
    float fTmp2B_4 = -1.77013075351715088f * z_21;
    float _S1090 = 1.9843134880065918f * z_21 * pSH12_9;
    float pSH20_3 = _S1090 - 1.00623059272766113f * pSH6_14;
    float pSH21_3 = fTmp0D_4 * x_24;
    float pSH19_3 = fTmp0D_4 * y_22;
    float pSH22_3 = fTmp1C_4 * fC1_10;
    float pSH18_3 = fTmp1C_4 * fS1_10;
    float pSH23_3 = fTmp2B_4 * fC2_4;
    float pSH17_3 = fTmp2B_4 * fS2_4;
    float pSH24_3 = 0.62583571672439575f * (x_24 * fC2_4 - y_22 * fS2_4);
    float pSH16_3 = 0.62583571672439575f * (x_24 * fS2_4 + y_22 * fC2_4);
    float * _S1091 = coeffs_28 + int(45);
    float * _S1092 = coeffs_28 + int(48);
    float * _S1093 = coeffs_28 + int(51);
    float * _S1094 = coeffs_28 + int(54);
    float * _S1095 = coeffs_28 + int(57);
    float * _S1096 = coeffs_28 + int(60);
    float * _S1097 = coeffs_28 + int(63);
    float * _S1098 = coeffs_28 + int(66);
    float * _S1099 = coeffs_28 + int(69);
    float * _S1100 = coeffs_28 + int(1);
    float * _S1101 = coeffs_28 + int(4);
    float * _S1102 = coeffs_28 + int(7);
    float * _S1103 = coeffs_28 + int(10);
    float * _S1104 = coeffs_28 + int(13);
    float * _S1105 = coeffs_28 + int(16);
    float * _S1106 = coeffs_28 + int(19);
    float * _S1107 = coeffs_28 + int(22);
    float * _S1108 = coeffs_28 + int(25);
    float * _S1109 = coeffs_28 + int(28);
    float * _S1110 = coeffs_28 + int(31);
    float * _S1111 = coeffs_28 + int(34);
    float * _S1112 = coeffs_28 + int(37);
    float * _S1113 = coeffs_28 + int(40);
    float * _S1114 = coeffs_28 + int(43);
    float * _S1115 = coeffs_28 + int(46);
    float * _S1116 = coeffs_28 + int(49);
    float * _S1117 = coeffs_28 + int(52);
    float * _S1118 = coeffs_28 + int(55);
    float * _S1119 = coeffs_28 + int(58);
    float * _S1120 = coeffs_28 + int(61);
    float * _S1121 = coeffs_28 + int(64);
    float * _S1122 = coeffs_28 + int(67);
    float * _S1123 = coeffs_28 + int(70);
    float * _S1124 = coeffs_28 + int(2);
    float * _S1125 = coeffs_28 + int(5);
    float * _S1126 = coeffs_28 + int(8);
    float * _S1127 = coeffs_28 + int(11);
    float * _S1128 = coeffs_28 + int(14);
    float * _S1129 = coeffs_28 + int(17);
    float * _S1130 = coeffs_28 + int(20);
    float * _S1131 = coeffs_28 + int(23);
    float * _S1132 = coeffs_28 + int(26);
    float * _S1133 = coeffs_28 + int(29);
    float * _S1134 = coeffs_28 + int(32);
    float * _S1135 = coeffs_28 + int(35);
    float * _S1136 = coeffs_28 + int(38);
    float * _S1137 = coeffs_28 + int(41);
    float * _S1138 = coeffs_28 + int(44);
    float * _S1139 = coeffs_28 + int(47);
    float * _S1140 = coeffs_28 + int(50);
    float * _S1141 = coeffs_28 + int(53);
    float * _S1142 = coeffs_28 + int(56);
    float * _S1143 = coeffs_28 + int(59);
    float * _S1144 = coeffs_28 + int(62);
    float * _S1145 = coeffs_28 + int(65);
    float * _S1146 = coeffs_28 + int(68);
    float * _S1147 = coeffs_28 + int(71);
    float3  _S1148 = v_colors_18 * make_float3 (float((0.282094806432724f * coeff_dc_28.x + 0.48860251903533936f * (_S1073 * *_S1074 + z_21 * *_S1075 - x_24 * *_S1076) + (pSH4_13 * *_S1078 + pSH5_13 * *_S1079 + pSH6_14 * *_S1080 + pSH7_13 * *_S1081 + pSH8_13 * *_S1082) + (pSH9_8 * *_S1083 + pSH10_8 * *_S1084 + pSH11_8 * *_S1085 + pSH12_9 * *_S1086 + pSH13_8 * *_S1087 + pSH14_8 * *_S1088 + pSH15_8 * *_S1089) + (pSH16_3 * *_S1091 + pSH17_3 * *_S1092 + pSH18_3 * *_S1093 + pSH19_3 * *_S1094 + pSH20_3 * *_S1095 + pSH21_3 * *_S1096 + pSH22_3 * *_S1097 + pSH23_3 * *_S1098 + pSH24_3 * *_S1099)) >= -0.5f), float((0.282094806432724f * coeff_dc_28.y + 0.48860251903533936f * (_S1073 * *_S1100 + z_21 * *_S1101 - x_24 * *_S1102) + (pSH4_13 * *_S1103 + pSH5_13 * *_S1104 + pSH6_14 * *_S1105 + pSH7_13 * *_S1106 + pSH8_13 * *_S1107) + (pSH9_8 * *_S1108 + pSH10_8 * *_S1109 + pSH11_8 * *_S1110 + pSH12_9 * *_S1111 + pSH13_8 * *_S1112 + pSH14_8 * *_S1113 + pSH15_8 * *_S1114) + (pSH16_3 * *_S1115 + pSH17_3 * *_S1116 + pSH18_3 * *_S1117 + pSH19_3 * *_S1118 + pSH20_3 * *_S1119 + pSH21_3 * *_S1120 + pSH22_3 * *_S1121 + pSH23_3 * *_S1122 + pSH24_3 * *_S1123)) >= -0.5f), float((0.282094806432724f * coeff_dc_28.z + 0.48860251903533936f * (_S1073 * *_S1124 + z_21 * *_S1125 - x_24 * *_S1126) + (pSH4_13 * *_S1127 + pSH5_13 * *_S1128 + pSH6_14 * *_S1129 + pSH7_13 * *_S1130 + pSH8_13 * *_S1131) + (pSH9_8 * *_S1132 + pSH10_8 * *_S1133 + pSH11_8 * *_S1134 + pSH12_9 * *_S1135 + pSH13_8 * *_S1136 + pSH14_8 * *_S1137 + pSH15_8 * *_S1138) + (pSH16_3 * *_S1139 + pSH17_3 * *_S1140 + pSH18_3 * *_S1141 + pSH19_3 * *_S1142 + pSH20_3 * *_S1143 + pSH21_3 * *_S1144 + pSH22_3 * *_S1145 + pSH23_3 * *_S1146 + pSH24_3 * *_S1147)) >= -0.5f));
    float _S1149 = _S1148.x;
    *&(v_coeff_dc_18->x) = *&(v_coeff_dc_18->x) + 0.282094806432724f * _S1149;
    float * _S1150 = v_coeffs_18 + int(0);
    float _S1151 = -0.48860251903533936f * y_22;
    *_S1150 = *_S1150 + _S1151 * _S1149;
    float * _S1152 = v_coeffs_18 + int(3);
    float _S1153 = 0.48860251903533936f * z_21;
    *_S1152 = *_S1152 + _S1153 * _S1149;
    float * _S1154 = v_coeffs_18 + int(6);
    float _S1155 = -0.48860251903533936f * x_24;
    *_S1154 = *_S1154 + _S1155 * _S1149;
    float _S1156 = -0.48860251903533936f * *_S1076 * _S1149;
    float _S1157 = -0.48860251903533936f * *_S1074 * _S1149;
    float _S1158 = 0.48860251903533936f * *_S1075 * _S1149;
    float * _S1159 = v_coeffs_18 + int(9);
    *_S1159 = *_S1159 + pSH4_13 * _S1149;
    float * _S1160 = v_coeffs_18 + int(12);
    *_S1160 = *_S1160 + pSH5_13 * _S1149;
    float * _S1161 = v_coeffs_18 + int(15);
    *_S1161 = *_S1161 + pSH6_14 * _S1149;
    float * _S1162 = v_coeffs_18 + int(18);
    *_S1162 = *_S1162 + pSH7_13 * _S1149;
    float * _S1163 = v_coeffs_18 + int(21);
    *_S1163 = *_S1163 + pSH8_13 * _S1149;
    float fC1_y_6 = -2.0f * y_22;
    float fS1_x_6 = 2.0f * y_22;
    float pSH6_z_6 = 1.89234936237335205f * z_21;
    float pSH7_z_4 = -1.09254848957061768f * x_24;
    float pSH5_z_4 = -1.09254848957061768f * y_22;
    float pSH8_x_10 = 0.54627424478530884f * _S1077;
    float pSH8_y_4 = 0.54627424478530884f * fC1_y_6;
    float pSH4_x_4 = 0.54627424478530884f * fS1_x_6;
    float v_x_12 = _S1156 + _S1149 * (pSH4_x_4 * *_S1078 + pSH8_x_10 * *_S1082 + fTmp0B_16 * *_S1081);
    float v_y_12 = _S1157 + _S1149 * (pSH8_x_10 * *_S1078 + pSH8_y_4 * *_S1082 + fTmp0B_16 * *_S1079);
    float v_z_12 = _S1158 + _S1149 * (pSH6_z_6 * *_S1080 + pSH7_z_4 * *_S1081 + pSH5_z_4 * *_S1079);
    float * _S1164 = v_coeffs_18 + int(24);
    *_S1164 = *_S1164 + pSH9_8 * _S1149;
    float * _S1165 = v_coeffs_18 + int(27);
    *_S1165 = *_S1165 + pSH10_8 * _S1149;
    float * _S1166 = v_coeffs_18 + int(30);
    *_S1166 = *_S1166 + pSH11_8 * _S1149;
    float * _S1167 = v_coeffs_18 + int(33);
    *_S1167 = *_S1167 + pSH12_9 * _S1149;
    float * _S1168 = v_coeffs_18 + int(36);
    *_S1168 = *_S1168 + pSH13_8 * _S1149;
    float * _S1169 = v_coeffs_18 + int(39);
    *_S1169 = *_S1169 + pSH14_8 * _S1149;
    float * _S1170 = v_coeffs_18 + int(42);
    *_S1170 = *_S1170 + pSH15_8 * _S1149;
    float fTmp0C_z_6 = -4.57045793533325195f * z_21;
    float _S1171 = x_24 * _S1077;
    float fC2_x_2 = fC1_10 + _S1171 - y_22 * fS1_x_6;
    float _S1172 = y_22 * _S1077;
    float fC2_y_2 = x_24 * fC1_y_6 - fS1_10 - _S1172;
    float fS2_x_2 = fS1_10 + x_24 * fS1_x_6 + _S1172;
    float fS2_y_2 = _S1171 + fC1_10 + y_22 * fC1_y_6;
    float pSH12_z_4 = 5.59764480590820312f * z2_10 - 1.11952900886535645f;
    float pSH13_z_2 = fTmp0C_z_6 * x_24;
    float pSH11_z_2 = fTmp0C_z_6 * y_22;
    float pSH14_x_6 = fTmp1B_10 * _S1077;
    float pSH14_y_2 = fTmp1B_10 * fC1_y_6;
    float pSH14_z_2 = 1.44530570507049561f * fC1_10;
    float pSH10_x_2 = fTmp1B_10 * fS1_x_6;
    float pSH10_z_2 = 1.44530570507049561f * fS1_10;
    float pSH15_x_2 = -0.59004360437393188f * fC2_x_2;
    float pSH15_y_2 = -0.59004360437393188f * fC2_y_2;
    float pSH9_x_2 = -0.59004360437393188f * fS2_x_2;
    float pSH9_y_2 = -0.59004360437393188f * fS2_y_2;
    float v_x_13 = v_x_12 + _S1149 * (pSH9_x_2 * *_S1083 + pSH15_x_2 * *_S1089 + pSH10_x_2 * *_S1084 + pSH14_x_6 * *_S1088 + fTmp0C_10 * *_S1087);
    float v_y_13 = v_y_12 + _S1149 * (pSH9_y_2 * *_S1083 + pSH15_y_2 * *_S1089 + pSH14_x_6 * *_S1084 + pSH14_y_2 * *_S1088 + fTmp0C_10 * *_S1085);
    float v_z_13 = v_z_12 + _S1149 * (pSH12_z_4 * *_S1086 + pSH13_z_2 * *_S1087 + pSH11_z_2 * *_S1085 + pSH14_z_2 * *_S1088 + pSH10_z_2 * *_S1084);
    float pSH20_4 = _S1090 + -1.00623059272766113f * pSH6_14;
    float * _S1173 = v_coeffs_18 + int(45);
    *_S1173 = *_S1173 + pSH16_3 * _S1149;
    float * _S1174 = v_coeffs_18 + int(48);
    *_S1174 = *_S1174 + pSH17_3 * _S1149;
    float * _S1175 = v_coeffs_18 + int(51);
    *_S1175 = *_S1175 + pSH18_3 * _S1149;
    float * _S1176 = v_coeffs_18 + int(54);
    *_S1176 = *_S1176 + pSH19_3 * _S1149;
    float * _S1177 = v_coeffs_18 + int(57);
    *_S1177 = *_S1177 + pSH20_4 * _S1149;
    float * _S1178 = v_coeffs_18 + int(60);
    *_S1178 = *_S1178 + pSH21_3 * _S1149;
    float * _S1179 = v_coeffs_18 + int(63);
    *_S1179 = *_S1179 + pSH22_3 * _S1149;
    float * _S1180 = v_coeffs_18 + int(66);
    *_S1180 = *_S1180 + pSH23_3 * _S1149;
    float * _S1181 = v_coeffs_18 + int(69);
    *_S1181 = *_S1181 + pSH24_3 * _S1149;
    float fTmp0D_z_2 = -14.04997730255126953f * z2_10 + 2.00713968276977539f;
    float fTmp1C_z_2 = 6.62322282791137695f * z_21;
    float pSH20_z_0 = 1.9843134880065918f * (pSH12_9 + z_21 * pSH12_z_4) + -1.00623059272766113f * pSH6_z_6;
    float pSH21_z_0 = fTmp0D_z_2 * x_24;
    float pSH19_z_0 = fTmp0D_z_2 * y_22;
    float pSH22_x_2 = fTmp1C_4 * _S1077;
    float pSH22_y_0 = fTmp1C_4 * fC1_y_6;
    float pSH22_z_0 = fTmp1C_z_2 * fC1_10;
    float pSH18_x_0 = fTmp1C_4 * fS1_x_6;
    float pSH18_z_0 = fTmp1C_z_2 * fS1_10;
    float pSH23_x_0 = fTmp2B_4 * fC2_x_2;
    float pSH23_y_0 = fTmp2B_4 * fC2_y_2;
    float pSH23_z_0 = -1.77013075351715088f * fC2_4;
    float pSH17_x_0 = fTmp2B_4 * fS2_x_2;
    float pSH17_y_0 = fTmp2B_4 * fS2_y_2;
    float pSH17_z_0 = -1.77013075351715088f * fS2_4;
    float pSH24_x_0 = 0.62583571672439575f * (fC2_4 + x_24 * fC2_x_2 - y_22 * fS2_x_2);
    float pSH24_y_0 = 0.62583571672439575f * (x_24 * fC2_y_2 - fS2_4 - y_22 * fS2_y_2);
    float pSH16_x_0 = 0.62583571672439575f * (fS2_4 + y_22 * fC2_x_2 + x_24 * fS2_x_2);
    float pSH16_y_0 = 0.62583571672439575f * (x_24 * fS2_y_2 + fC2_4 + y_22 * fC2_y_2);
    float3  dir_n_14 = make_float3 (x_24, y_22, z_21);
    float3  v_dir_n_26 = make_float3 (v_x_13 + _S1149 * (pSH16_x_0 * *_S1091 + pSH24_x_0 * *_S1099 + pSH17_x_0 * *_S1092 + pSH23_x_0 * *_S1098 + pSH18_x_0 * *_S1093 + pSH22_x_2 * *_S1097 + fTmp0D_4 * *_S1096), v_y_13 + _S1149 * (pSH16_y_0 * *_S1091 + pSH24_y_0 * *_S1099 + pSH17_y_0 * *_S1092 + pSH23_y_0 * *_S1098 + pSH22_x_2 * *_S1093 + pSH22_y_0 * *_S1097 + fTmp0D_4 * *_S1094), v_z_13 + _S1149 * (pSH20_z_0 * *_S1095 + pSH21_z_0 * *_S1096 + pSH19_z_0 * *_S1094 + pSH22_z_0 * *_S1097 + pSH18_z_0 * *_S1093 + pSH23_z_0 * *_S1098 + pSH17_z_0 * *_S1092));
    float3  _S1182 = (v_dir_n_26 - make_float3 (dot_0(v_dir_n_26, dir_n_14)) * dir_n_14) * make_float3 (inv_norm_22);
    float _S1183 = _S1148.y;
    *&(v_coeff_dc_18->y) = *&(v_coeff_dc_18->y) + 0.282094806432724f * _S1183;
    float * _S1184 = v_coeffs_18 + int(1);
    *_S1184 = *_S1184 + _S1151 * _S1183;
    float * _S1185 = v_coeffs_18 + int(4);
    *_S1185 = *_S1185 + _S1153 * _S1183;
    float * _S1186 = v_coeffs_18 + int(7);
    *_S1186 = *_S1186 + _S1155 * _S1183;
    float _S1187 = -0.48860251903533936f * *_S1102 * _S1183;
    float _S1188 = -0.48860251903533936f * *_S1100 * _S1183;
    float _S1189 = 0.48860251903533936f * *_S1101 * _S1183;
    float * _S1190 = v_coeffs_18 + int(10);
    *_S1190 = *_S1190 + pSH4_13 * _S1183;
    float * _S1191 = v_coeffs_18 + int(13);
    *_S1191 = *_S1191 + pSH5_13 * _S1183;
    float * _S1192 = v_coeffs_18 + int(16);
    *_S1192 = *_S1192 + pSH6_14 * _S1183;
    float * _S1193 = v_coeffs_18 + int(19);
    *_S1193 = *_S1193 + pSH7_13 * _S1183;
    float * _S1194 = v_coeffs_18 + int(22);
    *_S1194 = *_S1194 + pSH8_13 * _S1183;
    float v_x_14 = _S1187 + _S1183 * (pSH4_x_4 * *_S1103 + pSH8_x_10 * *_S1107 + fTmp0B_16 * *_S1106);
    float v_y_14 = _S1188 + _S1183 * (pSH8_x_10 * *_S1103 + pSH8_y_4 * *_S1107 + fTmp0B_16 * *_S1104);
    float v_z_14 = _S1189 + _S1183 * (pSH6_z_6 * *_S1105 + pSH7_z_4 * *_S1106 + pSH5_z_4 * *_S1104);
    float * _S1195 = v_coeffs_18 + int(25);
    *_S1195 = *_S1195 + pSH9_8 * _S1183;
    float * _S1196 = v_coeffs_18 + int(28);
    *_S1196 = *_S1196 + pSH10_8 * _S1183;
    float * _S1197 = v_coeffs_18 + int(31);
    *_S1197 = *_S1197 + pSH11_8 * _S1183;
    float * _S1198 = v_coeffs_18 + int(34);
    *_S1198 = *_S1198 + pSH12_9 * _S1183;
    float * _S1199 = v_coeffs_18 + int(37);
    *_S1199 = *_S1199 + pSH13_8 * _S1183;
    float * _S1200 = v_coeffs_18 + int(40);
    *_S1200 = *_S1200 + pSH14_8 * _S1183;
    float * _S1201 = v_coeffs_18 + int(43);
    *_S1201 = *_S1201 + pSH15_8 * _S1183;
    float v_x_15 = v_x_14 + _S1183 * (pSH9_x_2 * *_S1108 + pSH15_x_2 * *_S1114 + pSH10_x_2 * *_S1109 + pSH14_x_6 * *_S1113 + fTmp0C_10 * *_S1112);
    float v_y_15 = v_y_14 + _S1183 * (pSH9_y_2 * *_S1108 + pSH15_y_2 * *_S1114 + pSH14_x_6 * *_S1109 + pSH14_y_2 * *_S1113 + fTmp0C_10 * *_S1110);
    float v_z_15 = v_z_14 + _S1183 * (pSH12_z_4 * *_S1111 + pSH13_z_2 * *_S1112 + pSH11_z_2 * *_S1110 + pSH14_z_2 * *_S1113 + pSH10_z_2 * *_S1109);
    float * _S1202 = v_coeffs_18 + int(46);
    *_S1202 = *_S1202 + pSH16_3 * _S1183;
    float * _S1203 = v_coeffs_18 + int(49);
    *_S1203 = *_S1203 + pSH17_3 * _S1183;
    float * _S1204 = v_coeffs_18 + int(52);
    *_S1204 = *_S1204 + pSH18_3 * _S1183;
    float * _S1205 = v_coeffs_18 + int(55);
    *_S1205 = *_S1205 + pSH19_3 * _S1183;
    float * _S1206 = v_coeffs_18 + int(58);
    *_S1206 = *_S1206 + pSH20_4 * _S1183;
    float * _S1207 = v_coeffs_18 + int(61);
    *_S1207 = *_S1207 + pSH21_3 * _S1183;
    float * _S1208 = v_coeffs_18 + int(64);
    *_S1208 = *_S1208 + pSH22_3 * _S1183;
    float * _S1209 = v_coeffs_18 + int(67);
    *_S1209 = *_S1209 + pSH23_3 * _S1183;
    float * _S1210 = v_coeffs_18 + int(70);
    *_S1210 = *_S1210 + pSH24_3 * _S1183;
    float3  v_dir_n_27 = make_float3 (v_x_15 + _S1183 * (pSH16_x_0 * *_S1115 + pSH24_x_0 * *_S1123 + pSH17_x_0 * *_S1116 + pSH23_x_0 * *_S1122 + pSH18_x_0 * *_S1117 + pSH22_x_2 * *_S1121 + fTmp0D_4 * *_S1120), v_y_15 + _S1183 * (pSH16_y_0 * *_S1115 + pSH24_y_0 * *_S1123 + pSH17_y_0 * *_S1116 + pSH23_y_0 * *_S1122 + pSH22_x_2 * *_S1117 + pSH22_y_0 * *_S1121 + fTmp0D_4 * *_S1118), v_z_15 + _S1183 * (pSH20_z_0 * *_S1119 + pSH21_z_0 * *_S1120 + pSH19_z_0 * *_S1118 + pSH22_z_0 * *_S1121 + pSH18_z_0 * *_S1117 + pSH23_z_0 * *_S1122 + pSH17_z_0 * *_S1116));
    float3  v_viewdir_16 = _S1182 + (v_dir_n_27 - make_float3 (dot_0(v_dir_n_27, dir_n_14)) * dir_n_14) * make_float3 (inv_norm_22);
    float _S1211 = _S1148.z;
    *&(v_coeff_dc_18->z) = *&(v_coeff_dc_18->z) + 0.282094806432724f * _S1211;
    float * _S1212 = v_coeffs_18 + int(2);
    *_S1212 = *_S1212 + _S1151 * _S1211;
    float * _S1213 = v_coeffs_18 + int(5);
    *_S1213 = *_S1213 + _S1153 * _S1211;
    float * _S1214 = v_coeffs_18 + int(8);
    *_S1214 = *_S1214 + _S1155 * _S1211;
    float _S1215 = -0.48860251903533936f * *_S1126 * _S1211;
    float _S1216 = -0.48860251903533936f * *_S1124 * _S1211;
    float _S1217 = 0.48860251903533936f * *_S1125 * _S1211;
    float * _S1218 = v_coeffs_18 + int(11);
    *_S1218 = *_S1218 + pSH4_13 * _S1211;
    float * _S1219 = v_coeffs_18 + int(14);
    *_S1219 = *_S1219 + pSH5_13 * _S1211;
    float * _S1220 = v_coeffs_18 + int(17);
    *_S1220 = *_S1220 + pSH6_14 * _S1211;
    float * _S1221 = v_coeffs_18 + int(20);
    *_S1221 = *_S1221 + pSH7_13 * _S1211;
    float * _S1222 = v_coeffs_18 + int(23);
    *_S1222 = *_S1222 + pSH8_13 * _S1211;
    float v_x_16 = _S1215 + _S1211 * (pSH4_x_4 * *_S1127 + pSH8_x_10 * *_S1131 + fTmp0B_16 * *_S1130);
    float v_y_16 = _S1216 + _S1211 * (pSH8_x_10 * *_S1127 + pSH8_y_4 * *_S1131 + fTmp0B_16 * *_S1128);
    float v_z_16 = _S1217 + _S1211 * (pSH6_z_6 * *_S1129 + pSH7_z_4 * *_S1130 + pSH5_z_4 * *_S1128);
    float * _S1223 = v_coeffs_18 + int(26);
    *_S1223 = *_S1223 + pSH9_8 * _S1211;
    float * _S1224 = v_coeffs_18 + int(29);
    *_S1224 = *_S1224 + pSH10_8 * _S1211;
    float * _S1225 = v_coeffs_18 + int(32);
    *_S1225 = *_S1225 + pSH11_8 * _S1211;
    float * _S1226 = v_coeffs_18 + int(35);
    *_S1226 = *_S1226 + pSH12_9 * _S1211;
    float * _S1227 = v_coeffs_18 + int(38);
    *_S1227 = *_S1227 + pSH13_8 * _S1211;
    float * _S1228 = v_coeffs_18 + int(41);
    *_S1228 = *_S1228 + pSH14_8 * _S1211;
    float * _S1229 = v_coeffs_18 + int(44);
    *_S1229 = *_S1229 + pSH15_8 * _S1211;
    float v_x_17 = v_x_16 + _S1211 * (pSH9_x_2 * *_S1132 + pSH15_x_2 * *_S1138 + pSH10_x_2 * *_S1133 + pSH14_x_6 * *_S1137 + fTmp0C_10 * *_S1136);
    float v_y_17 = v_y_16 + _S1211 * (pSH9_y_2 * *_S1132 + pSH15_y_2 * *_S1138 + pSH14_x_6 * *_S1133 + pSH14_y_2 * *_S1137 + fTmp0C_10 * *_S1134);
    float v_z_17 = v_z_16 + _S1211 * (pSH12_z_4 * *_S1135 + pSH13_z_2 * *_S1136 + pSH11_z_2 * *_S1134 + pSH14_z_2 * *_S1137 + pSH10_z_2 * *_S1133);
    float * _S1230 = v_coeffs_18 + int(47);
    *_S1230 = *_S1230 + pSH16_3 * _S1211;
    float * _S1231 = v_coeffs_18 + int(50);
    *_S1231 = *_S1231 + pSH17_3 * _S1211;
    float * _S1232 = v_coeffs_18 + int(53);
    *_S1232 = *_S1232 + pSH18_3 * _S1211;
    float * _S1233 = v_coeffs_18 + int(56);
    *_S1233 = *_S1233 + pSH19_3 * _S1211;
    float * _S1234 = v_coeffs_18 + int(59);
    *_S1234 = *_S1234 + pSH20_4 * _S1211;
    float * _S1235 = v_coeffs_18 + int(62);
    *_S1235 = *_S1235 + pSH21_3 * _S1211;
    float * _S1236 = v_coeffs_18 + int(65);
    *_S1236 = *_S1236 + pSH22_3 * _S1211;
    float * _S1237 = v_coeffs_18 + int(68);
    *_S1237 = *_S1237 + pSH23_3 * _S1211;
    float * _S1238 = v_coeffs_18 + int(71);
    *_S1238 = *_S1238 + pSH24_3 * _S1211;
    float3  v_dir_n_28 = make_float3 (v_x_17 + _S1211 * (pSH16_x_0 * *_S1139 + pSH24_x_0 * *_S1147 + pSH17_x_0 * *_S1140 + pSH23_x_0 * *_S1146 + pSH18_x_0 * *_S1141 + pSH22_x_2 * *_S1145 + fTmp0D_4 * *_S1144), v_y_17 + _S1211 * (pSH16_y_0 * *_S1139 + pSH24_y_0 * *_S1147 + pSH17_y_0 * *_S1140 + pSH23_y_0 * *_S1146 + pSH22_x_2 * *_S1141 + pSH22_y_0 * *_S1145 + fTmp0D_4 * *_S1142), v_z_17 + _S1211 * (pSH20_z_0 * *_S1143 + pSH21_z_0 * *_S1144 + pSH19_z_0 * *_S1142 + pSH22_z_0 * *_S1145 + pSH18_z_0 * *_S1141 + pSH23_z_0 * *_S1146 + pSH17_z_0 * *_S1140));
    float3  v_viewdir_17 = v_viewdir_16 + (v_dir_n_28 - make_float3 (dot_0(v_dir_n_28, dir_n_14)) * dir_n_14) * make_float3 (inv_norm_22);
    Matrix<float, 3, 3>  _S1239 = makeMatrix<float, 3, 3> (0.0f);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S1240;
    (&_S1240)->primal_0 = _S1068;
    (&_S1240)->differential_0 = _S1239;
    float3  _S1241 = make_float3 (0.0f);
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S1242;
    (&_S1242)->primal_0 = t_28;
    (&_S1242)->differential_0 = _S1241;
    s_bwd_prop_mul_0(&_S1240, &_S1242, v_viewdir_17);
    Matrix<float, 3, 3>  _S1243 = transpose_0(_S1240.differential_0);
    *v_mean_18 = *v_mean_18 + v_viewdir_17;
    *v_R_18 = *v_R_18 + _S1243;
    *v_t_18 = *v_t_18 + _S1242.differential_0;
    return;
}

inline __device__ void sh4_to_color_vjp_atomic(float3  mean_29, Matrix<float, 3, 3>  R_29, float3  t_29, float3  coeff_dc_29, float * coeffs_29, float3  v_colors_19, float3  * v_coeff_dc_19, float * v_coeffs_19, float3  * v_mean_19, Matrix<float, 3, 3>  * v_R_19, float3  * v_t_19)
{
    Matrix<float, 3, 3>  _S1244 = transpose_0(R_29);
    float3  _S1245 = mean_29 + mul_0(_S1244, t_29);
    float _S1246 = _S1245.x;
    float _S1247 = _S1245.y;
    float _S1248 = _S1245.z;
    float inv_norm_23 = (F32_rsqrt((_S1246 * _S1246 + _S1247 * _S1247 + _S1248 * _S1248)));
    float x_25 = _S1246 * inv_norm_23;
    float y_23 = _S1247 * inv_norm_23;
    float z_22 = _S1248 * inv_norm_23;
    float _S1249 = - y_23;
    float * _S1250 = coeffs_29 + int(0);
    float * _S1251 = coeffs_29 + int(3);
    float * _S1252 = coeffs_29 + int(6);
    float z2_11 = z_22 * z_22;
    float fTmp0B_17 = -1.09254848957061768f * z_22;
    float fC1_11 = x_25 * x_25 - y_23 * y_23;
    float _S1253 = 2.0f * x_25;
    float fS1_11 = _S1253 * y_23;
    float pSH6_15 = 0.94617468118667603f * z2_11 - 0.31539157032966614f;
    float pSH7_14 = fTmp0B_17 * x_25;
    float pSH5_14 = fTmp0B_17 * y_23;
    float pSH8_14 = 0.54627424478530884f * fC1_11;
    float pSH4_14 = 0.54627424478530884f * fS1_11;
    float * _S1254 = coeffs_29 + int(9);
    float * _S1255 = coeffs_29 + int(12);
    float * _S1256 = coeffs_29 + int(15);
    float * _S1257 = coeffs_29 + int(18);
    float * _S1258 = coeffs_29 + int(21);
    float fTmp0C_11 = -2.28522896766662598f * z2_11 + 0.4570457935333252f;
    float fTmp1B_11 = 1.44530570507049561f * z_22;
    float fC2_5 = x_25 * fC1_11 - y_23 * fS1_11;
    float fS2_5 = x_25 * fS1_11 + y_23 * fC1_11;
    float pSH12_10 = z_22 * (1.86588168144226074f * z2_11 - 1.11952900886535645f);
    float pSH13_9 = fTmp0C_11 * x_25;
    float pSH11_9 = fTmp0C_11 * y_23;
    float pSH14_9 = fTmp1B_11 * fC1_11;
    float pSH10_9 = fTmp1B_11 * fS1_11;
    float pSH15_9 = -0.59004360437393188f * fC2_5;
    float pSH9_9 = -0.59004360437393188f * fS2_5;
    float * _S1259 = coeffs_29 + int(24);
    float * _S1260 = coeffs_29 + int(27);
    float * _S1261 = coeffs_29 + int(30);
    float * _S1262 = coeffs_29 + int(33);
    float * _S1263 = coeffs_29 + int(36);
    float * _S1264 = coeffs_29 + int(39);
    float * _S1265 = coeffs_29 + int(42);
    float fTmp0D_5 = z_22 * (-4.68332576751708984f * z2_11 + 2.00713968276977539f);
    float fTmp1C_5 = 3.31161141395568848f * z2_11 - 0.47308734059333801f;
    float fTmp2B_5 = -1.77013075351715088f * z_22;
    float _S1266 = 1.9843134880065918f * z_22 * pSH12_10;
    float pSH20_5 = _S1266 - 1.00623059272766113f * pSH6_15;
    float pSH21_4 = fTmp0D_5 * x_25;
    float pSH19_4 = fTmp0D_5 * y_23;
    float pSH22_4 = fTmp1C_5 * fC1_11;
    float pSH18_4 = fTmp1C_5 * fS1_11;
    float pSH23_4 = fTmp2B_5 * fC2_5;
    float pSH17_4 = fTmp2B_5 * fS2_5;
    float pSH24_4 = 0.62583571672439575f * (x_25 * fC2_5 - y_23 * fS2_5);
    float pSH16_4 = 0.62583571672439575f * (x_25 * fS2_5 + y_23 * fC2_5);
    float * _S1267 = coeffs_29 + int(45);
    float * _S1268 = coeffs_29 + int(48);
    float * _S1269 = coeffs_29 + int(51);
    float * _S1270 = coeffs_29 + int(54);
    float * _S1271 = coeffs_29 + int(57);
    float * _S1272 = coeffs_29 + int(60);
    float * _S1273 = coeffs_29 + int(63);
    float * _S1274 = coeffs_29 + int(66);
    float * _S1275 = coeffs_29 + int(69);
    float * _S1276 = coeffs_29 + int(1);
    float * _S1277 = coeffs_29 + int(4);
    float * _S1278 = coeffs_29 + int(7);
    float * _S1279 = coeffs_29 + int(10);
    float * _S1280 = coeffs_29 + int(13);
    float * _S1281 = coeffs_29 + int(16);
    float * _S1282 = coeffs_29 + int(19);
    float * _S1283 = coeffs_29 + int(22);
    float * _S1284 = coeffs_29 + int(25);
    float * _S1285 = coeffs_29 + int(28);
    float * _S1286 = coeffs_29 + int(31);
    float * _S1287 = coeffs_29 + int(34);
    float * _S1288 = coeffs_29 + int(37);
    float * _S1289 = coeffs_29 + int(40);
    float * _S1290 = coeffs_29 + int(43);
    float * _S1291 = coeffs_29 + int(46);
    float * _S1292 = coeffs_29 + int(49);
    float * _S1293 = coeffs_29 + int(52);
    float * _S1294 = coeffs_29 + int(55);
    float * _S1295 = coeffs_29 + int(58);
    float * _S1296 = coeffs_29 + int(61);
    float * _S1297 = coeffs_29 + int(64);
    float * _S1298 = coeffs_29 + int(67);
    float * _S1299 = coeffs_29 + int(70);
    float * _S1300 = coeffs_29 + int(2);
    float * _S1301 = coeffs_29 + int(5);
    float * _S1302 = coeffs_29 + int(8);
    float * _S1303 = coeffs_29 + int(11);
    float * _S1304 = coeffs_29 + int(14);
    float * _S1305 = coeffs_29 + int(17);
    float * _S1306 = coeffs_29 + int(20);
    float * _S1307 = coeffs_29 + int(23);
    float * _S1308 = coeffs_29 + int(26);
    float * _S1309 = coeffs_29 + int(29);
    float * _S1310 = coeffs_29 + int(32);
    float * _S1311 = coeffs_29 + int(35);
    float * _S1312 = coeffs_29 + int(38);
    float * _S1313 = coeffs_29 + int(41);
    float * _S1314 = coeffs_29 + int(44);
    float * _S1315 = coeffs_29 + int(47);
    float * _S1316 = coeffs_29 + int(50);
    float * _S1317 = coeffs_29 + int(53);
    float * _S1318 = coeffs_29 + int(56);
    float * _S1319 = coeffs_29 + int(59);
    float * _S1320 = coeffs_29 + int(62);
    float * _S1321 = coeffs_29 + int(65);
    float * _S1322 = coeffs_29 + int(68);
    float * _S1323 = coeffs_29 + int(71);
    float3  _S1324 = v_colors_19 * make_float3 (float((0.282094806432724f * coeff_dc_29.x + 0.48860251903533936f * (_S1249 * *_S1250 + z_22 * *_S1251 - x_25 * *_S1252) + (pSH4_14 * *_S1254 + pSH5_14 * *_S1255 + pSH6_15 * *_S1256 + pSH7_14 * *_S1257 + pSH8_14 * *_S1258) + (pSH9_9 * *_S1259 + pSH10_9 * *_S1260 + pSH11_9 * *_S1261 + pSH12_10 * *_S1262 + pSH13_9 * *_S1263 + pSH14_9 * *_S1264 + pSH15_9 * *_S1265) + (pSH16_4 * *_S1267 + pSH17_4 * *_S1268 + pSH18_4 * *_S1269 + pSH19_4 * *_S1270 + pSH20_5 * *_S1271 + pSH21_4 * *_S1272 + pSH22_4 * *_S1273 + pSH23_4 * *_S1274 + pSH24_4 * *_S1275)) >= -0.5f), float((0.282094806432724f * coeff_dc_29.y + 0.48860251903533936f * (_S1249 * *_S1276 + z_22 * *_S1277 - x_25 * *_S1278) + (pSH4_14 * *_S1279 + pSH5_14 * *_S1280 + pSH6_15 * *_S1281 + pSH7_14 * *_S1282 + pSH8_14 * *_S1283) + (pSH9_9 * *_S1284 + pSH10_9 * *_S1285 + pSH11_9 * *_S1286 + pSH12_10 * *_S1287 + pSH13_9 * *_S1288 + pSH14_9 * *_S1289 + pSH15_9 * *_S1290) + (pSH16_4 * *_S1291 + pSH17_4 * *_S1292 + pSH18_4 * *_S1293 + pSH19_4 * *_S1294 + pSH20_5 * *_S1295 + pSH21_4 * *_S1296 + pSH22_4 * *_S1297 + pSH23_4 * *_S1298 + pSH24_4 * *_S1299)) >= -0.5f), float((0.282094806432724f * coeff_dc_29.z + 0.48860251903533936f * (_S1249 * *_S1300 + z_22 * *_S1301 - x_25 * *_S1302) + (pSH4_14 * *_S1303 + pSH5_14 * *_S1304 + pSH6_15 * *_S1305 + pSH7_14 * *_S1306 + pSH8_14 * *_S1307) + (pSH9_9 * *_S1308 + pSH10_9 * *_S1309 + pSH11_9 * *_S1310 + pSH12_10 * *_S1311 + pSH13_9 * *_S1312 + pSH14_9 * *_S1313 + pSH15_9 * *_S1314) + (pSH16_4 * *_S1315 + pSH17_4 * *_S1316 + pSH18_4 * *_S1317 + pSH19_4 * *_S1318 + pSH20_5 * *_S1319 + pSH21_4 * *_S1320 + pSH22_4 * *_S1321 + pSH23_4 * *_S1322 + pSH24_4 * *_S1323)) >= -0.5f));
    float _S1325 = _S1324.x;
    *&(v_coeff_dc_19->x) = *&(v_coeff_dc_19->x) + 0.282094806432724f * _S1325;
    float _S1326 = -0.48860251903533936f * y_23;
    float temp_128 = _S1326 * _S1325;
    bool _S1327;
    if((F32_isfinite((temp_128))))
    {
        _S1327 = temp_128 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1328 = atomicAdd(v_coeffs_19 + int(0), temp_128);
    }
    float _S1329 = 0.48860251903533936f * z_22;
    float temp_129 = _S1329 * _S1325;
    if((F32_isfinite((temp_129))))
    {
        _S1327 = temp_129 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1330 = atomicAdd(v_coeffs_19 + int(3), temp_129);
    }
    float _S1331 = -0.48860251903533936f * x_25;
    float temp_130 = _S1331 * _S1325;
    if((F32_isfinite((temp_130))))
    {
        _S1327 = temp_130 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1332 = atomicAdd(v_coeffs_19 + int(6), temp_130);
    }
    float _S1333 = -0.48860251903533936f * *_S1252 * _S1325;
    float _S1334 = -0.48860251903533936f * *_S1250 * _S1325;
    float _S1335 = 0.48860251903533936f * *_S1251 * _S1325;
    float temp_131 = pSH4_14 * _S1325;
    if((F32_isfinite((temp_131))))
    {
        _S1327 = temp_131 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1336 = atomicAdd(v_coeffs_19 + int(9), temp_131);
    }
    float temp_132 = pSH5_14 * _S1325;
    if((F32_isfinite((temp_132))))
    {
        _S1327 = temp_132 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1337 = atomicAdd(v_coeffs_19 + int(12), temp_132);
    }
    float temp_133 = pSH6_15 * _S1325;
    if((F32_isfinite((temp_133))))
    {
        _S1327 = temp_133 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1338 = atomicAdd(v_coeffs_19 + int(15), temp_133);
    }
    float temp_134 = pSH7_14 * _S1325;
    if((F32_isfinite((temp_134))))
    {
        _S1327 = temp_134 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1339 = atomicAdd(v_coeffs_19 + int(18), temp_134);
    }
    float temp_135 = pSH8_14 * _S1325;
    if((F32_isfinite((temp_135))))
    {
        _S1327 = temp_135 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1340 = atomicAdd(v_coeffs_19 + int(21), temp_135);
    }
    float fC1_y_7 = -2.0f * y_23;
    float fS1_x_7 = 2.0f * y_23;
    float pSH6_z_7 = 1.89234936237335205f * z_22;
    float pSH7_z_5 = -1.09254848957061768f * x_25;
    float pSH5_z_5 = -1.09254848957061768f * y_23;
    float pSH8_x_11 = 0.54627424478530884f * _S1253;
    float pSH8_y_5 = 0.54627424478530884f * fC1_y_7;
    float pSH4_x_5 = 0.54627424478530884f * fS1_x_7;
    float v_x_18 = _S1333 + _S1325 * (pSH4_x_5 * *_S1254 + pSH8_x_11 * *_S1258 + fTmp0B_17 * *_S1257);
    float v_y_18 = _S1334 + _S1325 * (pSH8_x_11 * *_S1254 + pSH8_y_5 * *_S1258 + fTmp0B_17 * *_S1255);
    float v_z_18 = _S1335 + _S1325 * (pSH6_z_7 * *_S1256 + pSH7_z_5 * *_S1257 + pSH5_z_5 * *_S1255);
    float temp_136 = pSH9_9 * _S1325;
    if((F32_isfinite((temp_136))))
    {
        _S1327 = temp_136 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1341 = atomicAdd(v_coeffs_19 + int(24), temp_136);
    }
    float temp_137 = pSH10_9 * _S1325;
    if((F32_isfinite((temp_137))))
    {
        _S1327 = temp_137 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1342 = atomicAdd(v_coeffs_19 + int(27), temp_137);
    }
    float temp_138 = pSH11_9 * _S1325;
    if((F32_isfinite((temp_138))))
    {
        _S1327 = temp_138 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1343 = atomicAdd(v_coeffs_19 + int(30), temp_138);
    }
    float temp_139 = pSH12_10 * _S1325;
    if((F32_isfinite((temp_139))))
    {
        _S1327 = temp_139 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1344 = atomicAdd(v_coeffs_19 + int(33), temp_139);
    }
    float temp_140 = pSH13_9 * _S1325;
    if((F32_isfinite((temp_140))))
    {
        _S1327 = temp_140 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1345 = atomicAdd(v_coeffs_19 + int(36), temp_140);
    }
    float temp_141 = pSH14_9 * _S1325;
    if((F32_isfinite((temp_141))))
    {
        _S1327 = temp_141 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1346 = atomicAdd(v_coeffs_19 + int(39), temp_141);
    }
    float temp_142 = pSH15_9 * _S1325;
    if((F32_isfinite((temp_142))))
    {
        _S1327 = temp_142 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1347 = atomicAdd(v_coeffs_19 + int(42), temp_142);
    }
    float fTmp0C_z_7 = -4.57045793533325195f * z_22;
    float _S1348 = x_25 * _S1253;
    float fC2_x_3 = fC1_11 + _S1348 - y_23 * fS1_x_7;
    float _S1349 = y_23 * _S1253;
    float fC2_y_3 = x_25 * fC1_y_7 - fS1_11 - _S1349;
    float fS2_x_3 = fS1_11 + x_25 * fS1_x_7 + _S1349;
    float fS2_y_3 = _S1348 + fC1_11 + y_23 * fC1_y_7;
    float pSH12_z_5 = 5.59764480590820312f * z2_11 - 1.11952900886535645f;
    float pSH13_z_3 = fTmp0C_z_7 * x_25;
    float pSH11_z_3 = fTmp0C_z_7 * y_23;
    float pSH14_x_7 = fTmp1B_11 * _S1253;
    float pSH14_y_3 = fTmp1B_11 * fC1_y_7;
    float pSH14_z_3 = 1.44530570507049561f * fC1_11;
    float pSH10_x_3 = fTmp1B_11 * fS1_x_7;
    float pSH10_z_3 = 1.44530570507049561f * fS1_11;
    float pSH15_x_3 = -0.59004360437393188f * fC2_x_3;
    float pSH15_y_3 = -0.59004360437393188f * fC2_y_3;
    float pSH9_x_3 = -0.59004360437393188f * fS2_x_3;
    float pSH9_y_3 = -0.59004360437393188f * fS2_y_3;
    float v_x_19 = v_x_18 + _S1325 * (pSH9_x_3 * *_S1259 + pSH15_x_3 * *_S1265 + pSH10_x_3 * *_S1260 + pSH14_x_7 * *_S1264 + fTmp0C_11 * *_S1263);
    float v_y_19 = v_y_18 + _S1325 * (pSH9_y_3 * *_S1259 + pSH15_y_3 * *_S1265 + pSH14_x_7 * *_S1260 + pSH14_y_3 * *_S1264 + fTmp0C_11 * *_S1261);
    float v_z_19 = v_z_18 + _S1325 * (pSH12_z_5 * *_S1262 + pSH13_z_3 * *_S1263 + pSH11_z_3 * *_S1261 + pSH14_z_3 * *_S1264 + pSH10_z_3 * *_S1260);
    float pSH20_6 = _S1266 + -1.00623059272766113f * pSH6_15;
    float temp_143 = pSH16_4 * _S1325;
    if((F32_isfinite((temp_143))))
    {
        _S1327 = temp_143 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1350 = atomicAdd(v_coeffs_19 + int(45), temp_143);
    }
    float temp_144 = pSH17_4 * _S1325;
    if((F32_isfinite((temp_144))))
    {
        _S1327 = temp_144 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1351 = atomicAdd(v_coeffs_19 + int(48), temp_144);
    }
    float temp_145 = pSH18_4 * _S1325;
    if((F32_isfinite((temp_145))))
    {
        _S1327 = temp_145 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1352 = atomicAdd(v_coeffs_19 + int(51), temp_145);
    }
    float temp_146 = pSH19_4 * _S1325;
    if((F32_isfinite((temp_146))))
    {
        _S1327 = temp_146 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1353 = atomicAdd(v_coeffs_19 + int(54), temp_146);
    }
    float temp_147 = pSH20_6 * _S1325;
    if((F32_isfinite((temp_147))))
    {
        _S1327 = temp_147 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1354 = atomicAdd(v_coeffs_19 + int(57), temp_147);
    }
    float temp_148 = pSH21_4 * _S1325;
    if((F32_isfinite((temp_148))))
    {
        _S1327 = temp_148 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1355 = atomicAdd(v_coeffs_19 + int(60), temp_148);
    }
    float temp_149 = pSH22_4 * _S1325;
    if((F32_isfinite((temp_149))))
    {
        _S1327 = temp_149 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1356 = atomicAdd(v_coeffs_19 + int(63), temp_149);
    }
    float temp_150 = pSH23_4 * _S1325;
    if((F32_isfinite((temp_150))))
    {
        _S1327 = temp_150 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1357 = atomicAdd(v_coeffs_19 + int(66), temp_150);
    }
    float temp_151 = pSH24_4 * _S1325;
    if((F32_isfinite((temp_151))))
    {
        _S1327 = temp_151 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1358 = atomicAdd(v_coeffs_19 + int(69), temp_151);
    }
    float fTmp0D_z_3 = -14.04997730255126953f * z2_11 + 2.00713968276977539f;
    float fTmp1C_z_3 = 6.62322282791137695f * z_22;
    float pSH20_z_1 = 1.9843134880065918f * (pSH12_10 + z_22 * pSH12_z_5) + -1.00623059272766113f * pSH6_z_7;
    float pSH21_z_1 = fTmp0D_z_3 * x_25;
    float pSH19_z_1 = fTmp0D_z_3 * y_23;
    float pSH22_x_3 = fTmp1C_5 * _S1253;
    float pSH22_y_1 = fTmp1C_5 * fC1_y_7;
    float pSH22_z_1 = fTmp1C_z_3 * fC1_11;
    float pSH18_x_1 = fTmp1C_5 * fS1_x_7;
    float pSH18_z_1 = fTmp1C_z_3 * fS1_11;
    float pSH23_x_1 = fTmp2B_5 * fC2_x_3;
    float pSH23_y_1 = fTmp2B_5 * fC2_y_3;
    float pSH23_z_1 = -1.77013075351715088f * fC2_5;
    float pSH17_x_1 = fTmp2B_5 * fS2_x_3;
    float pSH17_y_1 = fTmp2B_5 * fS2_y_3;
    float pSH17_z_1 = -1.77013075351715088f * fS2_5;
    float pSH24_x_1 = 0.62583571672439575f * (fC2_5 + x_25 * fC2_x_3 - y_23 * fS2_x_3);
    float pSH24_y_1 = 0.62583571672439575f * (x_25 * fC2_y_3 - fS2_5 - y_23 * fS2_y_3);
    float pSH16_x_1 = 0.62583571672439575f * (fS2_5 + y_23 * fC2_x_3 + x_25 * fS2_x_3);
    float pSH16_y_1 = 0.62583571672439575f * (x_25 * fS2_y_3 + fC2_5 + y_23 * fC2_y_3);
    float3  dir_n_15 = make_float3 (x_25, y_23, z_22);
    float3  v_dir_n_29 = make_float3 (v_x_19 + _S1325 * (pSH16_x_1 * *_S1267 + pSH24_x_1 * *_S1275 + pSH17_x_1 * *_S1268 + pSH23_x_1 * *_S1274 + pSH18_x_1 * *_S1269 + pSH22_x_3 * *_S1273 + fTmp0D_5 * *_S1272), v_y_19 + _S1325 * (pSH16_y_1 * *_S1267 + pSH24_y_1 * *_S1275 + pSH17_y_1 * *_S1268 + pSH23_y_1 * *_S1274 + pSH22_x_3 * *_S1269 + pSH22_y_1 * *_S1273 + fTmp0D_5 * *_S1270), v_z_19 + _S1325 * (pSH20_z_1 * *_S1271 + pSH21_z_1 * *_S1272 + pSH19_z_1 * *_S1270 + pSH22_z_1 * *_S1273 + pSH18_z_1 * *_S1269 + pSH23_z_1 * *_S1274 + pSH17_z_1 * *_S1268));
    float3  _S1359 = (v_dir_n_29 - make_float3 (dot_0(v_dir_n_29, dir_n_15)) * dir_n_15) * make_float3 (inv_norm_23);
    float _S1360 = _S1324.y;
    *&(v_coeff_dc_19->y) = *&(v_coeff_dc_19->y) + 0.282094806432724f * _S1360;
    float temp_152 = _S1326 * _S1360;
    if((F32_isfinite((temp_152))))
    {
        _S1327 = temp_152 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1361 = atomicAdd(v_coeffs_19 + int(1), temp_152);
    }
    float temp_153 = _S1329 * _S1360;
    if((F32_isfinite((temp_153))))
    {
        _S1327 = temp_153 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1362 = atomicAdd(v_coeffs_19 + int(4), temp_153);
    }
    float temp_154 = _S1331 * _S1360;
    if((F32_isfinite((temp_154))))
    {
        _S1327 = temp_154 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1363 = atomicAdd(v_coeffs_19 + int(7), temp_154);
    }
    float _S1364 = -0.48860251903533936f * *_S1278 * _S1360;
    float _S1365 = -0.48860251903533936f * *_S1276 * _S1360;
    float _S1366 = 0.48860251903533936f * *_S1277 * _S1360;
    float temp_155 = pSH4_14 * _S1360;
    if((F32_isfinite((temp_155))))
    {
        _S1327 = temp_155 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1367 = atomicAdd(v_coeffs_19 + int(10), temp_155);
    }
    float temp_156 = pSH5_14 * _S1360;
    if((F32_isfinite((temp_156))))
    {
        _S1327 = temp_156 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1368 = atomicAdd(v_coeffs_19 + int(13), temp_156);
    }
    float temp_157 = pSH6_15 * _S1360;
    if((F32_isfinite((temp_157))))
    {
        _S1327 = temp_157 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1369 = atomicAdd(v_coeffs_19 + int(16), temp_157);
    }
    float temp_158 = pSH7_14 * _S1360;
    if((F32_isfinite((temp_158))))
    {
        _S1327 = temp_158 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1370 = atomicAdd(v_coeffs_19 + int(19), temp_158);
    }
    float temp_159 = pSH8_14 * _S1360;
    if((F32_isfinite((temp_159))))
    {
        _S1327 = temp_159 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1371 = atomicAdd(v_coeffs_19 + int(22), temp_159);
    }
    float v_x_20 = _S1364 + _S1360 * (pSH4_x_5 * *_S1279 + pSH8_x_11 * *_S1283 + fTmp0B_17 * *_S1282);
    float v_y_20 = _S1365 + _S1360 * (pSH8_x_11 * *_S1279 + pSH8_y_5 * *_S1283 + fTmp0B_17 * *_S1280);
    float v_z_20 = _S1366 + _S1360 * (pSH6_z_7 * *_S1281 + pSH7_z_5 * *_S1282 + pSH5_z_5 * *_S1280);
    float temp_160 = pSH9_9 * _S1360;
    if((F32_isfinite((temp_160))))
    {
        _S1327 = temp_160 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1372 = atomicAdd(v_coeffs_19 + int(25), temp_160);
    }
    float temp_161 = pSH10_9 * _S1360;
    if((F32_isfinite((temp_161))))
    {
        _S1327 = temp_161 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1373 = atomicAdd(v_coeffs_19 + int(28), temp_161);
    }
    float temp_162 = pSH11_9 * _S1360;
    if((F32_isfinite((temp_162))))
    {
        _S1327 = temp_162 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1374 = atomicAdd(v_coeffs_19 + int(31), temp_162);
    }
    float temp_163 = pSH12_10 * _S1360;
    if((F32_isfinite((temp_163))))
    {
        _S1327 = temp_163 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1375 = atomicAdd(v_coeffs_19 + int(34), temp_163);
    }
    float temp_164 = pSH13_9 * _S1360;
    if((F32_isfinite((temp_164))))
    {
        _S1327 = temp_164 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1376 = atomicAdd(v_coeffs_19 + int(37), temp_164);
    }
    float temp_165 = pSH14_9 * _S1360;
    if((F32_isfinite((temp_165))))
    {
        _S1327 = temp_165 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1377 = atomicAdd(v_coeffs_19 + int(40), temp_165);
    }
    float temp_166 = pSH15_9 * _S1360;
    if((F32_isfinite((temp_166))))
    {
        _S1327 = temp_166 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1378 = atomicAdd(v_coeffs_19 + int(43), temp_166);
    }
    float v_x_21 = v_x_20 + _S1360 * (pSH9_x_3 * *_S1284 + pSH15_x_3 * *_S1290 + pSH10_x_3 * *_S1285 + pSH14_x_7 * *_S1289 + fTmp0C_11 * *_S1288);
    float v_y_21 = v_y_20 + _S1360 * (pSH9_y_3 * *_S1284 + pSH15_y_3 * *_S1290 + pSH14_x_7 * *_S1285 + pSH14_y_3 * *_S1289 + fTmp0C_11 * *_S1286);
    float v_z_21 = v_z_20 + _S1360 * (pSH12_z_5 * *_S1287 + pSH13_z_3 * *_S1288 + pSH11_z_3 * *_S1286 + pSH14_z_3 * *_S1289 + pSH10_z_3 * *_S1285);
    float temp_167 = pSH16_4 * _S1360;
    if((F32_isfinite((temp_167))))
    {
        _S1327 = temp_167 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1379 = atomicAdd(v_coeffs_19 + int(46), temp_167);
    }
    float temp_168 = pSH17_4 * _S1360;
    if((F32_isfinite((temp_168))))
    {
        _S1327 = temp_168 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1380 = atomicAdd(v_coeffs_19 + int(49), temp_168);
    }
    float temp_169 = pSH18_4 * _S1360;
    if((F32_isfinite((temp_169))))
    {
        _S1327 = temp_169 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1381 = atomicAdd(v_coeffs_19 + int(52), temp_169);
    }
    float temp_170 = pSH19_4 * _S1360;
    if((F32_isfinite((temp_170))))
    {
        _S1327 = temp_170 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1382 = atomicAdd(v_coeffs_19 + int(55), temp_170);
    }
    float temp_171 = pSH20_6 * _S1360;
    if((F32_isfinite((temp_171))))
    {
        _S1327 = temp_171 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1383 = atomicAdd(v_coeffs_19 + int(58), temp_171);
    }
    float temp_172 = pSH21_4 * _S1360;
    if((F32_isfinite((temp_172))))
    {
        _S1327 = temp_172 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1384 = atomicAdd(v_coeffs_19 + int(61), temp_172);
    }
    float temp_173 = pSH22_4 * _S1360;
    if((F32_isfinite((temp_173))))
    {
        _S1327 = temp_173 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1385 = atomicAdd(v_coeffs_19 + int(64), temp_173);
    }
    float temp_174 = pSH23_4 * _S1360;
    if((F32_isfinite((temp_174))))
    {
        _S1327 = temp_174 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1386 = atomicAdd(v_coeffs_19 + int(67), temp_174);
    }
    float temp_175 = pSH24_4 * _S1360;
    if((F32_isfinite((temp_175))))
    {
        _S1327 = temp_175 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1387 = atomicAdd(v_coeffs_19 + int(70), temp_175);
    }
    float3  v_dir_n_30 = make_float3 (v_x_21 + _S1360 * (pSH16_x_1 * *_S1291 + pSH24_x_1 * *_S1299 + pSH17_x_1 * *_S1292 + pSH23_x_1 * *_S1298 + pSH18_x_1 * *_S1293 + pSH22_x_3 * *_S1297 + fTmp0D_5 * *_S1296), v_y_21 + _S1360 * (pSH16_y_1 * *_S1291 + pSH24_y_1 * *_S1299 + pSH17_y_1 * *_S1292 + pSH23_y_1 * *_S1298 + pSH22_x_3 * *_S1293 + pSH22_y_1 * *_S1297 + fTmp0D_5 * *_S1294), v_z_21 + _S1360 * (pSH20_z_1 * *_S1295 + pSH21_z_1 * *_S1296 + pSH19_z_1 * *_S1294 + pSH22_z_1 * *_S1297 + pSH18_z_1 * *_S1293 + pSH23_z_1 * *_S1298 + pSH17_z_1 * *_S1292));
    float3  v_viewdir_18 = _S1359 + (v_dir_n_30 - make_float3 (dot_0(v_dir_n_30, dir_n_15)) * dir_n_15) * make_float3 (inv_norm_23);
    float _S1388 = _S1324.z;
    *&(v_coeff_dc_19->z) = *&(v_coeff_dc_19->z) + 0.282094806432724f * _S1388;
    float temp_176 = _S1326 * _S1388;
    if((F32_isfinite((temp_176))))
    {
        _S1327 = temp_176 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1389 = atomicAdd(v_coeffs_19 + int(2), temp_176);
    }
    float temp_177 = _S1329 * _S1388;
    if((F32_isfinite((temp_177))))
    {
        _S1327 = temp_177 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1390 = atomicAdd(v_coeffs_19 + int(5), temp_177);
    }
    float temp_178 = _S1331 * _S1388;
    if((F32_isfinite((temp_178))))
    {
        _S1327 = temp_178 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1391 = atomicAdd(v_coeffs_19 + int(8), temp_178);
    }
    float _S1392 = -0.48860251903533936f * *_S1302 * _S1388;
    float _S1393 = -0.48860251903533936f * *_S1300 * _S1388;
    float _S1394 = 0.48860251903533936f * *_S1301 * _S1388;
    float temp_179 = pSH4_14 * _S1388;
    if((F32_isfinite((temp_179))))
    {
        _S1327 = temp_179 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1395 = atomicAdd(v_coeffs_19 + int(11), temp_179);
    }
    float temp_180 = pSH5_14 * _S1388;
    if((F32_isfinite((temp_180))))
    {
        _S1327 = temp_180 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1396 = atomicAdd(v_coeffs_19 + int(14), temp_180);
    }
    float temp_181 = pSH6_15 * _S1388;
    if((F32_isfinite((temp_181))))
    {
        _S1327 = temp_181 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1397 = atomicAdd(v_coeffs_19 + int(17), temp_181);
    }
    float temp_182 = pSH7_14 * _S1388;
    if((F32_isfinite((temp_182))))
    {
        _S1327 = temp_182 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1398 = atomicAdd(v_coeffs_19 + int(20), temp_182);
    }
    float temp_183 = pSH8_14 * _S1388;
    if((F32_isfinite((temp_183))))
    {
        _S1327 = temp_183 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1399 = atomicAdd(v_coeffs_19 + int(23), temp_183);
    }
    float v_x_22 = _S1392 + _S1388 * (pSH4_x_5 * *_S1303 + pSH8_x_11 * *_S1307 + fTmp0B_17 * *_S1306);
    float v_y_22 = _S1393 + _S1388 * (pSH8_x_11 * *_S1303 + pSH8_y_5 * *_S1307 + fTmp0B_17 * *_S1304);
    float v_z_22 = _S1394 + _S1388 * (pSH6_z_7 * *_S1305 + pSH7_z_5 * *_S1306 + pSH5_z_5 * *_S1304);
    float temp_184 = pSH9_9 * _S1388;
    if((F32_isfinite((temp_184))))
    {
        _S1327 = temp_184 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1400 = atomicAdd(v_coeffs_19 + int(26), temp_184);
    }
    float temp_185 = pSH10_9 * _S1388;
    if((F32_isfinite((temp_185))))
    {
        _S1327 = temp_185 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1401 = atomicAdd(v_coeffs_19 + int(29), temp_185);
    }
    float temp_186 = pSH11_9 * _S1388;
    if((F32_isfinite((temp_186))))
    {
        _S1327 = temp_186 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1402 = atomicAdd(v_coeffs_19 + int(32), temp_186);
    }
    float temp_187 = pSH12_10 * _S1388;
    if((F32_isfinite((temp_187))))
    {
        _S1327 = temp_187 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1403 = atomicAdd(v_coeffs_19 + int(35), temp_187);
    }
    float temp_188 = pSH13_9 * _S1388;
    if((F32_isfinite((temp_188))))
    {
        _S1327 = temp_188 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1404 = atomicAdd(v_coeffs_19 + int(38), temp_188);
    }
    float temp_189 = pSH14_9 * _S1388;
    if((F32_isfinite((temp_189))))
    {
        _S1327 = temp_189 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1405 = atomicAdd(v_coeffs_19 + int(41), temp_189);
    }
    float temp_190 = pSH15_9 * _S1388;
    if((F32_isfinite((temp_190))))
    {
        _S1327 = temp_190 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1406 = atomicAdd(v_coeffs_19 + int(44), temp_190);
    }
    float v_x_23 = v_x_22 + _S1388 * (pSH9_x_3 * *_S1308 + pSH15_x_3 * *_S1314 + pSH10_x_3 * *_S1309 + pSH14_x_7 * *_S1313 + fTmp0C_11 * *_S1312);
    float v_y_23 = v_y_22 + _S1388 * (pSH9_y_3 * *_S1308 + pSH15_y_3 * *_S1314 + pSH14_x_7 * *_S1309 + pSH14_y_3 * *_S1313 + fTmp0C_11 * *_S1310);
    float v_z_23 = v_z_22 + _S1388 * (pSH12_z_5 * *_S1311 + pSH13_z_3 * *_S1312 + pSH11_z_3 * *_S1310 + pSH14_z_3 * *_S1313 + pSH10_z_3 * *_S1309);
    float temp_191 = pSH16_4 * _S1388;
    if((F32_isfinite((temp_191))))
    {
        _S1327 = temp_191 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1407 = atomicAdd(v_coeffs_19 + int(47), temp_191);
    }
    float temp_192 = pSH17_4 * _S1388;
    if((F32_isfinite((temp_192))))
    {
        _S1327 = temp_192 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1408 = atomicAdd(v_coeffs_19 + int(50), temp_192);
    }
    float temp_193 = pSH18_4 * _S1388;
    if((F32_isfinite((temp_193))))
    {
        _S1327 = temp_193 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1409 = atomicAdd(v_coeffs_19 + int(53), temp_193);
    }
    float temp_194 = pSH19_4 * _S1388;
    if((F32_isfinite((temp_194))))
    {
        _S1327 = temp_194 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1410 = atomicAdd(v_coeffs_19 + int(56), temp_194);
    }
    float temp_195 = pSH20_6 * _S1388;
    if((F32_isfinite((temp_195))))
    {
        _S1327 = temp_195 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1411 = atomicAdd(v_coeffs_19 + int(59), temp_195);
    }
    float temp_196 = pSH21_4 * _S1388;
    if((F32_isfinite((temp_196))))
    {
        _S1327 = temp_196 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1412 = atomicAdd(v_coeffs_19 + int(62), temp_196);
    }
    float temp_197 = pSH22_4 * _S1388;
    if((F32_isfinite((temp_197))))
    {
        _S1327 = temp_197 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1413 = atomicAdd(v_coeffs_19 + int(65), temp_197);
    }
    float temp_198 = pSH23_4 * _S1388;
    if((F32_isfinite((temp_198))))
    {
        _S1327 = temp_198 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1414 = atomicAdd(v_coeffs_19 + int(68), temp_198);
    }
    float temp_199 = pSH24_4 * _S1388;
    if((F32_isfinite((temp_199))))
    {
        _S1327 = temp_199 != 0.0f;
    }
    else
    {
        _S1327 = false;
    }
    if(_S1327)
    {
        float _S1415 = atomicAdd(v_coeffs_19 + int(71), temp_199);
    }
    float3  v_dir_n_31 = make_float3 (v_x_23 + _S1388 * (pSH16_x_1 * *_S1315 + pSH24_x_1 * *_S1323 + pSH17_x_1 * *_S1316 + pSH23_x_1 * *_S1322 + pSH18_x_1 * *_S1317 + pSH22_x_3 * *_S1321 + fTmp0D_5 * *_S1320), v_y_23 + _S1388 * (pSH16_y_1 * *_S1315 + pSH24_y_1 * *_S1323 + pSH17_y_1 * *_S1316 + pSH23_y_1 * *_S1322 + pSH22_x_3 * *_S1317 + pSH22_y_1 * *_S1321 + fTmp0D_5 * *_S1318), v_z_23 + _S1388 * (pSH20_z_1 * *_S1319 + pSH21_z_1 * *_S1320 + pSH19_z_1 * *_S1318 + pSH22_z_1 * *_S1321 + pSH18_z_1 * *_S1317 + pSH23_z_1 * *_S1322 + pSH17_z_1 * *_S1316));
    float3  v_viewdir_19 = v_viewdir_18 + (v_dir_n_31 - make_float3 (dot_0(v_dir_n_31, dir_n_15)) * dir_n_15) * make_float3 (inv_norm_23);
    Matrix<float, 3, 3>  _S1416 = makeMatrix<float, 3, 3> (0.0f);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S1417;
    (&_S1417)->primal_0 = _S1244;
    (&_S1417)->differential_0 = _S1416;
    float3  _S1418 = make_float3 (0.0f);
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S1419;
    (&_S1419)->primal_0 = t_29;
    (&_S1419)->differential_0 = _S1418;
    s_bwd_prop_mul_0(&_S1417, &_S1419, v_viewdir_19);
    Matrix<float, 3, 3>  _S1420 = transpose_0(_S1417.differential_0);
    *v_mean_19 = *v_mean_19 + v_viewdir_19;
    *v_R_19 = *v_R_19 + _S1420;
    *v_t_19 = *v_t_19 + _S1419.differential_0;
    return;
}

inline __device__ float3  sh0_to_color_dir(float3  dir_0, float3  coeff_dc_30, float3  * coeffs_30)
{
    return make_float3 (0.282094806432724f) * coeff_dc_30;
}

inline __device__ float3  sh1_to_color_dir(float3  dir_1, float3  coeff_dc_31, float3  * coeffs_31)
{
    float _S1421 = dir_1.x;
    float _S1422 = dir_1.y;
    float _S1423 = dir_1.z;
    float inv_norm_24 = (F32_rsqrt((_S1421 * _S1421 + _S1422 * _S1422 + _S1423 * _S1423)));
    return make_float3 (0.282094806432724f) * coeff_dc_31 + make_float3 (0.48860251903533936f) * (make_float3 (- (_S1422 * inv_norm_24)) * *(coeffs_31 + int(0)) + make_float3 (_S1423 * inv_norm_24) * *(coeffs_31 + int(1)) - make_float3 (_S1421 * inv_norm_24) * *(coeffs_31 + int(2)));
}

inline __device__ float3  sh2_to_color_dir(float3  dir_2, float3  coeff_dc_32, float3  * coeffs_32)
{
    float _S1424 = dir_2.x;
    float _S1425 = dir_2.y;
    float _S1426 = dir_2.z;
    float inv_norm_25 = (F32_rsqrt((_S1424 * _S1424 + _S1425 * _S1425 + _S1426 * _S1426)));
    float x_26 = _S1424 * inv_norm_25;
    float y_24 = _S1425 * inv_norm_25;
    float z_23 = _S1426 * inv_norm_25;
    float fTmp0B_18 = -1.09254848957061768f * z_23;
    return make_float3 (0.282094806432724f) * coeff_dc_32 + make_float3 (0.48860251903533936f) * (make_float3 (- y_24) * *(coeffs_32 + int(0)) + make_float3 (z_23) * *(coeffs_32 + int(1)) - make_float3 (x_26) * *(coeffs_32 + int(2))) + (make_float3 (0.54627424478530884f * (2.0f * x_26 * y_24)) * *(coeffs_32 + int(3)) + make_float3 (fTmp0B_18 * y_24) * *(coeffs_32 + int(4)) + make_float3 (0.94617468118667603f * (z_23 * z_23) - 0.31539157032966614f) * *(coeffs_32 + int(5)) + make_float3 (fTmp0B_18 * x_26) * *(coeffs_32 + int(6)) + make_float3 (0.54627424478530884f * (x_26 * x_26 - y_24 * y_24)) * *(coeffs_32 + int(7)));
}

inline __device__ float3  sh3_to_color_dir(float3  dir_3, float3  coeff_dc_33, float3  * coeffs_33)
{
    float _S1427 = dir_3.x;
    float _S1428 = dir_3.y;
    float _S1429 = dir_3.z;
    float inv_norm_26 = (F32_rsqrt((_S1427 * _S1427 + _S1428 * _S1428 + _S1429 * _S1429)));
    float x_27 = _S1427 * inv_norm_26;
    float y_25 = _S1428 * inv_norm_26;
    float z_24 = _S1429 * inv_norm_26;
    float z2_12 = z_24 * z_24;
    float fTmp0B_19 = -1.09254848957061768f * z_24;
    float fC1_12 = x_27 * x_27 - y_25 * y_25;
    float fS1_12 = 2.0f * x_27 * y_25;
    float fTmp0C_12 = -2.28522896766662598f * z2_12 + 0.4570457935333252f;
    float fTmp1B_12 = 1.44530570507049561f * z_24;
    return make_float3 (0.282094806432724f) * coeff_dc_33 + make_float3 (0.48860251903533936f) * (make_float3 (- y_25) * *(coeffs_33 + int(0)) + make_float3 (z_24) * *(coeffs_33 + int(1)) - make_float3 (x_27) * *(coeffs_33 + int(2))) + (make_float3 (0.54627424478530884f * fS1_12) * *(coeffs_33 + int(3)) + make_float3 (fTmp0B_19 * y_25) * *(coeffs_33 + int(4)) + make_float3 (0.94617468118667603f * z2_12 - 0.31539157032966614f) * *(coeffs_33 + int(5)) + make_float3 (fTmp0B_19 * x_27) * *(coeffs_33 + int(6)) + make_float3 (0.54627424478530884f * fC1_12) * *(coeffs_33 + int(7))) + (make_float3 (-0.59004360437393188f * (x_27 * fS1_12 + y_25 * fC1_12)) * *(coeffs_33 + int(8)) + make_float3 (fTmp1B_12 * fS1_12) * *(coeffs_33 + int(9)) + make_float3 (fTmp0C_12 * y_25) * *(coeffs_33 + int(10)) + make_float3 (z_24 * (1.86588168144226074f * z2_12 - 1.11952900886535645f)) * *(coeffs_33 + int(11)) + make_float3 (fTmp0C_12 * x_27) * *(coeffs_33 + int(12)) + make_float3 (fTmp1B_12 * fC1_12) * *(coeffs_33 + int(13)) + make_float3 (-0.59004360437393188f * (x_27 * fC1_12 - y_25 * fS1_12)) * *(coeffs_33 + int(14)));
}

inline __device__ float3  sh4_to_color_dir(float3  dir_4, float3  coeff_dc_34, float3  * coeffs_34)
{
    float _S1430 = dir_4.x;
    float _S1431 = dir_4.y;
    float _S1432 = dir_4.z;
    float inv_norm_27 = (F32_rsqrt((_S1430 * _S1430 + _S1431 * _S1431 + _S1432 * _S1432)));
    float x_28 = _S1430 * inv_norm_27;
    float y_26 = _S1431 * inv_norm_27;
    float z_25 = _S1432 * inv_norm_27;
    float z2_13 = z_25 * z_25;
    float fTmp0B_20 = -1.09254848957061768f * z_25;
    float fC1_13 = x_28 * x_28 - y_26 * y_26;
    float fS1_13 = 2.0f * x_28 * y_26;
    float pSH6_16 = 0.94617468118667603f * z2_13 - 0.31539157032966614f;
    float fTmp0C_13 = -2.28522896766662598f * z2_13 + 0.4570457935333252f;
    float fTmp1B_13 = 1.44530570507049561f * z_25;
    float fC2_6 = x_28 * fC1_13 - y_26 * fS1_13;
    float fS2_6 = x_28 * fS1_13 + y_26 * fC1_13;
    float pSH12_11 = z_25 * (1.86588168144226074f * z2_13 - 1.11952900886535645f);
    float fTmp0D_6 = z_25 * (-4.68332576751708984f * z2_13 + 2.00713968276977539f);
    float fTmp1C_6 = 3.31161141395568848f * z2_13 - 0.47308734059333801f;
    float fTmp2B_6 = -1.77013075351715088f * z_25;
    return make_float3 (0.282094806432724f) * coeff_dc_34 + make_float3 (0.48860251903533936f) * (make_float3 (- y_26) * *(coeffs_34 + int(0)) + make_float3 (z_25) * *(coeffs_34 + int(1)) - make_float3 (x_28) * *(coeffs_34 + int(2))) + (make_float3 (0.54627424478530884f * fS1_13) * *(coeffs_34 + int(3)) + make_float3 (fTmp0B_20 * y_26) * *(coeffs_34 + int(4)) + make_float3 (pSH6_16) * *(coeffs_34 + int(5)) + make_float3 (fTmp0B_20 * x_28) * *(coeffs_34 + int(6)) + make_float3 (0.54627424478530884f * fC1_13) * *(coeffs_34 + int(7))) + (make_float3 (-0.59004360437393188f * fS2_6) * *(coeffs_34 + int(8)) + make_float3 (fTmp1B_13 * fS1_13) * *(coeffs_34 + int(9)) + make_float3 (fTmp0C_13 * y_26) * *(coeffs_34 + int(10)) + make_float3 (pSH12_11) * *(coeffs_34 + int(11)) + make_float3 (fTmp0C_13 * x_28) * *(coeffs_34 + int(12)) + make_float3 (fTmp1B_13 * fC1_13) * *(coeffs_34 + int(13)) + make_float3 (-0.59004360437393188f * fC2_6) * *(coeffs_34 + int(14))) + (make_float3 (0.62583571672439575f * (x_28 * fS2_6 + y_26 * fC2_6)) * *(coeffs_34 + int(15)) + make_float3 (fTmp2B_6 * fS2_6) * *(coeffs_34 + int(16)) + make_float3 (fTmp1C_6 * fS1_13) * *(coeffs_34 + int(17)) + make_float3 (fTmp0D_6 * y_26) * *(coeffs_34 + int(18)) + make_float3 (1.9843134880065918f * z_25 * pSH12_11 - 1.00623059272766113f * pSH6_16) * *(coeffs_34 + int(19)) + make_float3 (fTmp0D_6 * x_28) * *(coeffs_34 + int(20)) + make_float3 (fTmp1C_6 * fC1_13) * *(coeffs_34 + int(21)) + make_float3 (fTmp2B_6 * fC2_6) * *(coeffs_34 + int(22)) + make_float3 (0.62583571672439575f * (x_28 * fC2_6 - y_26 * fS2_6)) * *(coeffs_34 + int(23)));
}

inline __device__ void sh_dir_coeffs_grad_add(int degree_0, float3  dir_5, float3  v_colors_20, FixedArray<float3 , 25>  * acc_0)
{
    (*acc_0)[int(0)] = (*acc_0)[int(0)] + make_float3 (0.282094806432724f) * v_colors_20;
    if(degree_0 <= int(0))
    {
        return;
    }
    float _S1433 = dir_5.x;
    float _S1434 = dir_5.y;
    float _S1435 = dir_5.z;
    float inorm_0 = (F32_rsqrt((_S1433 * _S1433 + _S1434 * _S1434 + _S1435 * _S1435)));
    float x_29 = _S1433 * inorm_0;
    float y_27 = _S1434 * inorm_0;
    float z_26 = _S1435 * inorm_0;
    (*acc_0)[int(1)] = (*acc_0)[int(1)] + make_float3 (-0.48860251903533936f * y_27) * v_colors_20;
    (*acc_0)[int(2)] = (*acc_0)[int(2)] + make_float3 (0.48860251903533936f * z_26) * v_colors_20;
    (*acc_0)[int(3)] = (*acc_0)[int(3)] + make_float3 (-0.48860251903533936f * x_29) * v_colors_20;
    if(degree_0 <= int(1))
    {
        return;
    }
    float z2_14 = z_26 * z_26;
    float fTmp0B_21 = -1.09254848957061768f * z_26;
    float fC1_14 = x_29 * x_29 - y_27 * y_27;
    float fS1_14 = 2.0f * x_29 * y_27;
    float pSH6_17 = 0.94617468118667603f * z2_14 - 0.31539157032966614f;
    (*acc_0)[int(4)] = (*acc_0)[int(4)] + make_float3 (0.54627424478530884f * fS1_14) * v_colors_20;
    (*acc_0)[int(5)] = (*acc_0)[int(5)] + make_float3 (fTmp0B_21 * y_27) * v_colors_20;
    (*acc_0)[int(6)] = (*acc_0)[int(6)] + make_float3 (pSH6_17) * v_colors_20;
    (*acc_0)[int(7)] = (*acc_0)[int(7)] + make_float3 (fTmp0B_21 * x_29) * v_colors_20;
    (*acc_0)[int(8)] = (*acc_0)[int(8)] + make_float3 (0.54627424478530884f * fC1_14) * v_colors_20;
    if(degree_0 <= int(2))
    {
        return;
    }
    float fTmp0C_14 = -2.28522896766662598f * z2_14 + 0.4570457935333252f;
    float fTmp1B_14 = 1.44530570507049561f * z_26;
    float fC2_7 = x_29 * fC1_14 - y_27 * fS1_14;
    float fS2_7 = x_29 * fS1_14 + y_27 * fC1_14;
    float pSH12_12 = z_26 * (1.86588168144226074f * z2_14 - 1.11952900886535645f);
    (*acc_0)[int(9)] = (*acc_0)[int(9)] + make_float3 (-0.59004360437393188f * fS2_7) * v_colors_20;
    (*acc_0)[int(10)] = (*acc_0)[int(10)] + make_float3 (fTmp1B_14 * fS1_14) * v_colors_20;
    (*acc_0)[int(11)] = (*acc_0)[int(11)] + make_float3 (fTmp0C_14 * y_27) * v_colors_20;
    (*acc_0)[int(12)] = (*acc_0)[int(12)] + make_float3 (pSH12_12) * v_colors_20;
    (*acc_0)[int(13)] = (*acc_0)[int(13)] + make_float3 (fTmp0C_14 * x_29) * v_colors_20;
    (*acc_0)[int(14)] = (*acc_0)[int(14)] + make_float3 (fTmp1B_14 * fC1_14) * v_colors_20;
    (*acc_0)[int(15)] = (*acc_0)[int(15)] + make_float3 (-0.59004360437393188f * fC2_7) * v_colors_20;
    if(degree_0 <= int(3))
    {
        return;
    }
    float fTmp0D_7 = z_26 * (-4.68332576751708984f * z2_14 + 2.00713968276977539f);
    float fTmp1C_7 = 3.31161141395568848f * z2_14 - 0.47308734059333801f;
    float fTmp2B_7 = -1.77013075351715088f * z_26;
    float fC3_0 = x_29 * fC2_7 - y_27 * fS2_7;
    (*acc_0)[int(16)] = (*acc_0)[int(16)] + make_float3 (0.62583571672439575f * (x_29 * fS2_7 + y_27 * fC2_7)) * v_colors_20;
    (*acc_0)[int(17)] = (*acc_0)[int(17)] + make_float3 (fTmp2B_7 * fS2_7) * v_colors_20;
    (*acc_0)[int(18)] = (*acc_0)[int(18)] + make_float3 (fTmp1C_7 * fS1_14) * v_colors_20;
    (*acc_0)[int(19)] = (*acc_0)[int(19)] + make_float3 (fTmp0D_7 * y_27) * v_colors_20;
    (*acc_0)[int(20)] = (*acc_0)[int(20)] + make_float3 (1.9843134880065918f * z_26 * pSH12_12 + -1.00623059272766113f * pSH6_17) * v_colors_20;
    (*acc_0)[int(21)] = (*acc_0)[int(21)] + make_float3 (fTmp0D_7 * x_29) * v_colors_20;
    (*acc_0)[int(22)] = (*acc_0)[int(22)] + make_float3 (fTmp1C_7 * fC1_14) * v_colors_20;
    (*acc_0)[int(23)] = (*acc_0)[int(23)] + make_float3 (fTmp2B_7 * fC2_7) * v_colors_20;
    (*acc_0)[int(24)] = (*acc_0)[int(24)] + make_float3 (0.62583571672439575f * fC3_0) * v_colors_20;
    return;
}

inline __device__ float3  _sh_load_q8_0(uchar * packed_0, float2  * bounds_0, longlong base_0, int j_1, longlong bounds_stride_0, longlong pair_pitch_0)
{
    int _S1436 = int(3) * j_1;
    int pair_0 = int((I64_min((pair_pitch_0), (1LL))));
    longlong pitch_0 = pair_pitch_0 + longlong(int(1) - pair_0);
    longlong _S1437 = base_0 + longlong(_S1436 >> pair_0) * pitch_0 + longlong(_S1436 & pair_0);
    int _S1438 = _S1436 + int(1);
    longlong _S1439 = base_0 + longlong(_S1438 >> pair_0) * pitch_0 + longlong(_S1438 & pair_0);
    int _S1440 = _S1436 + int(2);
    longlong _S1441 = base_0 + longlong(_S1440 >> pair_0) * pitch_0 + longlong(_S1440 & pair_0);
    float2  mm0_0;
    float2  mm1_0;
    float2  mm2_0;
    if(pair_pitch_0 > 0LL)
    {
        longlong _S1442 = base_0 / bounds_stride_0;
        float2  * _S1443 = bounds_0 + int(_S1442);
        float2  mm2_1 = *_S1443;
        mm0_0 = *_S1443;
        mm1_0 = mm2_1;
        mm2_0 = mm2_1;
    }
    else
    {
        if(bounds_stride_0 == 256LL)
        {
            float2  _S1444 = *(bounds_0 + int(_S1439 >> int(8)));
            float2  _S1445 = *(bounds_0 + int(_S1441 >> int(8)));
            mm0_0 = *(bounds_0 + int(_S1437 >> int(8)));
            mm1_0 = _S1444;
            mm2_0 = _S1445;
        }
        else
        {
            longlong _S1446 = _S1437 / bounds_stride_0;
            float2  _S1447 = *(bounds_0 + int(_S1446));
            longlong _S1448 = _S1439 / bounds_stride_0;
            float2  _S1449 = *(bounds_0 + int(_S1448));
            longlong _S1450 = _S1441 / bounds_stride_0;
            float2  _S1451 = *(bounds_0 + int(_S1450));
            mm0_0 = _S1447;
            mm1_0 = _S1449;
            mm2_0 = _S1451;
        }
    }
    float _S1452 = mm0_0.x;
    float _S1453 = mm1_0.x;
    float _S1454 = mm2_0.x;
    return make_float3 (_S1452 + (mm0_0.y - _S1452) * (float(*(packed_0 + _S1437)) * 0.00392156885936856f), _S1453 + (mm1_0.y - _S1453) * (float(*(packed_0 + _S1439)) * 0.00392156885936856f), _S1454 + (mm2_0.y - _S1454) * (float(*(packed_0 + _S1441)) * 0.00392156885936856f));
}

inline __device__ float3  sh0_to_color_q8(float3  mean_30, Matrix<float, 3, 3>  R_30, float3  t_30, float3  coeff_dc_35, uchar * packed_1, float2  * bounds_1, longlong base_1, longlong bounds_stride_1, longlong pair_pitch_1)
{
    return max_0(make_float3 (0.282094806432724f) * coeff_dc_35 + make_float3 (0.5f), make_float3 (0.0f));
}

inline __device__ void sh0_to_color_q8_vjp_inplace(float3  mean_31, Matrix<float, 3, 3>  R_31, float3  t_31, float3  coeff_dc_36, uchar * packed_2, float2  * bounds_2, longlong base_2, longlong bounds_stride_2, longlong pair_pitch_2, float3  v_colors_21, float3  * v_coeff_dc_20, float3  * v_coeffs_20, float3  * v_mean_20, Matrix<float, 3, 3>  * v_R_20, float3  * v_t_20)
{
    float3  colors_10 = make_float3 (0.282094806432724f) * coeff_dc_36;
    float3  v_viewdir_20 = make_float3 (0.0f);
    *v_coeff_dc_20 = *v_coeff_dc_20 + make_float3 (0.282094806432724f) * (v_colors_21 * make_float3 (float((colors_10.x) >= -0.5f), float((colors_10.y) >= -0.5f), float((colors_10.z) >= -0.5f)));
    Matrix<float, 3, 3>  _S1455 = makeMatrix<float, 3, 3> (0.0f);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S1456;
    (&_S1456)->primal_0 = transpose_0(R_31);
    (&_S1456)->differential_0 = _S1455;
    float3  _S1457 = make_float3 (0.0f);
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S1458;
    (&_S1458)->primal_0 = t_31;
    (&_S1458)->differential_0 = _S1457;
    s_bwd_prop_mul_0(&_S1456, &_S1458, v_viewdir_20);
    *v_R_20 = *v_R_20 + transpose_0(_S1456.differential_0);
    *v_t_20 = *v_t_20 + _S1458.differential_0;
    return;
}

inline __device__ void sh0_to_color_q8_vjp_atomic(float3  mean_32, Matrix<float, 3, 3>  R_32, float3  t_32, float3  coeff_dc_37, uchar * packed_3, float2  * bounds_3, longlong base_3, longlong bounds_stride_3, longlong pair_pitch_3, float3  v_colors_22, float3  * v_coeff_dc_21, float3  * v_coeffs_21, float3  * v_mean_21, Matrix<float, 3, 3>  * v_R_21, float3  * v_t_21)
{
    float3  colors_11 = make_float3 (0.282094806432724f) * coeff_dc_37;
    float3  v_viewdir_21 = make_float3 (0.0f);
    *v_coeff_dc_21 = *v_coeff_dc_21 + make_float3 (0.282094806432724f) * (v_colors_22 * make_float3 (float((colors_11.x) >= -0.5f), float((colors_11.y) >= -0.5f), float((colors_11.z) >= -0.5f)));
    Matrix<float, 3, 3>  _S1459 = makeMatrix<float, 3, 3> (0.0f);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S1460;
    (&_S1460)->primal_0 = transpose_0(R_32);
    (&_S1460)->differential_0 = _S1459;
    float3  _S1461 = make_float3 (0.0f);
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S1462;
    (&_S1462)->primal_0 = t_32;
    (&_S1462)->differential_0 = _S1461;
    s_bwd_prop_mul_0(&_S1460, &_S1462, v_viewdir_21);
    *v_R_21 = *v_R_21 + transpose_0(_S1460.differential_0);
    *v_t_21 = *v_t_21 + _S1462.differential_0;
    return;
}

inline __device__ float3  sh1_to_color_q8(float3  mean_33, Matrix<float, 3, 3>  R_33, float3  t_33, float3  coeff_dc_38, uchar * packed_4, float2  * bounds_4, longlong base_4, longlong bounds_stride_4, longlong pair_pitch_4)
{
    float3  _S1463 = mean_33 + mul_0(transpose_0(R_33), t_33);
    float3  colors_12 = make_float3 (0.282094806432724f) * coeff_dc_38;
    float _S1464 = _S1463.x;
    float _S1465 = _S1463.y;
    float _S1466 = _S1463.z;
    float inv_norm_28 = (F32_rsqrt((_S1464 * _S1464 + _S1465 * _S1465 + _S1466 * _S1466)));
    float x_30 = _S1464 * inv_norm_28;
    float z_27 = _S1466 * inv_norm_28;
    float _S1467 = - (_S1465 * inv_norm_28);
    float3  _S1468 = _sh_load_q8_0(packed_4, bounds_4, base_4, int(0), bounds_stride_4, pair_pitch_4);
    float3  _S1469 = make_float3 (_S1467) * _S1468;
    float3  _S1470 = _sh_load_q8_0(packed_4, bounds_4, base_4, int(1), bounds_stride_4, pair_pitch_4);
    float3  _S1471 = _S1469 + make_float3 (z_27) * _S1470;
    float3  _S1472 = _sh_load_q8_0(packed_4, bounds_4, base_4, int(2), bounds_stride_4, pair_pitch_4);
    return max_0(colors_12 + make_float3 (0.48860251903533936f) * (_S1471 - make_float3 (x_30) * _S1472) + make_float3 (0.5f), make_float3 (0.0f));
}

inline __device__ void sh1_to_color_q8_vjp_inplace(float3  mean_34, Matrix<float, 3, 3>  R_34, float3  t_34, float3  coeff_dc_39, uchar * packed_5, float2  * bounds_5, longlong base_5, longlong bounds_stride_5, longlong pair_pitch_5, float3  v_colors_23, float3  * v_coeff_dc_22, float3  * v_coeffs_22, float3  * v_mean_22, Matrix<float, 3, 3>  * v_R_22, float3  * v_t_22)
{
    Matrix<float, 3, 3>  _S1473 = transpose_0(R_34);
    float3  _S1474 = mean_34 + mul_0(_S1473, t_34);
    float3  colors_13 = make_float3 (0.282094806432724f) * coeff_dc_39;
    float _S1475 = _S1474.x;
    float _S1476 = _S1474.y;
    float _S1477 = _S1474.z;
    float inv_norm_29 = (F32_rsqrt((_S1475 * _S1475 + _S1476 * _S1476 + _S1477 * _S1477)));
    float x_31 = _S1475 * inv_norm_29;
    float y_28 = _S1476 * inv_norm_29;
    float z_28 = _S1477 * inv_norm_29;
    float _S1478 = - y_28;
    float3  _S1479 = _sh_load_q8_0(packed_5, bounds_5, base_5, int(0), bounds_stride_5, pair_pitch_5);
    float3  _S1480 = make_float3 (_S1478) * _S1479;
    float3  _S1481 = _sh_load_q8_0(packed_5, bounds_5, base_5, int(1), bounds_stride_5, pair_pitch_5);
    float3  _S1482 = _S1480 + make_float3 (z_28) * _S1481;
    float3  _S1483 = _sh_load_q8_0(packed_5, bounds_5, base_5, int(2), bounds_stride_5, pair_pitch_5);
    float3  colors_14 = colors_13 + make_float3 (0.48860251903533936f) * (_S1482 - make_float3 (x_31) * _S1483);
    float3  _S1484 = v_colors_23 * make_float3 (float((colors_14.x) >= -0.5f), float((colors_14.y) >= -0.5f), float((colors_14.z) >= -0.5f));
    *v_coeff_dc_22 = *v_coeff_dc_22 + make_float3 (0.282094806432724f) * _S1484;
    float3  * _S1485 = v_coeffs_22 + int(0);
    *_S1485 = *_S1485 + make_float3 (-0.48860251903533936f * y_28) * _S1484;
    float3  * _S1486 = v_coeffs_22 + int(1);
    *_S1486 = *_S1486 + make_float3 (0.48860251903533936f * z_28) * _S1484;
    float3  * _S1487 = v_coeffs_22 + int(2);
    *_S1487 = *_S1487 + make_float3 (-0.48860251903533936f * x_31) * _S1484;
    float3  _S1488 = _sh_load_q8_0(packed_5, bounds_5, base_5, int(2), bounds_stride_5, pair_pitch_5);
    float _S1489 = -0.48860251903533936f * dot_0(_S1488, _S1484);
    float3  _S1490 = _sh_load_q8_0(packed_5, bounds_5, base_5, int(0), bounds_stride_5, pair_pitch_5);
    float _S1491 = -0.48860251903533936f * dot_0(_S1490, _S1484);
    float3  _S1492 = _sh_load_q8_0(packed_5, bounds_5, base_5, int(1), bounds_stride_5, pair_pitch_5);
    float3  dir_n_16 = make_float3 (x_31, y_28, z_28);
    float3  v_dir_n_32 = make_float3 (_S1489, _S1491, 0.48860251903533936f * dot_0(_S1492, _S1484));
    float3  _S1493 = (v_dir_n_32 - make_float3 (dot_0(v_dir_n_32, dir_n_16)) * dir_n_16) * make_float3 (inv_norm_29);
    Matrix<float, 3, 3>  _S1494 = makeMatrix<float, 3, 3> (0.0f);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S1495;
    (&_S1495)->primal_0 = _S1473;
    (&_S1495)->differential_0 = _S1494;
    float3  _S1496 = make_float3 (0.0f);
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S1497;
    (&_S1497)->primal_0 = t_34;
    (&_S1497)->differential_0 = _S1496;
    s_bwd_prop_mul_0(&_S1495, &_S1497, _S1493);
    Matrix<float, 3, 3>  _S1498 = transpose_0(_S1495.differential_0);
    *v_mean_22 = *v_mean_22 + _S1493;
    *v_R_22 = *v_R_22 + _S1498;
    *v_t_22 = *v_t_22 + _S1497.differential_0;
    return;
}

inline __device__ void sh1_to_color_q8_vjp_atomic(float3  mean_35, Matrix<float, 3, 3>  R_35, float3  t_35, float3  coeff_dc_40, uchar * packed_6, float2  * bounds_6, longlong base_6, longlong bounds_stride_6, longlong pair_pitch_6, float3  v_colors_24, float3  * v_coeff_dc_23, float3  * v_coeffs_23, float3  * v_mean_23, Matrix<float, 3, 3>  * v_R_23, float3  * v_t_23)
{
    Matrix<float, 3, 3>  _S1499 = transpose_0(R_35);
    float3  _S1500 = mean_35 + mul_0(_S1499, t_35);
    float3  colors_15 = make_float3 (0.282094806432724f) * coeff_dc_40;
    float _S1501 = _S1500.x;
    float _S1502 = _S1500.y;
    float _S1503 = _S1500.z;
    float inv_norm_30 = (F32_rsqrt((_S1501 * _S1501 + _S1502 * _S1502 + _S1503 * _S1503)));
    float x_32 = _S1501 * inv_norm_30;
    float y_29 = _S1502 * inv_norm_30;
    float z_29 = _S1503 * inv_norm_30;
    float _S1504 = - y_29;
    float3  _S1505 = _sh_load_q8_0(packed_6, bounds_6, base_6, int(0), bounds_stride_6, pair_pitch_6);
    float3  _S1506 = make_float3 (_S1504) * _S1505;
    float3  _S1507 = _sh_load_q8_0(packed_6, bounds_6, base_6, int(1), bounds_stride_6, pair_pitch_6);
    float3  _S1508 = _S1506 + make_float3 (z_29) * _S1507;
    float3  _S1509 = _sh_load_q8_0(packed_6, bounds_6, base_6, int(2), bounds_stride_6, pair_pitch_6);
    float3  colors_16 = colors_15 + make_float3 (0.48860251903533936f) * (_S1508 - make_float3 (x_32) * _S1509);
    float3  _S1510 = v_colors_24 * make_float3 (float((colors_16.x) >= -0.5f), float((colors_16.y) >= -0.5f), float((colors_16.z) >= -0.5f));
    *v_coeff_dc_23 = *v_coeff_dc_23 + make_float3 (0.282094806432724f) * _S1510;
    float3  temp_200 = make_float3 (-0.48860251903533936f * y_29) * _S1510;
    float _S1511 = dot_0(temp_200, temp_200);
    bool _S1512;
    if((F32_isfinite((_S1511))))
    {
        _S1512 = _S1511 != 0.0f;
    }
    else
    {
        _S1512 = false;
    }
    if(_S1512)
    {
        float3  * _S1513 = v_coeffs_23 + int(0);
        float _S1514 = atomicAdd(&(_S1513->x), temp_200.x);
        float _S1515 = atomicAdd(&(_S1513->y), temp_200.y);
        float _S1516 = atomicAdd(&(_S1513->z), temp_200.z);
    }
    float3  temp_201 = make_float3 (0.48860251903533936f * z_29) * _S1510;
    float _S1517 = dot_0(temp_201, temp_201);
    if((F32_isfinite((_S1517))))
    {
        _S1512 = _S1517 != 0.0f;
    }
    else
    {
        _S1512 = false;
    }
    if(_S1512)
    {
        float3  * _S1518 = v_coeffs_23 + int(1);
        float _S1519 = atomicAdd(&(_S1518->x), temp_201.x);
        float _S1520 = atomicAdd(&(_S1518->y), temp_201.y);
        float _S1521 = atomicAdd(&(_S1518->z), temp_201.z);
    }
    float3  temp_202 = make_float3 (-0.48860251903533936f * x_32) * _S1510;
    float _S1522 = dot_0(temp_202, temp_202);
    if((F32_isfinite((_S1522))))
    {
        _S1512 = _S1522 != 0.0f;
    }
    else
    {
        _S1512 = false;
    }
    if(_S1512)
    {
        float3  * _S1523 = v_coeffs_23 + int(2);
        float _S1524 = atomicAdd(&(_S1523->x), temp_202.x);
        float _S1525 = atomicAdd(&(_S1523->y), temp_202.y);
        float _S1526 = atomicAdd(&(_S1523->z), temp_202.z);
    }
    float3  _S1527 = _sh_load_q8_0(packed_6, bounds_6, base_6, int(2), bounds_stride_6, pair_pitch_6);
    float _S1528 = -0.48860251903533936f * dot_0(_S1527, _S1510);
    float3  _S1529 = _sh_load_q8_0(packed_6, bounds_6, base_6, int(0), bounds_stride_6, pair_pitch_6);
    float _S1530 = -0.48860251903533936f * dot_0(_S1529, _S1510);
    float3  _S1531 = _sh_load_q8_0(packed_6, bounds_6, base_6, int(1), bounds_stride_6, pair_pitch_6);
    float3  dir_n_17 = make_float3 (x_32, y_29, z_29);
    float3  v_dir_n_33 = make_float3 (_S1528, _S1530, 0.48860251903533936f * dot_0(_S1531, _S1510));
    float3  _S1532 = (v_dir_n_33 - make_float3 (dot_0(v_dir_n_33, dir_n_17)) * dir_n_17) * make_float3 (inv_norm_30);
    Matrix<float, 3, 3>  _S1533 = makeMatrix<float, 3, 3> (0.0f);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S1534;
    (&_S1534)->primal_0 = _S1499;
    (&_S1534)->differential_0 = _S1533;
    float3  _S1535 = make_float3 (0.0f);
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S1536;
    (&_S1536)->primal_0 = t_35;
    (&_S1536)->differential_0 = _S1535;
    s_bwd_prop_mul_0(&_S1534, &_S1536, _S1532);
    Matrix<float, 3, 3>  _S1537 = transpose_0(_S1534.differential_0);
    *v_mean_23 = *v_mean_23 + _S1532;
    *v_R_23 = *v_R_23 + _S1537;
    *v_t_23 = *v_t_23 + _S1536.differential_0;
    return;
}

inline __device__ float3  sh2_to_color_q8(float3  mean_36, Matrix<float, 3, 3>  R_36, float3  t_36, float3  coeff_dc_41, uchar * packed_7, float2  * bounds_7, longlong base_7, longlong bounds_stride_7, longlong pair_pitch_7)
{
    float3  _S1538 = mean_36 + mul_0(transpose_0(R_36), t_36);
    float3  colors_17 = make_float3 (0.282094806432724f) * coeff_dc_41;
    float _S1539 = _S1538.x;
    float _S1540 = _S1538.y;
    float _S1541 = _S1538.z;
    float inv_norm_31 = (F32_rsqrt((_S1539 * _S1539 + _S1540 * _S1540 + _S1541 * _S1541)));
    float x_33 = _S1539 * inv_norm_31;
    float y_30 = _S1540 * inv_norm_31;
    float z_30 = _S1541 * inv_norm_31;
    float _S1542 = - y_30;
    float3  _S1543 = _sh_load_q8_0(packed_7, bounds_7, base_7, int(0), bounds_stride_7, pair_pitch_7);
    float3  _S1544 = make_float3 (_S1542) * _S1543;
    float3  _S1545 = _sh_load_q8_0(packed_7, bounds_7, base_7, int(1), bounds_stride_7, pair_pitch_7);
    float3  _S1546 = _S1544 + make_float3 (z_30) * _S1545;
    float3  _S1547 = _sh_load_q8_0(packed_7, bounds_7, base_7, int(2), bounds_stride_7, pair_pitch_7);
    float3  colors_18 = colors_17 + make_float3 (0.48860251903533936f) * (_S1546 - make_float3 (x_33) * _S1547);
    float fTmp0B_22 = -1.09254848957061768f * z_30;
    float pSH6_18 = 0.94617468118667603f * (z_30 * z_30) - 0.31539157032966614f;
    float pSH7_15 = fTmp0B_22 * x_33;
    float pSH5_15 = fTmp0B_22 * y_30;
    float pSH8_15 = 0.54627424478530884f * (x_33 * x_33 - y_30 * y_30);
    float pSH4_15 = 0.54627424478530884f * (2.0f * x_33 * y_30);
    float3  _S1548 = _sh_load_q8_0(packed_7, bounds_7, base_7, int(3), bounds_stride_7, pair_pitch_7);
    float3  _S1549 = make_float3 (pSH4_15) * _S1548;
    float3  _S1550 = _sh_load_q8_0(packed_7, bounds_7, base_7, int(4), bounds_stride_7, pair_pitch_7);
    float3  _S1551 = _S1549 + make_float3 (pSH5_15) * _S1550;
    float3  _S1552 = _sh_load_q8_0(packed_7, bounds_7, base_7, int(5), bounds_stride_7, pair_pitch_7);
    float3  _S1553 = _S1551 + make_float3 (pSH6_18) * _S1552;
    float3  _S1554 = _sh_load_q8_0(packed_7, bounds_7, base_7, int(6), bounds_stride_7, pair_pitch_7);
    float3  _S1555 = _S1553 + make_float3 (pSH7_15) * _S1554;
    float3  _S1556 = _sh_load_q8_0(packed_7, bounds_7, base_7, int(7), bounds_stride_7, pair_pitch_7);
    return max_0(colors_18 + (_S1555 + make_float3 (pSH8_15) * _S1556) + make_float3 (0.5f), make_float3 (0.0f));
}

inline __device__ void sh2_to_color_q8_vjp_inplace(float3  mean_37, Matrix<float, 3, 3>  R_37, float3  t_37, float3  coeff_dc_42, uchar * packed_8, float2  * bounds_8, longlong base_8, longlong bounds_stride_8, longlong pair_pitch_8, float3  v_colors_25, float3  * v_coeff_dc_24, float3  * v_coeffs_24, float3  * v_mean_24, Matrix<float, 3, 3>  * v_R_24, float3  * v_t_24)
{
    Matrix<float, 3, 3>  _S1557 = transpose_0(R_37);
    float3  _S1558 = mean_37 + mul_0(_S1557, t_37);
    float3  colors_19 = make_float3 (0.282094806432724f) * coeff_dc_42;
    float _S1559 = _S1558.x;
    float _S1560 = _S1558.y;
    float _S1561 = _S1558.z;
    float inv_norm_32 = (F32_rsqrt((_S1559 * _S1559 + _S1560 * _S1560 + _S1561 * _S1561)));
    float x_34 = _S1559 * inv_norm_32;
    float y_31 = _S1560 * inv_norm_32;
    float z_31 = _S1561 * inv_norm_32;
    float _S1562 = - y_31;
    float3  _S1563 = _sh_load_q8_0(packed_8, bounds_8, base_8, int(0), bounds_stride_8, pair_pitch_8);
    float3  _S1564 = make_float3 (_S1562) * _S1563;
    float3  _S1565 = _sh_load_q8_0(packed_8, bounds_8, base_8, int(1), bounds_stride_8, pair_pitch_8);
    float3  _S1566 = _S1564 + make_float3 (z_31) * _S1565;
    float3  _S1567 = _sh_load_q8_0(packed_8, bounds_8, base_8, int(2), bounds_stride_8, pair_pitch_8);
    float3  colors_20 = colors_19 + make_float3 (0.48860251903533936f) * (_S1566 - make_float3 (x_34) * _S1567);
    float fTmp0B_23 = -1.09254848957061768f * z_31;
    float _S1568 = 2.0f * x_34;
    float pSH6_19 = 0.94617468118667603f * (z_31 * z_31) - 0.31539157032966614f;
    float pSH7_16 = fTmp0B_23 * x_34;
    float pSH5_16 = fTmp0B_23 * y_31;
    float pSH8_16 = 0.54627424478530884f * (x_34 * x_34 - y_31 * y_31);
    float pSH4_16 = 0.54627424478530884f * (_S1568 * y_31);
    float3  _S1569 = _sh_load_q8_0(packed_8, bounds_8, base_8, int(3), bounds_stride_8, pair_pitch_8);
    float3  _S1570 = make_float3 (pSH4_16) * _S1569;
    float3  _S1571 = _sh_load_q8_0(packed_8, bounds_8, base_8, int(4), bounds_stride_8, pair_pitch_8);
    float3  _S1572 = _S1570 + make_float3 (pSH5_16) * _S1571;
    float3  _S1573 = _sh_load_q8_0(packed_8, bounds_8, base_8, int(5), bounds_stride_8, pair_pitch_8);
    float3  _S1574 = _S1572 + make_float3 (pSH6_19) * _S1573;
    float3  _S1575 = _sh_load_q8_0(packed_8, bounds_8, base_8, int(6), bounds_stride_8, pair_pitch_8);
    float3  _S1576 = _S1574 + make_float3 (pSH7_16) * _S1575;
    float3  _S1577 = _sh_load_q8_0(packed_8, bounds_8, base_8, int(7), bounds_stride_8, pair_pitch_8);
    float3  colors_21 = colors_20 + (_S1576 + make_float3 (pSH8_16) * _S1577);
    float3  _S1578 = v_colors_25 * make_float3 (float((colors_21.x) >= -0.5f), float((colors_21.y) >= -0.5f), float((colors_21.z) >= -0.5f));
    *v_coeff_dc_24 = *v_coeff_dc_24 + make_float3 (0.282094806432724f) * _S1578;
    float3  * _S1579 = v_coeffs_24 + int(0);
    *_S1579 = *_S1579 + make_float3 (-0.48860251903533936f * y_31) * _S1578;
    float3  * _S1580 = v_coeffs_24 + int(1);
    *_S1580 = *_S1580 + make_float3 (0.48860251903533936f * z_31) * _S1578;
    float3  * _S1581 = v_coeffs_24 + int(2);
    *_S1581 = *_S1581 + make_float3 (-0.48860251903533936f * x_34) * _S1578;
    float3  _S1582 = _sh_load_q8_0(packed_8, bounds_8, base_8, int(2), bounds_stride_8, pair_pitch_8);
    float _S1583 = -0.48860251903533936f * dot_0(_S1582, _S1578);
    float3  _S1584 = _sh_load_q8_0(packed_8, bounds_8, base_8, int(0), bounds_stride_8, pair_pitch_8);
    float _S1585 = -0.48860251903533936f * dot_0(_S1584, _S1578);
    float3  _S1586 = _sh_load_q8_0(packed_8, bounds_8, base_8, int(1), bounds_stride_8, pair_pitch_8);
    float _S1587 = 0.48860251903533936f * dot_0(_S1586, _S1578);
    float3  * _S1588 = v_coeffs_24 + int(3);
    *_S1588 = *_S1588 + make_float3 (pSH4_16) * _S1578;
    float3  * _S1589 = v_coeffs_24 + int(4);
    *_S1589 = *_S1589 + make_float3 (pSH5_16) * _S1578;
    float3  * _S1590 = v_coeffs_24 + int(5);
    *_S1590 = *_S1590 + make_float3 (pSH6_19) * _S1578;
    float3  * _S1591 = v_coeffs_24 + int(6);
    *_S1591 = *_S1591 + make_float3 (pSH7_16) * _S1578;
    float3  * _S1592 = v_coeffs_24 + int(7);
    *_S1592 = *_S1592 + make_float3 (pSH8_16) * _S1578;
    float pSH6_z_8 = 1.89234936237335205f * z_31;
    float pSH7_z_6 = -1.09254848957061768f * x_34;
    float pSH5_z_6 = -1.09254848957061768f * y_31;
    float pSH8_x_12 = 0.54627424478530884f * _S1568;
    float pSH8_y_6 = 0.54627424478530884f * (-2.0f * y_31);
    float pSH4_x_6 = 0.54627424478530884f * (2.0f * y_31);
    float3  _S1593 = _sh_load_q8_0(packed_8, bounds_8, base_8, int(3), bounds_stride_8, pair_pitch_8);
    float3  _S1594 = make_float3 (pSH4_x_6) * _S1593;
    float3  _S1595 = _sh_load_q8_0(packed_8, bounds_8, base_8, int(7), bounds_stride_8, pair_pitch_8);
    float3  _S1596 = _S1594 + make_float3 (pSH8_x_12) * _S1595;
    float3  _S1597 = _sh_load_q8_0(packed_8, bounds_8, base_8, int(6), bounds_stride_8, pair_pitch_8);
    float v_x_24 = _S1583 + dot_0(_S1578, _S1596 + make_float3 (fTmp0B_23) * _S1597);
    float3  _S1598 = _sh_load_q8_0(packed_8, bounds_8, base_8, int(3), bounds_stride_8, pair_pitch_8);
    float3  _S1599 = make_float3 (pSH8_x_12) * _S1598;
    float3  _S1600 = _sh_load_q8_0(packed_8, bounds_8, base_8, int(7), bounds_stride_8, pair_pitch_8);
    float3  _S1601 = _S1599 + make_float3 (pSH8_y_6) * _S1600;
    float3  _S1602 = _sh_load_q8_0(packed_8, bounds_8, base_8, int(4), bounds_stride_8, pair_pitch_8);
    float v_y_24 = _S1585 + dot_0(_S1578, _S1601 + make_float3 (fTmp0B_23) * _S1602);
    float3  _S1603 = _sh_load_q8_0(packed_8, bounds_8, base_8, int(5), bounds_stride_8, pair_pitch_8);
    float3  _S1604 = make_float3 (pSH6_z_8) * _S1603;
    float3  _S1605 = _sh_load_q8_0(packed_8, bounds_8, base_8, int(6), bounds_stride_8, pair_pitch_8);
    float3  _S1606 = _S1604 + make_float3 (pSH7_z_6) * _S1605;
    float3  _S1607 = _sh_load_q8_0(packed_8, bounds_8, base_8, int(4), bounds_stride_8, pair_pitch_8);
    float3  dir_n_18 = make_float3 (x_34, y_31, z_31);
    float3  v_dir_n_34 = make_float3 (v_x_24, v_y_24, _S1587 + dot_0(_S1578, _S1606 + make_float3 (pSH5_z_6) * _S1607));
    float3  _S1608 = (v_dir_n_34 - make_float3 (dot_0(v_dir_n_34, dir_n_18)) * dir_n_18) * make_float3 (inv_norm_32);
    Matrix<float, 3, 3>  _S1609 = makeMatrix<float, 3, 3> (0.0f);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S1610;
    (&_S1610)->primal_0 = _S1557;
    (&_S1610)->differential_0 = _S1609;
    float3  _S1611 = make_float3 (0.0f);
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S1612;
    (&_S1612)->primal_0 = t_37;
    (&_S1612)->differential_0 = _S1611;
    s_bwd_prop_mul_0(&_S1610, &_S1612, _S1608);
    Matrix<float, 3, 3>  _S1613 = transpose_0(_S1610.differential_0);
    *v_mean_24 = *v_mean_24 + _S1608;
    *v_R_24 = *v_R_24 + _S1613;
    *v_t_24 = *v_t_24 + _S1612.differential_0;
    return;
}

inline __device__ void sh2_to_color_q8_vjp_atomic(float3  mean_38, Matrix<float, 3, 3>  R_38, float3  t_38, float3  coeff_dc_43, uchar * packed_9, float2  * bounds_9, longlong base_9, longlong bounds_stride_9, longlong pair_pitch_9, float3  v_colors_26, float3  * v_coeff_dc_25, float3  * v_coeffs_25, float3  * v_mean_25, Matrix<float, 3, 3>  * v_R_25, float3  * v_t_25)
{
    Matrix<float, 3, 3>  _S1614 = transpose_0(R_38);
    float3  _S1615 = mean_38 + mul_0(_S1614, t_38);
    float3  colors_22 = make_float3 (0.282094806432724f) * coeff_dc_43;
    float _S1616 = _S1615.x;
    float _S1617 = _S1615.y;
    float _S1618 = _S1615.z;
    float inv_norm_33 = (F32_rsqrt((_S1616 * _S1616 + _S1617 * _S1617 + _S1618 * _S1618)));
    float x_35 = _S1616 * inv_norm_33;
    float y_32 = _S1617 * inv_norm_33;
    float z_32 = _S1618 * inv_norm_33;
    float _S1619 = - y_32;
    float3  _S1620 = _sh_load_q8_0(packed_9, bounds_9, base_9, int(0), bounds_stride_9, pair_pitch_9);
    float3  _S1621 = make_float3 (_S1619) * _S1620;
    float3  _S1622 = _sh_load_q8_0(packed_9, bounds_9, base_9, int(1), bounds_stride_9, pair_pitch_9);
    float3  _S1623 = _S1621 + make_float3 (z_32) * _S1622;
    float3  _S1624 = _sh_load_q8_0(packed_9, bounds_9, base_9, int(2), bounds_stride_9, pair_pitch_9);
    float3  colors_23 = colors_22 + make_float3 (0.48860251903533936f) * (_S1623 - make_float3 (x_35) * _S1624);
    float fTmp0B_24 = -1.09254848957061768f * z_32;
    float _S1625 = 2.0f * x_35;
    float pSH6_20 = 0.94617468118667603f * (z_32 * z_32) - 0.31539157032966614f;
    float pSH7_17 = fTmp0B_24 * x_35;
    float pSH5_17 = fTmp0B_24 * y_32;
    float pSH8_17 = 0.54627424478530884f * (x_35 * x_35 - y_32 * y_32);
    float pSH4_17 = 0.54627424478530884f * (_S1625 * y_32);
    float3  _S1626 = _sh_load_q8_0(packed_9, bounds_9, base_9, int(3), bounds_stride_9, pair_pitch_9);
    float3  _S1627 = make_float3 (pSH4_17) * _S1626;
    float3  _S1628 = _sh_load_q8_0(packed_9, bounds_9, base_9, int(4), bounds_stride_9, pair_pitch_9);
    float3  _S1629 = _S1627 + make_float3 (pSH5_17) * _S1628;
    float3  _S1630 = _sh_load_q8_0(packed_9, bounds_9, base_9, int(5), bounds_stride_9, pair_pitch_9);
    float3  _S1631 = _S1629 + make_float3 (pSH6_20) * _S1630;
    float3  _S1632 = _sh_load_q8_0(packed_9, bounds_9, base_9, int(6), bounds_stride_9, pair_pitch_9);
    float3  _S1633 = _S1631 + make_float3 (pSH7_17) * _S1632;
    float3  _S1634 = _sh_load_q8_0(packed_9, bounds_9, base_9, int(7), bounds_stride_9, pair_pitch_9);
    float3  colors_24 = colors_23 + (_S1633 + make_float3 (pSH8_17) * _S1634);
    float3  _S1635 = v_colors_26 * make_float3 (float((colors_24.x) >= -0.5f), float((colors_24.y) >= -0.5f), float((colors_24.z) >= -0.5f));
    *v_coeff_dc_25 = *v_coeff_dc_25 + make_float3 (0.282094806432724f) * _S1635;
    float3  temp_203 = make_float3 (-0.48860251903533936f * y_32) * _S1635;
    float _S1636 = dot_0(temp_203, temp_203);
    bool _S1637;
    if((F32_isfinite((_S1636))))
    {
        _S1637 = _S1636 != 0.0f;
    }
    else
    {
        _S1637 = false;
    }
    if(_S1637)
    {
        float3  * _S1638 = v_coeffs_25 + int(0);
        float _S1639 = atomicAdd(&(_S1638->x), temp_203.x);
        float _S1640 = atomicAdd(&(_S1638->y), temp_203.y);
        float _S1641 = atomicAdd(&(_S1638->z), temp_203.z);
    }
    float3  temp_204 = make_float3 (0.48860251903533936f * z_32) * _S1635;
    float _S1642 = dot_0(temp_204, temp_204);
    if((F32_isfinite((_S1642))))
    {
        _S1637 = _S1642 != 0.0f;
    }
    else
    {
        _S1637 = false;
    }
    if(_S1637)
    {
        float3  * _S1643 = v_coeffs_25 + int(1);
        float _S1644 = atomicAdd(&(_S1643->x), temp_204.x);
        float _S1645 = atomicAdd(&(_S1643->y), temp_204.y);
        float _S1646 = atomicAdd(&(_S1643->z), temp_204.z);
    }
    float3  temp_205 = make_float3 (-0.48860251903533936f * x_35) * _S1635;
    float _S1647 = dot_0(temp_205, temp_205);
    if((F32_isfinite((_S1647))))
    {
        _S1637 = _S1647 != 0.0f;
    }
    else
    {
        _S1637 = false;
    }
    if(_S1637)
    {
        float3  * _S1648 = v_coeffs_25 + int(2);
        float _S1649 = atomicAdd(&(_S1648->x), temp_205.x);
        float _S1650 = atomicAdd(&(_S1648->y), temp_205.y);
        float _S1651 = atomicAdd(&(_S1648->z), temp_205.z);
    }
    float3  _S1652 = _sh_load_q8_0(packed_9, bounds_9, base_9, int(2), bounds_stride_9, pair_pitch_9);
    float _S1653 = -0.48860251903533936f * dot_0(_S1652, _S1635);
    float3  _S1654 = _sh_load_q8_0(packed_9, bounds_9, base_9, int(0), bounds_stride_9, pair_pitch_9);
    float _S1655 = -0.48860251903533936f * dot_0(_S1654, _S1635);
    float3  _S1656 = _sh_load_q8_0(packed_9, bounds_9, base_9, int(1), bounds_stride_9, pair_pitch_9);
    float _S1657 = 0.48860251903533936f * dot_0(_S1656, _S1635);
    float3  temp_206 = make_float3 (pSH4_17) * _S1635;
    float _S1658 = dot_0(temp_206, temp_206);
    if((F32_isfinite((_S1658))))
    {
        _S1637 = _S1658 != 0.0f;
    }
    else
    {
        _S1637 = false;
    }
    if(_S1637)
    {
        float3  * _S1659 = v_coeffs_25 + int(3);
        float _S1660 = atomicAdd(&(_S1659->x), temp_206.x);
        float _S1661 = atomicAdd(&(_S1659->y), temp_206.y);
        float _S1662 = atomicAdd(&(_S1659->z), temp_206.z);
    }
    float3  temp_207 = make_float3 (pSH5_17) * _S1635;
    float _S1663 = dot_0(temp_207, temp_207);
    if((F32_isfinite((_S1663))))
    {
        _S1637 = _S1663 != 0.0f;
    }
    else
    {
        _S1637 = false;
    }
    if(_S1637)
    {
        float3  * _S1664 = v_coeffs_25 + int(4);
        float _S1665 = atomicAdd(&(_S1664->x), temp_207.x);
        float _S1666 = atomicAdd(&(_S1664->y), temp_207.y);
        float _S1667 = atomicAdd(&(_S1664->z), temp_207.z);
    }
    float3  temp_208 = make_float3 (pSH6_20) * _S1635;
    float _S1668 = dot_0(temp_208, temp_208);
    if((F32_isfinite((_S1668))))
    {
        _S1637 = _S1668 != 0.0f;
    }
    else
    {
        _S1637 = false;
    }
    if(_S1637)
    {
        float3  * _S1669 = v_coeffs_25 + int(5);
        float _S1670 = atomicAdd(&(_S1669->x), temp_208.x);
        float _S1671 = atomicAdd(&(_S1669->y), temp_208.y);
        float _S1672 = atomicAdd(&(_S1669->z), temp_208.z);
    }
    float3  temp_209 = make_float3 (pSH7_17) * _S1635;
    float _S1673 = dot_0(temp_209, temp_209);
    if((F32_isfinite((_S1673))))
    {
        _S1637 = _S1673 != 0.0f;
    }
    else
    {
        _S1637 = false;
    }
    if(_S1637)
    {
        float3  * _S1674 = v_coeffs_25 + int(6);
        float _S1675 = atomicAdd(&(_S1674->x), temp_209.x);
        float _S1676 = atomicAdd(&(_S1674->y), temp_209.y);
        float _S1677 = atomicAdd(&(_S1674->z), temp_209.z);
    }
    float3  temp_210 = make_float3 (pSH8_17) * _S1635;
    float _S1678 = dot_0(temp_210, temp_210);
    if((F32_isfinite((_S1678))))
    {
        _S1637 = _S1678 != 0.0f;
    }
    else
    {
        _S1637 = false;
    }
    if(_S1637)
    {
        float3  * _S1679 = v_coeffs_25 + int(7);
        float _S1680 = atomicAdd(&(_S1679->x), temp_210.x);
        float _S1681 = atomicAdd(&(_S1679->y), temp_210.y);
        float _S1682 = atomicAdd(&(_S1679->z), temp_210.z);
    }
    float pSH6_z_9 = 1.89234936237335205f * z_32;
    float pSH7_z_7 = -1.09254848957061768f * x_35;
    float pSH5_z_7 = -1.09254848957061768f * y_32;
    float pSH8_x_13 = 0.54627424478530884f * _S1625;
    float pSH8_y_7 = 0.54627424478530884f * (-2.0f * y_32);
    float pSH4_x_7 = 0.54627424478530884f * (2.0f * y_32);
    float3  _S1683 = _sh_load_q8_0(packed_9, bounds_9, base_9, int(3), bounds_stride_9, pair_pitch_9);
    float3  _S1684 = make_float3 (pSH4_x_7) * _S1683;
    float3  _S1685 = _sh_load_q8_0(packed_9, bounds_9, base_9, int(7), bounds_stride_9, pair_pitch_9);
    float3  _S1686 = _S1684 + make_float3 (pSH8_x_13) * _S1685;
    float3  _S1687 = _sh_load_q8_0(packed_9, bounds_9, base_9, int(6), bounds_stride_9, pair_pitch_9);
    float v_x_25 = _S1653 + dot_0(_S1635, _S1686 + make_float3 (fTmp0B_24) * _S1687);
    float3  _S1688 = _sh_load_q8_0(packed_9, bounds_9, base_9, int(3), bounds_stride_9, pair_pitch_9);
    float3  _S1689 = make_float3 (pSH8_x_13) * _S1688;
    float3  _S1690 = _sh_load_q8_0(packed_9, bounds_9, base_9, int(7), bounds_stride_9, pair_pitch_9);
    float3  _S1691 = _S1689 + make_float3 (pSH8_y_7) * _S1690;
    float3  _S1692 = _sh_load_q8_0(packed_9, bounds_9, base_9, int(4), bounds_stride_9, pair_pitch_9);
    float v_y_25 = _S1655 + dot_0(_S1635, _S1691 + make_float3 (fTmp0B_24) * _S1692);
    float3  _S1693 = _sh_load_q8_0(packed_9, bounds_9, base_9, int(5), bounds_stride_9, pair_pitch_9);
    float3  _S1694 = make_float3 (pSH6_z_9) * _S1693;
    float3  _S1695 = _sh_load_q8_0(packed_9, bounds_9, base_9, int(6), bounds_stride_9, pair_pitch_9);
    float3  _S1696 = _S1694 + make_float3 (pSH7_z_7) * _S1695;
    float3  _S1697 = _sh_load_q8_0(packed_9, bounds_9, base_9, int(4), bounds_stride_9, pair_pitch_9);
    float3  dir_n_19 = make_float3 (x_35, y_32, z_32);
    float3  v_dir_n_35 = make_float3 (v_x_25, v_y_25, _S1657 + dot_0(_S1635, _S1696 + make_float3 (pSH5_z_7) * _S1697));
    float3  _S1698 = (v_dir_n_35 - make_float3 (dot_0(v_dir_n_35, dir_n_19)) * dir_n_19) * make_float3 (inv_norm_33);
    Matrix<float, 3, 3>  _S1699 = makeMatrix<float, 3, 3> (0.0f);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S1700;
    (&_S1700)->primal_0 = _S1614;
    (&_S1700)->differential_0 = _S1699;
    float3  _S1701 = make_float3 (0.0f);
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S1702;
    (&_S1702)->primal_0 = t_38;
    (&_S1702)->differential_0 = _S1701;
    s_bwd_prop_mul_0(&_S1700, &_S1702, _S1698);
    Matrix<float, 3, 3>  _S1703 = transpose_0(_S1700.differential_0);
    *v_mean_25 = *v_mean_25 + _S1698;
    *v_R_25 = *v_R_25 + _S1703;
    *v_t_25 = *v_t_25 + _S1702.differential_0;
    return;
}

inline __device__ float3  sh3_to_color_q8(float3  mean_39, Matrix<float, 3, 3>  R_39, float3  t_39, float3  coeff_dc_44, uchar * packed_10, float2  * bounds_10, longlong base_10, longlong bounds_stride_10, longlong pair_pitch_10)
{
    float3  _S1704 = mean_39 + mul_0(transpose_0(R_39), t_39);
    float3  colors_25 = make_float3 (0.282094806432724f) * coeff_dc_44;
    float _S1705 = _S1704.x;
    float _S1706 = _S1704.y;
    float _S1707 = _S1704.z;
    float inv_norm_34 = (F32_rsqrt((_S1705 * _S1705 + _S1706 * _S1706 + _S1707 * _S1707)));
    float x_36 = _S1705 * inv_norm_34;
    float y_33 = _S1706 * inv_norm_34;
    float z_33 = _S1707 * inv_norm_34;
    float _S1708 = - y_33;
    float3  _S1709 = _sh_load_q8_0(packed_10, bounds_10, base_10, int(0), bounds_stride_10, pair_pitch_10);
    float3  _S1710 = make_float3 (_S1708) * _S1709;
    float3  _S1711 = _sh_load_q8_0(packed_10, bounds_10, base_10, int(1), bounds_stride_10, pair_pitch_10);
    float3  _S1712 = _S1710 + make_float3 (z_33) * _S1711;
    float3  _S1713 = _sh_load_q8_0(packed_10, bounds_10, base_10, int(2), bounds_stride_10, pair_pitch_10);
    float3  colors_26 = colors_25 + make_float3 (0.48860251903533936f) * (_S1712 - make_float3 (x_36) * _S1713);
    float z2_15 = z_33 * z_33;
    float fTmp0B_25 = -1.09254848957061768f * z_33;
    float fC1_15 = x_36 * x_36 - y_33 * y_33;
    float fS1_15 = 2.0f * x_36 * y_33;
    float pSH6_21 = 0.94617468118667603f * z2_15 - 0.31539157032966614f;
    float pSH7_18 = fTmp0B_25 * x_36;
    float pSH5_18 = fTmp0B_25 * y_33;
    float pSH8_18 = 0.54627424478530884f * fC1_15;
    float pSH4_18 = 0.54627424478530884f * fS1_15;
    float3  _S1714 = _sh_load_q8_0(packed_10, bounds_10, base_10, int(3), bounds_stride_10, pair_pitch_10);
    float3  _S1715 = make_float3 (pSH4_18) * _S1714;
    float3  _S1716 = _sh_load_q8_0(packed_10, bounds_10, base_10, int(4), bounds_stride_10, pair_pitch_10);
    float3  _S1717 = _S1715 + make_float3 (pSH5_18) * _S1716;
    float3  _S1718 = _sh_load_q8_0(packed_10, bounds_10, base_10, int(5), bounds_stride_10, pair_pitch_10);
    float3  _S1719 = _S1717 + make_float3 (pSH6_21) * _S1718;
    float3  _S1720 = _sh_load_q8_0(packed_10, bounds_10, base_10, int(6), bounds_stride_10, pair_pitch_10);
    float3  _S1721 = _S1719 + make_float3 (pSH7_18) * _S1720;
    float3  _S1722 = _sh_load_q8_0(packed_10, bounds_10, base_10, int(7), bounds_stride_10, pair_pitch_10);
    float3  colors_27 = colors_26 + (_S1721 + make_float3 (pSH8_18) * _S1722);
    float fTmp0C_15 = -2.28522896766662598f * z2_15 + 0.4570457935333252f;
    float fTmp1B_15 = 1.44530570507049561f * z_33;
    float pSH12_13 = z_33 * (1.86588168144226074f * z2_15 - 1.11952900886535645f);
    float pSH13_10 = fTmp0C_15 * x_36;
    float pSH11_10 = fTmp0C_15 * y_33;
    float pSH14_10 = fTmp1B_15 * fC1_15;
    float pSH10_10 = fTmp1B_15 * fS1_15;
    float pSH15_10 = -0.59004360437393188f * (x_36 * fC1_15 - y_33 * fS1_15);
    float pSH9_10 = -0.59004360437393188f * (x_36 * fS1_15 + y_33 * fC1_15);
    float3  _S1723 = _sh_load_q8_0(packed_10, bounds_10, base_10, int(8), bounds_stride_10, pair_pitch_10);
    float3  _S1724 = make_float3 (pSH9_10) * _S1723;
    float3  _S1725 = _sh_load_q8_0(packed_10, bounds_10, base_10, int(9), bounds_stride_10, pair_pitch_10);
    float3  _S1726 = _S1724 + make_float3 (pSH10_10) * _S1725;
    float3  _S1727 = _sh_load_q8_0(packed_10, bounds_10, base_10, int(10), bounds_stride_10, pair_pitch_10);
    float3  _S1728 = _S1726 + make_float3 (pSH11_10) * _S1727;
    float3  _S1729 = _sh_load_q8_0(packed_10, bounds_10, base_10, int(11), bounds_stride_10, pair_pitch_10);
    float3  _S1730 = _S1728 + make_float3 (pSH12_13) * _S1729;
    float3  _S1731 = _sh_load_q8_0(packed_10, bounds_10, base_10, int(12), bounds_stride_10, pair_pitch_10);
    float3  _S1732 = _S1730 + make_float3 (pSH13_10) * _S1731;
    float3  _S1733 = _sh_load_q8_0(packed_10, bounds_10, base_10, int(13), bounds_stride_10, pair_pitch_10);
    float3  _S1734 = _S1732 + make_float3 (pSH14_10) * _S1733;
    float3  _S1735 = _sh_load_q8_0(packed_10, bounds_10, base_10, int(14), bounds_stride_10, pair_pitch_10);
    return max_0(colors_27 + (_S1734 + make_float3 (pSH15_10) * _S1735) + make_float3 (0.5f), make_float3 (0.0f));
}

inline __device__ void sh3_to_color_q8_vjp_inplace(float3  mean_40, Matrix<float, 3, 3>  R_40, float3  t_40, float3  coeff_dc_45, uchar * packed_11, float2  * bounds_11, longlong base_11, longlong bounds_stride_11, longlong pair_pitch_11, float3  v_colors_27, float3  * v_coeff_dc_26, float3  * v_coeffs_26, float3  * v_mean_26, Matrix<float, 3, 3>  * v_R_26, float3  * v_t_26)
{
    Matrix<float, 3, 3>  _S1736 = transpose_0(R_40);
    float3  _S1737 = mean_40 + mul_0(_S1736, t_40);
    float3  colors_28 = make_float3 (0.282094806432724f) * coeff_dc_45;
    float _S1738 = _S1737.x;
    float _S1739 = _S1737.y;
    float _S1740 = _S1737.z;
    float inv_norm_35 = (F32_rsqrt((_S1738 * _S1738 + _S1739 * _S1739 + _S1740 * _S1740)));
    float x_37 = _S1738 * inv_norm_35;
    float y_34 = _S1739 * inv_norm_35;
    float z_34 = _S1740 * inv_norm_35;
    float _S1741 = - y_34;
    float3  _S1742 = _sh_load_q8_0(packed_11, bounds_11, base_11, int(0), bounds_stride_11, pair_pitch_11);
    float3  _S1743 = make_float3 (_S1741) * _S1742;
    float3  _S1744 = _sh_load_q8_0(packed_11, bounds_11, base_11, int(1), bounds_stride_11, pair_pitch_11);
    float3  _S1745 = _S1743 + make_float3 (z_34) * _S1744;
    float3  _S1746 = _sh_load_q8_0(packed_11, bounds_11, base_11, int(2), bounds_stride_11, pair_pitch_11);
    float3  colors_29 = colors_28 + make_float3 (0.48860251903533936f) * (_S1745 - make_float3 (x_37) * _S1746);
    float z2_16 = z_34 * z_34;
    float fTmp0B_26 = -1.09254848957061768f * z_34;
    float fC1_16 = x_37 * x_37 - y_34 * y_34;
    float _S1747 = 2.0f * x_37;
    float fS1_16 = _S1747 * y_34;
    float pSH6_22 = 0.94617468118667603f * z2_16 - 0.31539157032966614f;
    float pSH7_19 = fTmp0B_26 * x_37;
    float pSH5_19 = fTmp0B_26 * y_34;
    float pSH8_19 = 0.54627424478530884f * fC1_16;
    float pSH4_19 = 0.54627424478530884f * fS1_16;
    float3  _S1748 = _sh_load_q8_0(packed_11, bounds_11, base_11, int(3), bounds_stride_11, pair_pitch_11);
    float3  _S1749 = make_float3 (pSH4_19) * _S1748;
    float3  _S1750 = _sh_load_q8_0(packed_11, bounds_11, base_11, int(4), bounds_stride_11, pair_pitch_11);
    float3  _S1751 = _S1749 + make_float3 (pSH5_19) * _S1750;
    float3  _S1752 = _sh_load_q8_0(packed_11, bounds_11, base_11, int(5), bounds_stride_11, pair_pitch_11);
    float3  _S1753 = _S1751 + make_float3 (pSH6_22) * _S1752;
    float3  _S1754 = _sh_load_q8_0(packed_11, bounds_11, base_11, int(6), bounds_stride_11, pair_pitch_11);
    float3  _S1755 = _S1753 + make_float3 (pSH7_19) * _S1754;
    float3  _S1756 = _sh_load_q8_0(packed_11, bounds_11, base_11, int(7), bounds_stride_11, pair_pitch_11);
    float3  colors_30 = colors_29 + (_S1755 + make_float3 (pSH8_19) * _S1756);
    float fTmp0C_16 = -2.28522896766662598f * z2_16 + 0.4570457935333252f;
    float fTmp1B_16 = 1.44530570507049561f * z_34;
    float pSH12_14 = z_34 * (1.86588168144226074f * z2_16 - 1.11952900886535645f);
    float pSH13_11 = fTmp0C_16 * x_37;
    float pSH11_11 = fTmp0C_16 * y_34;
    float pSH14_11 = fTmp1B_16 * fC1_16;
    float pSH10_11 = fTmp1B_16 * fS1_16;
    float pSH15_11 = -0.59004360437393188f * (x_37 * fC1_16 - y_34 * fS1_16);
    float pSH9_11 = -0.59004360437393188f * (x_37 * fS1_16 + y_34 * fC1_16);
    float3  _S1757 = _sh_load_q8_0(packed_11, bounds_11, base_11, int(8), bounds_stride_11, pair_pitch_11);
    float3  _S1758 = make_float3 (pSH9_11) * _S1757;
    float3  _S1759 = _sh_load_q8_0(packed_11, bounds_11, base_11, int(9), bounds_stride_11, pair_pitch_11);
    float3  _S1760 = _S1758 + make_float3 (pSH10_11) * _S1759;
    float3  _S1761 = _sh_load_q8_0(packed_11, bounds_11, base_11, int(10), bounds_stride_11, pair_pitch_11);
    float3  _S1762 = _S1760 + make_float3 (pSH11_11) * _S1761;
    float3  _S1763 = _sh_load_q8_0(packed_11, bounds_11, base_11, int(11), bounds_stride_11, pair_pitch_11);
    float3  _S1764 = _S1762 + make_float3 (pSH12_14) * _S1763;
    float3  _S1765 = _sh_load_q8_0(packed_11, bounds_11, base_11, int(12), bounds_stride_11, pair_pitch_11);
    float3  _S1766 = _S1764 + make_float3 (pSH13_11) * _S1765;
    float3  _S1767 = _sh_load_q8_0(packed_11, bounds_11, base_11, int(13), bounds_stride_11, pair_pitch_11);
    float3  _S1768 = _S1766 + make_float3 (pSH14_11) * _S1767;
    float3  _S1769 = _sh_load_q8_0(packed_11, bounds_11, base_11, int(14), bounds_stride_11, pair_pitch_11);
    float3  colors_31 = colors_30 + (_S1768 + make_float3 (pSH15_11) * _S1769);
    float3  _S1770 = v_colors_27 * make_float3 (float((colors_31.x) >= -0.5f), float((colors_31.y) >= -0.5f), float((colors_31.z) >= -0.5f));
    *v_coeff_dc_26 = *v_coeff_dc_26 + make_float3 (0.282094806432724f) * _S1770;
    float3  * _S1771 = v_coeffs_26 + int(0);
    *_S1771 = *_S1771 + make_float3 (-0.48860251903533936f * y_34) * _S1770;
    float3  * _S1772 = v_coeffs_26 + int(1);
    *_S1772 = *_S1772 + make_float3 (0.48860251903533936f * z_34) * _S1770;
    float3  * _S1773 = v_coeffs_26 + int(2);
    *_S1773 = *_S1773 + make_float3 (-0.48860251903533936f * x_37) * _S1770;
    float3  _S1774 = _sh_load_q8_0(packed_11, bounds_11, base_11, int(2), bounds_stride_11, pair_pitch_11);
    float _S1775 = -0.48860251903533936f * dot_0(_S1774, _S1770);
    float3  _S1776 = _sh_load_q8_0(packed_11, bounds_11, base_11, int(0), bounds_stride_11, pair_pitch_11);
    float _S1777 = -0.48860251903533936f * dot_0(_S1776, _S1770);
    float3  _S1778 = _sh_load_q8_0(packed_11, bounds_11, base_11, int(1), bounds_stride_11, pair_pitch_11);
    float _S1779 = 0.48860251903533936f * dot_0(_S1778, _S1770);
    float3  * _S1780 = v_coeffs_26 + int(3);
    *_S1780 = *_S1780 + make_float3 (pSH4_19) * _S1770;
    float3  * _S1781 = v_coeffs_26 + int(4);
    *_S1781 = *_S1781 + make_float3 (pSH5_19) * _S1770;
    float3  * _S1782 = v_coeffs_26 + int(5);
    *_S1782 = *_S1782 + make_float3 (pSH6_22) * _S1770;
    float3  * _S1783 = v_coeffs_26 + int(6);
    *_S1783 = *_S1783 + make_float3 (pSH7_19) * _S1770;
    float3  * _S1784 = v_coeffs_26 + int(7);
    *_S1784 = *_S1784 + make_float3 (pSH8_19) * _S1770;
    float fC1_y_8 = -2.0f * y_34;
    float fS1_x_8 = 2.0f * y_34;
    float pSH6_z_10 = 1.89234936237335205f * z_34;
    float pSH7_z_8 = -1.09254848957061768f * x_37;
    float pSH5_z_8 = -1.09254848957061768f * y_34;
    float pSH8_x_14 = 0.54627424478530884f * _S1747;
    float pSH8_y_8 = 0.54627424478530884f * fC1_y_8;
    float pSH4_x_8 = 0.54627424478530884f * fS1_x_8;
    float3  _S1785 = _sh_load_q8_0(packed_11, bounds_11, base_11, int(3), bounds_stride_11, pair_pitch_11);
    float3  _S1786 = make_float3 (pSH4_x_8) * _S1785;
    float3  _S1787 = _sh_load_q8_0(packed_11, bounds_11, base_11, int(7), bounds_stride_11, pair_pitch_11);
    float3  _S1788 = _S1786 + make_float3 (pSH8_x_14) * _S1787;
    float3  _S1789 = _sh_load_q8_0(packed_11, bounds_11, base_11, int(6), bounds_stride_11, pair_pitch_11);
    float v_x_26 = _S1775 + dot_0(_S1770, _S1788 + make_float3 (fTmp0B_26) * _S1789);
    float3  _S1790 = _sh_load_q8_0(packed_11, bounds_11, base_11, int(3), bounds_stride_11, pair_pitch_11);
    float3  _S1791 = make_float3 (pSH8_x_14) * _S1790;
    float3  _S1792 = _sh_load_q8_0(packed_11, bounds_11, base_11, int(7), bounds_stride_11, pair_pitch_11);
    float3  _S1793 = _S1791 + make_float3 (pSH8_y_8) * _S1792;
    float3  _S1794 = _sh_load_q8_0(packed_11, bounds_11, base_11, int(4), bounds_stride_11, pair_pitch_11);
    float v_y_26 = _S1777 + dot_0(_S1770, _S1793 + make_float3 (fTmp0B_26) * _S1794);
    float3  _S1795 = _sh_load_q8_0(packed_11, bounds_11, base_11, int(5), bounds_stride_11, pair_pitch_11);
    float3  _S1796 = make_float3 (pSH6_z_10) * _S1795;
    float3  _S1797 = _sh_load_q8_0(packed_11, bounds_11, base_11, int(6), bounds_stride_11, pair_pitch_11);
    float3  _S1798 = _S1796 + make_float3 (pSH7_z_8) * _S1797;
    float3  _S1799 = _sh_load_q8_0(packed_11, bounds_11, base_11, int(4), bounds_stride_11, pair_pitch_11);
    float v_z_24 = _S1779 + dot_0(_S1770, _S1798 + make_float3 (pSH5_z_8) * _S1799);
    float3  * _S1800 = v_coeffs_26 + int(8);
    *_S1800 = *_S1800 + make_float3 (pSH9_11) * _S1770;
    float3  * _S1801 = v_coeffs_26 + int(9);
    *_S1801 = *_S1801 + make_float3 (pSH10_11) * _S1770;
    float3  * _S1802 = v_coeffs_26 + int(10);
    *_S1802 = *_S1802 + make_float3 (pSH11_11) * _S1770;
    float3  * _S1803 = v_coeffs_26 + int(11);
    *_S1803 = *_S1803 + make_float3 (pSH12_14) * _S1770;
    float3  * _S1804 = v_coeffs_26 + int(12);
    *_S1804 = *_S1804 + make_float3 (pSH13_11) * _S1770;
    float3  * _S1805 = v_coeffs_26 + int(13);
    *_S1805 = *_S1805 + make_float3 (pSH14_11) * _S1770;
    float3  * _S1806 = v_coeffs_26 + int(14);
    *_S1806 = *_S1806 + make_float3 (pSH15_11) * _S1770;
    float fTmp0C_z_8 = -4.57045793533325195f * z_34;
    float _S1807 = x_37 * _S1747;
    float _S1808 = y_34 * _S1747;
    float pSH12_z_6 = 5.59764480590820312f * z2_16 - 1.11952900886535645f;
    float pSH13_z_4 = fTmp0C_z_8 * x_37;
    float pSH11_z_4 = fTmp0C_z_8 * y_34;
    float pSH14_x_8 = fTmp1B_16 * _S1747;
    float pSH14_y_4 = fTmp1B_16 * fC1_y_8;
    float pSH14_z_4 = 1.44530570507049561f * fC1_16;
    float pSH10_x_4 = fTmp1B_16 * fS1_x_8;
    float pSH10_z_4 = 1.44530570507049561f * fS1_16;
    float pSH15_x_4 = -0.59004360437393188f * (fC1_16 + _S1807 - y_34 * fS1_x_8);
    float pSH15_y_4 = -0.59004360437393188f * (x_37 * fC1_y_8 - fS1_16 - _S1808);
    float pSH9_x_4 = -0.59004360437393188f * (fS1_16 + x_37 * fS1_x_8 + _S1808);
    float pSH9_y_4 = -0.59004360437393188f * (_S1807 + fC1_16 + y_34 * fC1_y_8);
    float3  _S1809 = _sh_load_q8_0(packed_11, bounds_11, base_11, int(8), bounds_stride_11, pair_pitch_11);
    float3  _S1810 = make_float3 (pSH9_x_4) * _S1809;
    float3  _S1811 = _sh_load_q8_0(packed_11, bounds_11, base_11, int(14), bounds_stride_11, pair_pitch_11);
    float3  _S1812 = _S1810 + make_float3 (pSH15_x_4) * _S1811;
    float3  _S1813 = _sh_load_q8_0(packed_11, bounds_11, base_11, int(9), bounds_stride_11, pair_pitch_11);
    float3  _S1814 = _S1812 + make_float3 (pSH10_x_4) * _S1813;
    float3  _S1815 = _sh_load_q8_0(packed_11, bounds_11, base_11, int(13), bounds_stride_11, pair_pitch_11);
    float3  _S1816 = _S1814 + make_float3 (pSH14_x_8) * _S1815;
    float3  _S1817 = _sh_load_q8_0(packed_11, bounds_11, base_11, int(12), bounds_stride_11, pair_pitch_11);
    float v_x_27 = v_x_26 + dot_0(_S1770, _S1816 + make_float3 (fTmp0C_16) * _S1817);
    float3  _S1818 = _sh_load_q8_0(packed_11, bounds_11, base_11, int(8), bounds_stride_11, pair_pitch_11);
    float3  _S1819 = make_float3 (pSH9_y_4) * _S1818;
    float3  _S1820 = _sh_load_q8_0(packed_11, bounds_11, base_11, int(14), bounds_stride_11, pair_pitch_11);
    float3  _S1821 = _S1819 + make_float3 (pSH15_y_4) * _S1820;
    float3  _S1822 = _sh_load_q8_0(packed_11, bounds_11, base_11, int(9), bounds_stride_11, pair_pitch_11);
    float3  _S1823 = _S1821 + make_float3 (pSH14_x_8) * _S1822;
    float3  _S1824 = _sh_load_q8_0(packed_11, bounds_11, base_11, int(13), bounds_stride_11, pair_pitch_11);
    float3  _S1825 = _S1823 + make_float3 (pSH14_y_4) * _S1824;
    float3  _S1826 = _sh_load_q8_0(packed_11, bounds_11, base_11, int(10), bounds_stride_11, pair_pitch_11);
    float v_y_27 = v_y_26 + dot_0(_S1770, _S1825 + make_float3 (fTmp0C_16) * _S1826);
    float3  _S1827 = _sh_load_q8_0(packed_11, bounds_11, base_11, int(11), bounds_stride_11, pair_pitch_11);
    float3  _S1828 = make_float3 (pSH12_z_6) * _S1827;
    float3  _S1829 = _sh_load_q8_0(packed_11, bounds_11, base_11, int(12), bounds_stride_11, pair_pitch_11);
    float3  _S1830 = _S1828 + make_float3 (pSH13_z_4) * _S1829;
    float3  _S1831 = _sh_load_q8_0(packed_11, bounds_11, base_11, int(10), bounds_stride_11, pair_pitch_11);
    float3  _S1832 = _S1830 + make_float3 (pSH11_z_4) * _S1831;
    float3  _S1833 = _sh_load_q8_0(packed_11, bounds_11, base_11, int(13), bounds_stride_11, pair_pitch_11);
    float3  _S1834 = _S1832 + make_float3 (pSH14_z_4) * _S1833;
    float3  _S1835 = _sh_load_q8_0(packed_11, bounds_11, base_11, int(9), bounds_stride_11, pair_pitch_11);
    float3  dir_n_20 = make_float3 (x_37, y_34, z_34);
    float3  v_dir_n_36 = make_float3 (v_x_27, v_y_27, v_z_24 + dot_0(_S1770, _S1834 + make_float3 (pSH10_z_4) * _S1835));
    float3  _S1836 = (v_dir_n_36 - make_float3 (dot_0(v_dir_n_36, dir_n_20)) * dir_n_20) * make_float3 (inv_norm_35);
    Matrix<float, 3, 3>  _S1837 = makeMatrix<float, 3, 3> (0.0f);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S1838;
    (&_S1838)->primal_0 = _S1736;
    (&_S1838)->differential_0 = _S1837;
    float3  _S1839 = make_float3 (0.0f);
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S1840;
    (&_S1840)->primal_0 = t_40;
    (&_S1840)->differential_0 = _S1839;
    s_bwd_prop_mul_0(&_S1838, &_S1840, _S1836);
    Matrix<float, 3, 3>  _S1841 = transpose_0(_S1838.differential_0);
    *v_mean_26 = *v_mean_26 + _S1836;
    *v_R_26 = *v_R_26 + _S1841;
    *v_t_26 = *v_t_26 + _S1840.differential_0;
    return;
}

inline __device__ void sh3_to_color_q8_vjp_atomic(float3  mean_41, Matrix<float, 3, 3>  R_41, float3  t_41, float3  coeff_dc_46, uchar * packed_12, float2  * bounds_12, longlong base_12, longlong bounds_stride_12, longlong pair_pitch_12, float3  v_colors_28, float3  * v_coeff_dc_27, float3  * v_coeffs_27, float3  * v_mean_27, Matrix<float, 3, 3>  * v_R_27, float3  * v_t_27)
{
    Matrix<float, 3, 3>  _S1842 = transpose_0(R_41);
    float3  _S1843 = mean_41 + mul_0(_S1842, t_41);
    float3  colors_32 = make_float3 (0.282094806432724f) * coeff_dc_46;
    float _S1844 = _S1843.x;
    float _S1845 = _S1843.y;
    float _S1846 = _S1843.z;
    float inv_norm_36 = (F32_rsqrt((_S1844 * _S1844 + _S1845 * _S1845 + _S1846 * _S1846)));
    float x_38 = _S1844 * inv_norm_36;
    float y_35 = _S1845 * inv_norm_36;
    float z_35 = _S1846 * inv_norm_36;
    float _S1847 = - y_35;
    float3  _S1848 = _sh_load_q8_0(packed_12, bounds_12, base_12, int(0), bounds_stride_12, pair_pitch_12);
    float3  _S1849 = make_float3 (_S1847) * _S1848;
    float3  _S1850 = _sh_load_q8_0(packed_12, bounds_12, base_12, int(1), bounds_stride_12, pair_pitch_12);
    float3  _S1851 = _S1849 + make_float3 (z_35) * _S1850;
    float3  _S1852 = _sh_load_q8_0(packed_12, bounds_12, base_12, int(2), bounds_stride_12, pair_pitch_12);
    float3  colors_33 = colors_32 + make_float3 (0.48860251903533936f) * (_S1851 - make_float3 (x_38) * _S1852);
    float z2_17 = z_35 * z_35;
    float fTmp0B_27 = -1.09254848957061768f * z_35;
    float fC1_17 = x_38 * x_38 - y_35 * y_35;
    float _S1853 = 2.0f * x_38;
    float fS1_17 = _S1853 * y_35;
    float pSH6_23 = 0.94617468118667603f * z2_17 - 0.31539157032966614f;
    float pSH7_20 = fTmp0B_27 * x_38;
    float pSH5_20 = fTmp0B_27 * y_35;
    float pSH8_20 = 0.54627424478530884f * fC1_17;
    float pSH4_20 = 0.54627424478530884f * fS1_17;
    float3  _S1854 = _sh_load_q8_0(packed_12, bounds_12, base_12, int(3), bounds_stride_12, pair_pitch_12);
    float3  _S1855 = make_float3 (pSH4_20) * _S1854;
    float3  _S1856 = _sh_load_q8_0(packed_12, bounds_12, base_12, int(4), bounds_stride_12, pair_pitch_12);
    float3  _S1857 = _S1855 + make_float3 (pSH5_20) * _S1856;
    float3  _S1858 = _sh_load_q8_0(packed_12, bounds_12, base_12, int(5), bounds_stride_12, pair_pitch_12);
    float3  _S1859 = _S1857 + make_float3 (pSH6_23) * _S1858;
    float3  _S1860 = _sh_load_q8_0(packed_12, bounds_12, base_12, int(6), bounds_stride_12, pair_pitch_12);
    float3  _S1861 = _S1859 + make_float3 (pSH7_20) * _S1860;
    float3  _S1862 = _sh_load_q8_0(packed_12, bounds_12, base_12, int(7), bounds_stride_12, pair_pitch_12);
    float3  colors_34 = colors_33 + (_S1861 + make_float3 (pSH8_20) * _S1862);
    float fTmp0C_17 = -2.28522896766662598f * z2_17 + 0.4570457935333252f;
    float fTmp1B_17 = 1.44530570507049561f * z_35;
    float pSH12_15 = z_35 * (1.86588168144226074f * z2_17 - 1.11952900886535645f);
    float pSH13_12 = fTmp0C_17 * x_38;
    float pSH11_12 = fTmp0C_17 * y_35;
    float pSH14_12 = fTmp1B_17 * fC1_17;
    float pSH10_12 = fTmp1B_17 * fS1_17;
    float pSH15_12 = -0.59004360437393188f * (x_38 * fC1_17 - y_35 * fS1_17);
    float pSH9_12 = -0.59004360437393188f * (x_38 * fS1_17 + y_35 * fC1_17);
    float3  _S1863 = _sh_load_q8_0(packed_12, bounds_12, base_12, int(8), bounds_stride_12, pair_pitch_12);
    float3  _S1864 = make_float3 (pSH9_12) * _S1863;
    float3  _S1865 = _sh_load_q8_0(packed_12, bounds_12, base_12, int(9), bounds_stride_12, pair_pitch_12);
    float3  _S1866 = _S1864 + make_float3 (pSH10_12) * _S1865;
    float3  _S1867 = _sh_load_q8_0(packed_12, bounds_12, base_12, int(10), bounds_stride_12, pair_pitch_12);
    float3  _S1868 = _S1866 + make_float3 (pSH11_12) * _S1867;
    float3  _S1869 = _sh_load_q8_0(packed_12, bounds_12, base_12, int(11), bounds_stride_12, pair_pitch_12);
    float3  _S1870 = _S1868 + make_float3 (pSH12_15) * _S1869;
    float3  _S1871 = _sh_load_q8_0(packed_12, bounds_12, base_12, int(12), bounds_stride_12, pair_pitch_12);
    float3  _S1872 = _S1870 + make_float3 (pSH13_12) * _S1871;
    float3  _S1873 = _sh_load_q8_0(packed_12, bounds_12, base_12, int(13), bounds_stride_12, pair_pitch_12);
    float3  _S1874 = _S1872 + make_float3 (pSH14_12) * _S1873;
    float3  _S1875 = _sh_load_q8_0(packed_12, bounds_12, base_12, int(14), bounds_stride_12, pair_pitch_12);
    float3  colors_35 = colors_34 + (_S1874 + make_float3 (pSH15_12) * _S1875);
    float3  _S1876 = v_colors_28 * make_float3 (float((colors_35.x) >= -0.5f), float((colors_35.y) >= -0.5f), float((colors_35.z) >= -0.5f));
    *v_coeff_dc_27 = *v_coeff_dc_27 + make_float3 (0.282094806432724f) * _S1876;
    float3  temp_211 = make_float3 (-0.48860251903533936f * y_35) * _S1876;
    float _S1877 = dot_0(temp_211, temp_211);
    bool _S1878;
    if((F32_isfinite((_S1877))))
    {
        _S1878 = _S1877 != 0.0f;
    }
    else
    {
        _S1878 = false;
    }
    if(_S1878)
    {
        float3  * _S1879 = v_coeffs_27 + int(0);
        float _S1880 = atomicAdd(&(_S1879->x), temp_211.x);
        float _S1881 = atomicAdd(&(_S1879->y), temp_211.y);
        float _S1882 = atomicAdd(&(_S1879->z), temp_211.z);
    }
    float3  temp_212 = make_float3 (0.48860251903533936f * z_35) * _S1876;
    float _S1883 = dot_0(temp_212, temp_212);
    if((F32_isfinite((_S1883))))
    {
        _S1878 = _S1883 != 0.0f;
    }
    else
    {
        _S1878 = false;
    }
    if(_S1878)
    {
        float3  * _S1884 = v_coeffs_27 + int(1);
        float _S1885 = atomicAdd(&(_S1884->x), temp_212.x);
        float _S1886 = atomicAdd(&(_S1884->y), temp_212.y);
        float _S1887 = atomicAdd(&(_S1884->z), temp_212.z);
    }
    float3  temp_213 = make_float3 (-0.48860251903533936f * x_38) * _S1876;
    float _S1888 = dot_0(temp_213, temp_213);
    if((F32_isfinite((_S1888))))
    {
        _S1878 = _S1888 != 0.0f;
    }
    else
    {
        _S1878 = false;
    }
    if(_S1878)
    {
        float3  * _S1889 = v_coeffs_27 + int(2);
        float _S1890 = atomicAdd(&(_S1889->x), temp_213.x);
        float _S1891 = atomicAdd(&(_S1889->y), temp_213.y);
        float _S1892 = atomicAdd(&(_S1889->z), temp_213.z);
    }
    float3  _S1893 = _sh_load_q8_0(packed_12, bounds_12, base_12, int(2), bounds_stride_12, pair_pitch_12);
    float _S1894 = -0.48860251903533936f * dot_0(_S1893, _S1876);
    float3  _S1895 = _sh_load_q8_0(packed_12, bounds_12, base_12, int(0), bounds_stride_12, pair_pitch_12);
    float _S1896 = -0.48860251903533936f * dot_0(_S1895, _S1876);
    float3  _S1897 = _sh_load_q8_0(packed_12, bounds_12, base_12, int(1), bounds_stride_12, pair_pitch_12);
    float _S1898 = 0.48860251903533936f * dot_0(_S1897, _S1876);
    float3  temp_214 = make_float3 (pSH4_20) * _S1876;
    float _S1899 = dot_0(temp_214, temp_214);
    if((F32_isfinite((_S1899))))
    {
        _S1878 = _S1899 != 0.0f;
    }
    else
    {
        _S1878 = false;
    }
    if(_S1878)
    {
        float3  * _S1900 = v_coeffs_27 + int(3);
        float _S1901 = atomicAdd(&(_S1900->x), temp_214.x);
        float _S1902 = atomicAdd(&(_S1900->y), temp_214.y);
        float _S1903 = atomicAdd(&(_S1900->z), temp_214.z);
    }
    float3  temp_215 = make_float3 (pSH5_20) * _S1876;
    float _S1904 = dot_0(temp_215, temp_215);
    if((F32_isfinite((_S1904))))
    {
        _S1878 = _S1904 != 0.0f;
    }
    else
    {
        _S1878 = false;
    }
    if(_S1878)
    {
        float3  * _S1905 = v_coeffs_27 + int(4);
        float _S1906 = atomicAdd(&(_S1905->x), temp_215.x);
        float _S1907 = atomicAdd(&(_S1905->y), temp_215.y);
        float _S1908 = atomicAdd(&(_S1905->z), temp_215.z);
    }
    float3  temp_216 = make_float3 (pSH6_23) * _S1876;
    float _S1909 = dot_0(temp_216, temp_216);
    if((F32_isfinite((_S1909))))
    {
        _S1878 = _S1909 != 0.0f;
    }
    else
    {
        _S1878 = false;
    }
    if(_S1878)
    {
        float3  * _S1910 = v_coeffs_27 + int(5);
        float _S1911 = atomicAdd(&(_S1910->x), temp_216.x);
        float _S1912 = atomicAdd(&(_S1910->y), temp_216.y);
        float _S1913 = atomicAdd(&(_S1910->z), temp_216.z);
    }
    float3  temp_217 = make_float3 (pSH7_20) * _S1876;
    float _S1914 = dot_0(temp_217, temp_217);
    if((F32_isfinite((_S1914))))
    {
        _S1878 = _S1914 != 0.0f;
    }
    else
    {
        _S1878 = false;
    }
    if(_S1878)
    {
        float3  * _S1915 = v_coeffs_27 + int(6);
        float _S1916 = atomicAdd(&(_S1915->x), temp_217.x);
        float _S1917 = atomicAdd(&(_S1915->y), temp_217.y);
        float _S1918 = atomicAdd(&(_S1915->z), temp_217.z);
    }
    float3  temp_218 = make_float3 (pSH8_20) * _S1876;
    float _S1919 = dot_0(temp_218, temp_218);
    if((F32_isfinite((_S1919))))
    {
        _S1878 = _S1919 != 0.0f;
    }
    else
    {
        _S1878 = false;
    }
    if(_S1878)
    {
        float3  * _S1920 = v_coeffs_27 + int(7);
        float _S1921 = atomicAdd(&(_S1920->x), temp_218.x);
        float _S1922 = atomicAdd(&(_S1920->y), temp_218.y);
        float _S1923 = atomicAdd(&(_S1920->z), temp_218.z);
    }
    float fC1_y_9 = -2.0f * y_35;
    float fS1_x_9 = 2.0f * y_35;
    float pSH6_z_11 = 1.89234936237335205f * z_35;
    float pSH7_z_9 = -1.09254848957061768f * x_38;
    float pSH5_z_9 = -1.09254848957061768f * y_35;
    float pSH8_x_15 = 0.54627424478530884f * _S1853;
    float pSH8_y_9 = 0.54627424478530884f * fC1_y_9;
    float pSH4_x_9 = 0.54627424478530884f * fS1_x_9;
    float3  _S1924 = _sh_load_q8_0(packed_12, bounds_12, base_12, int(3), bounds_stride_12, pair_pitch_12);
    float3  _S1925 = make_float3 (pSH4_x_9) * _S1924;
    float3  _S1926 = _sh_load_q8_0(packed_12, bounds_12, base_12, int(7), bounds_stride_12, pair_pitch_12);
    float3  _S1927 = _S1925 + make_float3 (pSH8_x_15) * _S1926;
    float3  _S1928 = _sh_load_q8_0(packed_12, bounds_12, base_12, int(6), bounds_stride_12, pair_pitch_12);
    float v_x_28 = _S1894 + dot_0(_S1876, _S1927 + make_float3 (fTmp0B_27) * _S1928);
    float3  _S1929 = _sh_load_q8_0(packed_12, bounds_12, base_12, int(3), bounds_stride_12, pair_pitch_12);
    float3  _S1930 = make_float3 (pSH8_x_15) * _S1929;
    float3  _S1931 = _sh_load_q8_0(packed_12, bounds_12, base_12, int(7), bounds_stride_12, pair_pitch_12);
    float3  _S1932 = _S1930 + make_float3 (pSH8_y_9) * _S1931;
    float3  _S1933 = _sh_load_q8_0(packed_12, bounds_12, base_12, int(4), bounds_stride_12, pair_pitch_12);
    float v_y_28 = _S1896 + dot_0(_S1876, _S1932 + make_float3 (fTmp0B_27) * _S1933);
    float3  _S1934 = _sh_load_q8_0(packed_12, bounds_12, base_12, int(5), bounds_stride_12, pair_pitch_12);
    float3  _S1935 = make_float3 (pSH6_z_11) * _S1934;
    float3  _S1936 = _sh_load_q8_0(packed_12, bounds_12, base_12, int(6), bounds_stride_12, pair_pitch_12);
    float3  _S1937 = _S1935 + make_float3 (pSH7_z_9) * _S1936;
    float3  _S1938 = _sh_load_q8_0(packed_12, bounds_12, base_12, int(4), bounds_stride_12, pair_pitch_12);
    float v_z_25 = _S1898 + dot_0(_S1876, _S1937 + make_float3 (pSH5_z_9) * _S1938);
    float3  temp_219 = make_float3 (pSH9_12) * _S1876;
    float _S1939 = dot_0(temp_219, temp_219);
    if((F32_isfinite((_S1939))))
    {
        _S1878 = _S1939 != 0.0f;
    }
    else
    {
        _S1878 = false;
    }
    if(_S1878)
    {
        float3  * _S1940 = v_coeffs_27 + int(8);
        float _S1941 = atomicAdd(&(_S1940->x), temp_219.x);
        float _S1942 = atomicAdd(&(_S1940->y), temp_219.y);
        float _S1943 = atomicAdd(&(_S1940->z), temp_219.z);
    }
    float3  temp_220 = make_float3 (pSH10_12) * _S1876;
    float _S1944 = dot_0(temp_220, temp_220);
    if((F32_isfinite((_S1944))))
    {
        _S1878 = _S1944 != 0.0f;
    }
    else
    {
        _S1878 = false;
    }
    if(_S1878)
    {
        float3  * _S1945 = v_coeffs_27 + int(9);
        float _S1946 = atomicAdd(&(_S1945->x), temp_220.x);
        float _S1947 = atomicAdd(&(_S1945->y), temp_220.y);
        float _S1948 = atomicAdd(&(_S1945->z), temp_220.z);
    }
    float3  temp_221 = make_float3 (pSH11_12) * _S1876;
    float _S1949 = dot_0(temp_221, temp_221);
    if((F32_isfinite((_S1949))))
    {
        _S1878 = _S1949 != 0.0f;
    }
    else
    {
        _S1878 = false;
    }
    if(_S1878)
    {
        float3  * _S1950 = v_coeffs_27 + int(10);
        float _S1951 = atomicAdd(&(_S1950->x), temp_221.x);
        float _S1952 = atomicAdd(&(_S1950->y), temp_221.y);
        float _S1953 = atomicAdd(&(_S1950->z), temp_221.z);
    }
    float3  temp_222 = make_float3 (pSH12_15) * _S1876;
    float _S1954 = dot_0(temp_222, temp_222);
    if((F32_isfinite((_S1954))))
    {
        _S1878 = _S1954 != 0.0f;
    }
    else
    {
        _S1878 = false;
    }
    if(_S1878)
    {
        float3  * _S1955 = v_coeffs_27 + int(11);
        float _S1956 = atomicAdd(&(_S1955->x), temp_222.x);
        float _S1957 = atomicAdd(&(_S1955->y), temp_222.y);
        float _S1958 = atomicAdd(&(_S1955->z), temp_222.z);
    }
    float3  temp_223 = make_float3 (pSH13_12) * _S1876;
    float _S1959 = dot_0(temp_223, temp_223);
    if((F32_isfinite((_S1959))))
    {
        _S1878 = _S1959 != 0.0f;
    }
    else
    {
        _S1878 = false;
    }
    if(_S1878)
    {
        float3  * _S1960 = v_coeffs_27 + int(12);
        float _S1961 = atomicAdd(&(_S1960->x), temp_223.x);
        float _S1962 = atomicAdd(&(_S1960->y), temp_223.y);
        float _S1963 = atomicAdd(&(_S1960->z), temp_223.z);
    }
    float3  temp_224 = make_float3 (pSH14_12) * _S1876;
    float _S1964 = dot_0(temp_224, temp_224);
    if((F32_isfinite((_S1964))))
    {
        _S1878 = _S1964 != 0.0f;
    }
    else
    {
        _S1878 = false;
    }
    if(_S1878)
    {
        float3  * _S1965 = v_coeffs_27 + int(13);
        float _S1966 = atomicAdd(&(_S1965->x), temp_224.x);
        float _S1967 = atomicAdd(&(_S1965->y), temp_224.y);
        float _S1968 = atomicAdd(&(_S1965->z), temp_224.z);
    }
    float3  temp_225 = make_float3 (pSH15_12) * _S1876;
    float _S1969 = dot_0(temp_225, temp_225);
    if((F32_isfinite((_S1969))))
    {
        _S1878 = _S1969 != 0.0f;
    }
    else
    {
        _S1878 = false;
    }
    if(_S1878)
    {
        float3  * _S1970 = v_coeffs_27 + int(14);
        float _S1971 = atomicAdd(&(_S1970->x), temp_225.x);
        float _S1972 = atomicAdd(&(_S1970->y), temp_225.y);
        float _S1973 = atomicAdd(&(_S1970->z), temp_225.z);
    }
    float fTmp0C_z_9 = -4.57045793533325195f * z_35;
    float _S1974 = x_38 * _S1853;
    float _S1975 = y_35 * _S1853;
    float pSH12_z_7 = 5.59764480590820312f * z2_17 - 1.11952900886535645f;
    float pSH13_z_5 = fTmp0C_z_9 * x_38;
    float pSH11_z_5 = fTmp0C_z_9 * y_35;
    float pSH14_x_9 = fTmp1B_17 * _S1853;
    float pSH14_y_5 = fTmp1B_17 * fC1_y_9;
    float pSH14_z_5 = 1.44530570507049561f * fC1_17;
    float pSH10_x_5 = fTmp1B_17 * fS1_x_9;
    float pSH10_z_5 = 1.44530570507049561f * fS1_17;
    float pSH15_x_5 = -0.59004360437393188f * (fC1_17 + _S1974 - y_35 * fS1_x_9);
    float pSH15_y_5 = -0.59004360437393188f * (x_38 * fC1_y_9 - fS1_17 - _S1975);
    float pSH9_x_5 = -0.59004360437393188f * (fS1_17 + x_38 * fS1_x_9 + _S1975);
    float pSH9_y_5 = -0.59004360437393188f * (_S1974 + fC1_17 + y_35 * fC1_y_9);
    float3  _S1976 = _sh_load_q8_0(packed_12, bounds_12, base_12, int(8), bounds_stride_12, pair_pitch_12);
    float3  _S1977 = make_float3 (pSH9_x_5) * _S1976;
    float3  _S1978 = _sh_load_q8_0(packed_12, bounds_12, base_12, int(14), bounds_stride_12, pair_pitch_12);
    float3  _S1979 = _S1977 + make_float3 (pSH15_x_5) * _S1978;
    float3  _S1980 = _sh_load_q8_0(packed_12, bounds_12, base_12, int(9), bounds_stride_12, pair_pitch_12);
    float3  _S1981 = _S1979 + make_float3 (pSH10_x_5) * _S1980;
    float3  _S1982 = _sh_load_q8_0(packed_12, bounds_12, base_12, int(13), bounds_stride_12, pair_pitch_12);
    float3  _S1983 = _S1981 + make_float3 (pSH14_x_9) * _S1982;
    float3  _S1984 = _sh_load_q8_0(packed_12, bounds_12, base_12, int(12), bounds_stride_12, pair_pitch_12);
    float v_x_29 = v_x_28 + dot_0(_S1876, _S1983 + make_float3 (fTmp0C_17) * _S1984);
    float3  _S1985 = _sh_load_q8_0(packed_12, bounds_12, base_12, int(8), bounds_stride_12, pair_pitch_12);
    float3  _S1986 = make_float3 (pSH9_y_5) * _S1985;
    float3  _S1987 = _sh_load_q8_0(packed_12, bounds_12, base_12, int(14), bounds_stride_12, pair_pitch_12);
    float3  _S1988 = _S1986 + make_float3 (pSH15_y_5) * _S1987;
    float3  _S1989 = _sh_load_q8_0(packed_12, bounds_12, base_12, int(9), bounds_stride_12, pair_pitch_12);
    float3  _S1990 = _S1988 + make_float3 (pSH14_x_9) * _S1989;
    float3  _S1991 = _sh_load_q8_0(packed_12, bounds_12, base_12, int(13), bounds_stride_12, pair_pitch_12);
    float3  _S1992 = _S1990 + make_float3 (pSH14_y_5) * _S1991;
    float3  _S1993 = _sh_load_q8_0(packed_12, bounds_12, base_12, int(10), bounds_stride_12, pair_pitch_12);
    float v_y_29 = v_y_28 + dot_0(_S1876, _S1992 + make_float3 (fTmp0C_17) * _S1993);
    float3  _S1994 = _sh_load_q8_0(packed_12, bounds_12, base_12, int(11), bounds_stride_12, pair_pitch_12);
    float3  _S1995 = make_float3 (pSH12_z_7) * _S1994;
    float3  _S1996 = _sh_load_q8_0(packed_12, bounds_12, base_12, int(12), bounds_stride_12, pair_pitch_12);
    float3  _S1997 = _S1995 + make_float3 (pSH13_z_5) * _S1996;
    float3  _S1998 = _sh_load_q8_0(packed_12, bounds_12, base_12, int(10), bounds_stride_12, pair_pitch_12);
    float3  _S1999 = _S1997 + make_float3 (pSH11_z_5) * _S1998;
    float3  _S2000 = _sh_load_q8_0(packed_12, bounds_12, base_12, int(13), bounds_stride_12, pair_pitch_12);
    float3  _S2001 = _S1999 + make_float3 (pSH14_z_5) * _S2000;
    float3  _S2002 = _sh_load_q8_0(packed_12, bounds_12, base_12, int(9), bounds_stride_12, pair_pitch_12);
    float3  dir_n_21 = make_float3 (x_38, y_35, z_35);
    float3  v_dir_n_37 = make_float3 (v_x_29, v_y_29, v_z_25 + dot_0(_S1876, _S2001 + make_float3 (pSH10_z_5) * _S2002));
    float3  _S2003 = (v_dir_n_37 - make_float3 (dot_0(v_dir_n_37, dir_n_21)) * dir_n_21) * make_float3 (inv_norm_36);
    Matrix<float, 3, 3>  _S2004 = makeMatrix<float, 3, 3> (0.0f);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S2005;
    (&_S2005)->primal_0 = _S1842;
    (&_S2005)->differential_0 = _S2004;
    float3  _S2006 = make_float3 (0.0f);
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S2007;
    (&_S2007)->primal_0 = t_41;
    (&_S2007)->differential_0 = _S2006;
    s_bwd_prop_mul_0(&_S2005, &_S2007, _S2003);
    Matrix<float, 3, 3>  _S2008 = transpose_0(_S2005.differential_0);
    *v_mean_27 = *v_mean_27 + _S2003;
    *v_R_27 = *v_R_27 + _S2008;
    *v_t_27 = *v_t_27 + _S2007.differential_0;
    return;
}

inline __device__ float3  sh4_to_color_q8(float3  mean_42, Matrix<float, 3, 3>  R_42, float3  t_42, float3  coeff_dc_47, uchar * packed_13, float2  * bounds_13, longlong base_13, longlong bounds_stride_13, longlong pair_pitch_13)
{
    float3  _S2009 = mean_42 + mul_0(transpose_0(R_42), t_42);
    float3  colors_36 = make_float3 (0.282094806432724f) * coeff_dc_47;
    float _S2010 = _S2009.x;
    float _S2011 = _S2009.y;
    float _S2012 = _S2009.z;
    float inv_norm_37 = (F32_rsqrt((_S2010 * _S2010 + _S2011 * _S2011 + _S2012 * _S2012)));
    float x_39 = _S2010 * inv_norm_37;
    float y_36 = _S2011 * inv_norm_37;
    float z_36 = _S2012 * inv_norm_37;
    float _S2013 = - y_36;
    float3  _S2014 = _sh_load_q8_0(packed_13, bounds_13, base_13, int(0), bounds_stride_13, pair_pitch_13);
    float3  _S2015 = make_float3 (_S2013) * _S2014;
    float3  _S2016 = _sh_load_q8_0(packed_13, bounds_13, base_13, int(1), bounds_stride_13, pair_pitch_13);
    float3  _S2017 = _S2015 + make_float3 (z_36) * _S2016;
    float3  _S2018 = _sh_load_q8_0(packed_13, bounds_13, base_13, int(2), bounds_stride_13, pair_pitch_13);
    float3  colors_37 = colors_36 + make_float3 (0.48860251903533936f) * (_S2017 - make_float3 (x_39) * _S2018);
    float z2_18 = z_36 * z_36;
    float fTmp0B_28 = -1.09254848957061768f * z_36;
    float fC1_18 = x_39 * x_39 - y_36 * y_36;
    float fS1_18 = 2.0f * x_39 * y_36;
    float pSH6_24 = 0.94617468118667603f * z2_18 - 0.31539157032966614f;
    float pSH7_21 = fTmp0B_28 * x_39;
    float pSH5_21 = fTmp0B_28 * y_36;
    float pSH8_21 = 0.54627424478530884f * fC1_18;
    float pSH4_21 = 0.54627424478530884f * fS1_18;
    float3  _S2019 = _sh_load_q8_0(packed_13, bounds_13, base_13, int(3), bounds_stride_13, pair_pitch_13);
    float3  _S2020 = make_float3 (pSH4_21) * _S2019;
    float3  _S2021 = _sh_load_q8_0(packed_13, bounds_13, base_13, int(4), bounds_stride_13, pair_pitch_13);
    float3  _S2022 = _S2020 + make_float3 (pSH5_21) * _S2021;
    float3  _S2023 = _sh_load_q8_0(packed_13, bounds_13, base_13, int(5), bounds_stride_13, pair_pitch_13);
    float3  _S2024 = _S2022 + make_float3 (pSH6_24) * _S2023;
    float3  _S2025 = _sh_load_q8_0(packed_13, bounds_13, base_13, int(6), bounds_stride_13, pair_pitch_13);
    float3  _S2026 = _S2024 + make_float3 (pSH7_21) * _S2025;
    float3  _S2027 = _sh_load_q8_0(packed_13, bounds_13, base_13, int(7), bounds_stride_13, pair_pitch_13);
    float3  colors_38 = colors_37 + (_S2026 + make_float3 (pSH8_21) * _S2027);
    float fTmp0C_18 = -2.28522896766662598f * z2_18 + 0.4570457935333252f;
    float fTmp1B_18 = 1.44530570507049561f * z_36;
    float fC2_8 = x_39 * fC1_18 - y_36 * fS1_18;
    float fS2_8 = x_39 * fS1_18 + y_36 * fC1_18;
    float pSH12_16 = z_36 * (1.86588168144226074f * z2_18 - 1.11952900886535645f);
    float pSH13_13 = fTmp0C_18 * x_39;
    float pSH11_13 = fTmp0C_18 * y_36;
    float pSH14_13 = fTmp1B_18 * fC1_18;
    float pSH10_13 = fTmp1B_18 * fS1_18;
    float pSH15_13 = -0.59004360437393188f * fC2_8;
    float pSH9_13 = -0.59004360437393188f * fS2_8;
    float3  _S2028 = _sh_load_q8_0(packed_13, bounds_13, base_13, int(8), bounds_stride_13, pair_pitch_13);
    float3  _S2029 = make_float3 (pSH9_13) * _S2028;
    float3  _S2030 = _sh_load_q8_0(packed_13, bounds_13, base_13, int(9), bounds_stride_13, pair_pitch_13);
    float3  _S2031 = _S2029 + make_float3 (pSH10_13) * _S2030;
    float3  _S2032 = _sh_load_q8_0(packed_13, bounds_13, base_13, int(10), bounds_stride_13, pair_pitch_13);
    float3  _S2033 = _S2031 + make_float3 (pSH11_13) * _S2032;
    float3  _S2034 = _sh_load_q8_0(packed_13, bounds_13, base_13, int(11), bounds_stride_13, pair_pitch_13);
    float3  _S2035 = _S2033 + make_float3 (pSH12_16) * _S2034;
    float3  _S2036 = _sh_load_q8_0(packed_13, bounds_13, base_13, int(12), bounds_stride_13, pair_pitch_13);
    float3  _S2037 = _S2035 + make_float3 (pSH13_13) * _S2036;
    float3  _S2038 = _sh_load_q8_0(packed_13, bounds_13, base_13, int(13), bounds_stride_13, pair_pitch_13);
    float3  _S2039 = _S2037 + make_float3 (pSH14_13) * _S2038;
    float3  _S2040 = _sh_load_q8_0(packed_13, bounds_13, base_13, int(14), bounds_stride_13, pair_pitch_13);
    float3  colors_39 = colors_38 + (_S2039 + make_float3 (pSH15_13) * _S2040);
    float fTmp0D_8 = z_36 * (-4.68332576751708984f * z2_18 + 2.00713968276977539f);
    float fTmp1C_8 = 3.31161141395568848f * z2_18 - 0.47308734059333801f;
    float fTmp2B_8 = -1.77013075351715088f * z_36;
    float pSH20_7 = 1.9843134880065918f * z_36 * pSH12_16 - 1.00623059272766113f * pSH6_24;
    float pSH21_5 = fTmp0D_8 * x_39;
    float pSH19_5 = fTmp0D_8 * y_36;
    float pSH22_5 = fTmp1C_8 * fC1_18;
    float pSH18_5 = fTmp1C_8 * fS1_18;
    float pSH23_5 = fTmp2B_8 * fC2_8;
    float pSH17_5 = fTmp2B_8 * fS2_8;
    float pSH24_5 = 0.62583571672439575f * (x_39 * fC2_8 - y_36 * fS2_8);
    float pSH16_5 = 0.62583571672439575f * (x_39 * fS2_8 + y_36 * fC2_8);
    float3  _S2041 = _sh_load_q8_0(packed_13, bounds_13, base_13, int(15), bounds_stride_13, pair_pitch_13);
    float3  _S2042 = make_float3 (pSH16_5) * _S2041;
    float3  _S2043 = _sh_load_q8_0(packed_13, bounds_13, base_13, int(16), bounds_stride_13, pair_pitch_13);
    float3  _S2044 = _S2042 + make_float3 (pSH17_5) * _S2043;
    float3  _S2045 = _sh_load_q8_0(packed_13, bounds_13, base_13, int(17), bounds_stride_13, pair_pitch_13);
    float3  _S2046 = _S2044 + make_float3 (pSH18_5) * _S2045;
    float3  _S2047 = _sh_load_q8_0(packed_13, bounds_13, base_13, int(18), bounds_stride_13, pair_pitch_13);
    float3  _S2048 = _S2046 + make_float3 (pSH19_5) * _S2047;
    float3  _S2049 = _sh_load_q8_0(packed_13, bounds_13, base_13, int(19), bounds_stride_13, pair_pitch_13);
    float3  _S2050 = _S2048 + make_float3 (pSH20_7) * _S2049;
    float3  _S2051 = _sh_load_q8_0(packed_13, bounds_13, base_13, int(20), bounds_stride_13, pair_pitch_13);
    float3  _S2052 = _S2050 + make_float3 (pSH21_5) * _S2051;
    float3  _S2053 = _sh_load_q8_0(packed_13, bounds_13, base_13, int(21), bounds_stride_13, pair_pitch_13);
    float3  _S2054 = _S2052 + make_float3 (pSH22_5) * _S2053;
    float3  _S2055 = _sh_load_q8_0(packed_13, bounds_13, base_13, int(22), bounds_stride_13, pair_pitch_13);
    float3  _S2056 = _S2054 + make_float3 (pSH23_5) * _S2055;
    float3  _S2057 = _sh_load_q8_0(packed_13, bounds_13, base_13, int(23), bounds_stride_13, pair_pitch_13);
    return max_0(colors_39 + (_S2056 + make_float3 (pSH24_5) * _S2057) + make_float3 (0.5f), make_float3 (0.0f));
}

inline __device__ void sh4_to_color_q8_vjp_inplace(float3  mean_43, Matrix<float, 3, 3>  R_43, float3  t_43, float3  coeff_dc_48, uchar * packed_14, float2  * bounds_14, longlong base_14, longlong bounds_stride_14, longlong pair_pitch_14, float3  v_colors_29, float3  * v_coeff_dc_28, float3  * v_coeffs_28, float3  * v_mean_28, Matrix<float, 3, 3>  * v_R_28, float3  * v_t_28)
{
    Matrix<float, 3, 3>  _S2058 = transpose_0(R_43);
    float3  _S2059 = mean_43 + mul_0(_S2058, t_43);
    float3  colors_40 = make_float3 (0.282094806432724f) * coeff_dc_48;
    float _S2060 = _S2059.x;
    float _S2061 = _S2059.y;
    float _S2062 = _S2059.z;
    float inv_norm_38 = (F32_rsqrt((_S2060 * _S2060 + _S2061 * _S2061 + _S2062 * _S2062)));
    float x_40 = _S2060 * inv_norm_38;
    float y_37 = _S2061 * inv_norm_38;
    float z_37 = _S2062 * inv_norm_38;
    float _S2063 = - y_37;
    float3  _S2064 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(0), bounds_stride_14, pair_pitch_14);
    float3  _S2065 = make_float3 (_S2063) * _S2064;
    float3  _S2066 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(1), bounds_stride_14, pair_pitch_14);
    float3  _S2067 = _S2065 + make_float3 (z_37) * _S2066;
    float3  _S2068 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(2), bounds_stride_14, pair_pitch_14);
    float3  colors_41 = colors_40 + make_float3 (0.48860251903533936f) * (_S2067 - make_float3 (x_40) * _S2068);
    float z2_19 = z_37 * z_37;
    float fTmp0B_29 = -1.09254848957061768f * z_37;
    float fC1_19 = x_40 * x_40 - y_37 * y_37;
    float _S2069 = 2.0f * x_40;
    float fS1_19 = _S2069 * y_37;
    float pSH6_25 = 0.94617468118667603f * z2_19 - 0.31539157032966614f;
    float pSH7_22 = fTmp0B_29 * x_40;
    float pSH5_22 = fTmp0B_29 * y_37;
    float pSH8_22 = 0.54627424478530884f * fC1_19;
    float pSH4_22 = 0.54627424478530884f * fS1_19;
    float3  _S2070 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(3), bounds_stride_14, pair_pitch_14);
    float3  _S2071 = make_float3 (pSH4_22) * _S2070;
    float3  _S2072 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(4), bounds_stride_14, pair_pitch_14);
    float3  _S2073 = _S2071 + make_float3 (pSH5_22) * _S2072;
    float3  _S2074 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(5), bounds_stride_14, pair_pitch_14);
    float3  _S2075 = _S2073 + make_float3 (pSH6_25) * _S2074;
    float3  _S2076 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(6), bounds_stride_14, pair_pitch_14);
    float3  _S2077 = _S2075 + make_float3 (pSH7_22) * _S2076;
    float3  _S2078 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(7), bounds_stride_14, pair_pitch_14);
    float3  colors_42 = colors_41 + (_S2077 + make_float3 (pSH8_22) * _S2078);
    float fTmp0C_19 = -2.28522896766662598f * z2_19 + 0.4570457935333252f;
    float fTmp1B_19 = 1.44530570507049561f * z_37;
    float fC2_9 = x_40 * fC1_19 - y_37 * fS1_19;
    float fS2_9 = x_40 * fS1_19 + y_37 * fC1_19;
    float pSH12_17 = z_37 * (1.86588168144226074f * z2_19 - 1.11952900886535645f);
    float pSH13_14 = fTmp0C_19 * x_40;
    float pSH11_14 = fTmp0C_19 * y_37;
    float pSH14_14 = fTmp1B_19 * fC1_19;
    float pSH10_14 = fTmp1B_19 * fS1_19;
    float pSH15_14 = -0.59004360437393188f * fC2_9;
    float pSH9_14 = -0.59004360437393188f * fS2_9;
    float3  _S2079 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(8), bounds_stride_14, pair_pitch_14);
    float3  _S2080 = make_float3 (pSH9_14) * _S2079;
    float3  _S2081 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(9), bounds_stride_14, pair_pitch_14);
    float3  _S2082 = _S2080 + make_float3 (pSH10_14) * _S2081;
    float3  _S2083 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(10), bounds_stride_14, pair_pitch_14);
    float3  _S2084 = _S2082 + make_float3 (pSH11_14) * _S2083;
    float3  _S2085 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(11), bounds_stride_14, pair_pitch_14);
    float3  _S2086 = _S2084 + make_float3 (pSH12_17) * _S2085;
    float3  _S2087 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(12), bounds_stride_14, pair_pitch_14);
    float3  _S2088 = _S2086 + make_float3 (pSH13_14) * _S2087;
    float3  _S2089 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(13), bounds_stride_14, pair_pitch_14);
    float3  _S2090 = _S2088 + make_float3 (pSH14_14) * _S2089;
    float3  _S2091 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(14), bounds_stride_14, pair_pitch_14);
    float3  colors_43 = colors_42 + (_S2090 + make_float3 (pSH15_14) * _S2091);
    float fTmp0D_9 = z_37 * (-4.68332576751708984f * z2_19 + 2.00713968276977539f);
    float fTmp1C_9 = 3.31161141395568848f * z2_19 - 0.47308734059333801f;
    float fTmp2B_9 = -1.77013075351715088f * z_37;
    float _S2092 = 1.9843134880065918f * z_37 * pSH12_17;
    float pSH20_8 = _S2092 - 1.00623059272766113f * pSH6_25;
    float pSH21_6 = fTmp0D_9 * x_40;
    float pSH19_6 = fTmp0D_9 * y_37;
    float pSH22_6 = fTmp1C_9 * fC1_19;
    float pSH18_6 = fTmp1C_9 * fS1_19;
    float pSH23_6 = fTmp2B_9 * fC2_9;
    float pSH17_6 = fTmp2B_9 * fS2_9;
    float pSH24_6 = 0.62583571672439575f * (x_40 * fC2_9 - y_37 * fS2_9);
    float pSH16_6 = 0.62583571672439575f * (x_40 * fS2_9 + y_37 * fC2_9);
    float3  _S2093 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(15), bounds_stride_14, pair_pitch_14);
    float3  _S2094 = make_float3 (pSH16_6) * _S2093;
    float3  _S2095 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(16), bounds_stride_14, pair_pitch_14);
    float3  _S2096 = _S2094 + make_float3 (pSH17_6) * _S2095;
    float3  _S2097 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(17), bounds_stride_14, pair_pitch_14);
    float3  _S2098 = _S2096 + make_float3 (pSH18_6) * _S2097;
    float3  _S2099 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(18), bounds_stride_14, pair_pitch_14);
    float3  _S2100 = _S2098 + make_float3 (pSH19_6) * _S2099;
    float3  _S2101 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(19), bounds_stride_14, pair_pitch_14);
    float3  _S2102 = _S2100 + make_float3 (pSH20_8) * _S2101;
    float3  _S2103 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(20), bounds_stride_14, pair_pitch_14);
    float3  _S2104 = _S2102 + make_float3 (pSH21_6) * _S2103;
    float3  _S2105 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(21), bounds_stride_14, pair_pitch_14);
    float3  _S2106 = _S2104 + make_float3 (pSH22_6) * _S2105;
    float3  _S2107 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(22), bounds_stride_14, pair_pitch_14);
    float3  _S2108 = _S2106 + make_float3 (pSH23_6) * _S2107;
    float3  _S2109 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(23), bounds_stride_14, pair_pitch_14);
    float3  colors_44 = colors_43 + (_S2108 + make_float3 (pSH24_6) * _S2109);
    float3  _S2110 = v_colors_29 * make_float3 (float((colors_44.x) >= -0.5f), float((colors_44.y) >= -0.5f), float((colors_44.z) >= -0.5f));
    *v_coeff_dc_28 = *v_coeff_dc_28 + make_float3 (0.282094806432724f) * _S2110;
    float3  * _S2111 = v_coeffs_28 + int(0);
    *_S2111 = *_S2111 + make_float3 (-0.48860251903533936f * y_37) * _S2110;
    float3  * _S2112 = v_coeffs_28 + int(1);
    *_S2112 = *_S2112 + make_float3 (0.48860251903533936f * z_37) * _S2110;
    float3  * _S2113 = v_coeffs_28 + int(2);
    *_S2113 = *_S2113 + make_float3 (-0.48860251903533936f * x_40) * _S2110;
    float3  _S2114 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(2), bounds_stride_14, pair_pitch_14);
    float _S2115 = -0.48860251903533936f * dot_0(_S2114, _S2110);
    float3  _S2116 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(0), bounds_stride_14, pair_pitch_14);
    float _S2117 = -0.48860251903533936f * dot_0(_S2116, _S2110);
    float3  _S2118 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(1), bounds_stride_14, pair_pitch_14);
    float _S2119 = 0.48860251903533936f * dot_0(_S2118, _S2110);
    float3  * _S2120 = v_coeffs_28 + int(3);
    *_S2120 = *_S2120 + make_float3 (pSH4_22) * _S2110;
    float3  * _S2121 = v_coeffs_28 + int(4);
    *_S2121 = *_S2121 + make_float3 (pSH5_22) * _S2110;
    float3  * _S2122 = v_coeffs_28 + int(5);
    *_S2122 = *_S2122 + make_float3 (pSH6_25) * _S2110;
    float3  * _S2123 = v_coeffs_28 + int(6);
    *_S2123 = *_S2123 + make_float3 (pSH7_22) * _S2110;
    float3  * _S2124 = v_coeffs_28 + int(7);
    *_S2124 = *_S2124 + make_float3 (pSH8_22) * _S2110;
    float fC1_y_10 = -2.0f * y_37;
    float fS1_x_10 = 2.0f * y_37;
    float pSH6_z_12 = 1.89234936237335205f * z_37;
    float pSH7_z_10 = -1.09254848957061768f * x_40;
    float pSH5_z_10 = -1.09254848957061768f * y_37;
    float pSH8_x_16 = 0.54627424478530884f * _S2069;
    float pSH8_y_10 = 0.54627424478530884f * fC1_y_10;
    float pSH4_x_10 = 0.54627424478530884f * fS1_x_10;
    float3  _S2125 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(3), bounds_stride_14, pair_pitch_14);
    float3  _S2126 = make_float3 (pSH4_x_10) * _S2125;
    float3  _S2127 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(7), bounds_stride_14, pair_pitch_14);
    float3  _S2128 = _S2126 + make_float3 (pSH8_x_16) * _S2127;
    float3  _S2129 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(6), bounds_stride_14, pair_pitch_14);
    float v_x_30 = _S2115 + dot_0(_S2110, _S2128 + make_float3 (fTmp0B_29) * _S2129);
    float3  _S2130 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(3), bounds_stride_14, pair_pitch_14);
    float3  _S2131 = make_float3 (pSH8_x_16) * _S2130;
    float3  _S2132 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(7), bounds_stride_14, pair_pitch_14);
    float3  _S2133 = _S2131 + make_float3 (pSH8_y_10) * _S2132;
    float3  _S2134 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(4), bounds_stride_14, pair_pitch_14);
    float v_y_30 = _S2117 + dot_0(_S2110, _S2133 + make_float3 (fTmp0B_29) * _S2134);
    float3  _S2135 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(5), bounds_stride_14, pair_pitch_14);
    float3  _S2136 = make_float3 (pSH6_z_12) * _S2135;
    float3  _S2137 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(6), bounds_stride_14, pair_pitch_14);
    float3  _S2138 = _S2136 + make_float3 (pSH7_z_10) * _S2137;
    float3  _S2139 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(4), bounds_stride_14, pair_pitch_14);
    float v_z_26 = _S2119 + dot_0(_S2110, _S2138 + make_float3 (pSH5_z_10) * _S2139);
    float3  * _S2140 = v_coeffs_28 + int(8);
    *_S2140 = *_S2140 + make_float3 (pSH9_14) * _S2110;
    float3  * _S2141 = v_coeffs_28 + int(9);
    *_S2141 = *_S2141 + make_float3 (pSH10_14) * _S2110;
    float3  * _S2142 = v_coeffs_28 + int(10);
    *_S2142 = *_S2142 + make_float3 (pSH11_14) * _S2110;
    float3  * _S2143 = v_coeffs_28 + int(11);
    *_S2143 = *_S2143 + make_float3 (pSH12_17) * _S2110;
    float3  * _S2144 = v_coeffs_28 + int(12);
    *_S2144 = *_S2144 + make_float3 (pSH13_14) * _S2110;
    float3  * _S2145 = v_coeffs_28 + int(13);
    *_S2145 = *_S2145 + make_float3 (pSH14_14) * _S2110;
    float3  * _S2146 = v_coeffs_28 + int(14);
    *_S2146 = *_S2146 + make_float3 (pSH15_14) * _S2110;
    float fTmp0C_z_10 = -4.57045793533325195f * z_37;
    float _S2147 = x_40 * _S2069;
    float fC2_x_4 = fC1_19 + _S2147 - y_37 * fS1_x_10;
    float _S2148 = y_37 * _S2069;
    float fC2_y_4 = x_40 * fC1_y_10 - fS1_19 - _S2148;
    float fS2_x_4 = fS1_19 + x_40 * fS1_x_10 + _S2148;
    float fS2_y_4 = _S2147 + fC1_19 + y_37 * fC1_y_10;
    float pSH12_z_8 = 5.59764480590820312f * z2_19 - 1.11952900886535645f;
    float pSH13_z_6 = fTmp0C_z_10 * x_40;
    float pSH11_z_6 = fTmp0C_z_10 * y_37;
    float pSH14_x_10 = fTmp1B_19 * _S2069;
    float pSH14_y_6 = fTmp1B_19 * fC1_y_10;
    float pSH14_z_6 = 1.44530570507049561f * fC1_19;
    float pSH10_x_6 = fTmp1B_19 * fS1_x_10;
    float pSH10_z_6 = 1.44530570507049561f * fS1_19;
    float pSH15_x_6 = -0.59004360437393188f * fC2_x_4;
    float pSH15_y_6 = -0.59004360437393188f * fC2_y_4;
    float pSH9_x_6 = -0.59004360437393188f * fS2_x_4;
    float pSH9_y_6 = -0.59004360437393188f * fS2_y_4;
    float3  _S2149 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(8), bounds_stride_14, pair_pitch_14);
    float3  _S2150 = make_float3 (pSH9_x_6) * _S2149;
    float3  _S2151 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(14), bounds_stride_14, pair_pitch_14);
    float3  _S2152 = _S2150 + make_float3 (pSH15_x_6) * _S2151;
    float3  _S2153 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(9), bounds_stride_14, pair_pitch_14);
    float3  _S2154 = _S2152 + make_float3 (pSH10_x_6) * _S2153;
    float3  _S2155 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(13), bounds_stride_14, pair_pitch_14);
    float3  _S2156 = _S2154 + make_float3 (pSH14_x_10) * _S2155;
    float3  _S2157 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(12), bounds_stride_14, pair_pitch_14);
    float v_x_31 = v_x_30 + dot_0(_S2110, _S2156 + make_float3 (fTmp0C_19) * _S2157);
    float3  _S2158 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(8), bounds_stride_14, pair_pitch_14);
    float3  _S2159 = make_float3 (pSH9_y_6) * _S2158;
    float3  _S2160 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(14), bounds_stride_14, pair_pitch_14);
    float3  _S2161 = _S2159 + make_float3 (pSH15_y_6) * _S2160;
    float3  _S2162 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(9), bounds_stride_14, pair_pitch_14);
    float3  _S2163 = _S2161 + make_float3 (pSH14_x_10) * _S2162;
    float3  _S2164 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(13), bounds_stride_14, pair_pitch_14);
    float3  _S2165 = _S2163 + make_float3 (pSH14_y_6) * _S2164;
    float3  _S2166 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(10), bounds_stride_14, pair_pitch_14);
    float v_y_31 = v_y_30 + dot_0(_S2110, _S2165 + make_float3 (fTmp0C_19) * _S2166);
    float3  _S2167 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(11), bounds_stride_14, pair_pitch_14);
    float3  _S2168 = make_float3 (pSH12_z_8) * _S2167;
    float3  _S2169 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(12), bounds_stride_14, pair_pitch_14);
    float3  _S2170 = _S2168 + make_float3 (pSH13_z_6) * _S2169;
    float3  _S2171 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(10), bounds_stride_14, pair_pitch_14);
    float3  _S2172 = _S2170 + make_float3 (pSH11_z_6) * _S2171;
    float3  _S2173 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(13), bounds_stride_14, pair_pitch_14);
    float3  _S2174 = _S2172 + make_float3 (pSH14_z_6) * _S2173;
    float3  _S2175 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(9), bounds_stride_14, pair_pitch_14);
    float v_z_27 = v_z_26 + dot_0(_S2110, _S2174 + make_float3 (pSH10_z_6) * _S2175);
    float pSH20_9 = _S2092 + -1.00623059272766113f * pSH6_25;
    float3  * _S2176 = v_coeffs_28 + int(15);
    *_S2176 = *_S2176 + make_float3 (pSH16_6) * _S2110;
    float3  * _S2177 = v_coeffs_28 + int(16);
    *_S2177 = *_S2177 + make_float3 (pSH17_6) * _S2110;
    float3  * _S2178 = v_coeffs_28 + int(17);
    *_S2178 = *_S2178 + make_float3 (pSH18_6) * _S2110;
    float3  * _S2179 = v_coeffs_28 + int(18);
    *_S2179 = *_S2179 + make_float3 (pSH19_6) * _S2110;
    float3  * _S2180 = v_coeffs_28 + int(19);
    *_S2180 = *_S2180 + make_float3 (pSH20_9) * _S2110;
    float3  * _S2181 = v_coeffs_28 + int(20);
    *_S2181 = *_S2181 + make_float3 (pSH21_6) * _S2110;
    float3  * _S2182 = v_coeffs_28 + int(21);
    *_S2182 = *_S2182 + make_float3 (pSH22_6) * _S2110;
    float3  * _S2183 = v_coeffs_28 + int(22);
    *_S2183 = *_S2183 + make_float3 (pSH23_6) * _S2110;
    float3  * _S2184 = v_coeffs_28 + int(23);
    *_S2184 = *_S2184 + make_float3 (pSH24_6) * _S2110;
    float fTmp0D_z_4 = -14.04997730255126953f * z2_19 + 2.00713968276977539f;
    float fTmp1C_z_4 = 6.62322282791137695f * z_37;
    float pSH20_z_2 = 1.9843134880065918f * (pSH12_17 + z_37 * pSH12_z_8) + -1.00623059272766113f * pSH6_z_12;
    float pSH21_z_2 = fTmp0D_z_4 * x_40;
    float pSH19_z_2 = fTmp0D_z_4 * y_37;
    float pSH22_x_4 = fTmp1C_9 * _S2069;
    float pSH22_y_2 = fTmp1C_9 * fC1_y_10;
    float pSH22_z_2 = fTmp1C_z_4 * fC1_19;
    float pSH18_x_2 = fTmp1C_9 * fS1_x_10;
    float pSH18_z_2 = fTmp1C_z_4 * fS1_19;
    float pSH23_x_2 = fTmp2B_9 * fC2_x_4;
    float pSH23_y_2 = fTmp2B_9 * fC2_y_4;
    float pSH23_z_2 = -1.77013075351715088f * fC2_9;
    float pSH17_x_2 = fTmp2B_9 * fS2_x_4;
    float pSH17_y_2 = fTmp2B_9 * fS2_y_4;
    float pSH17_z_2 = -1.77013075351715088f * fS2_9;
    float pSH24_x_2 = 0.62583571672439575f * (fC2_9 + x_40 * fC2_x_4 - y_37 * fS2_x_4);
    float pSH24_y_2 = 0.62583571672439575f * (x_40 * fC2_y_4 - fS2_9 - y_37 * fS2_y_4);
    float pSH16_x_2 = 0.62583571672439575f * (fS2_9 + y_37 * fC2_x_4 + x_40 * fS2_x_4);
    float pSH16_y_2 = 0.62583571672439575f * (x_40 * fS2_y_4 + fC2_9 + y_37 * fC2_y_4);
    float3  _S2185 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(15), bounds_stride_14, pair_pitch_14);
    float3  _S2186 = make_float3 (pSH16_x_2) * _S2185;
    float3  _S2187 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(23), bounds_stride_14, pair_pitch_14);
    float3  _S2188 = _S2186 + make_float3 (pSH24_x_2) * _S2187;
    float3  _S2189 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(16), bounds_stride_14, pair_pitch_14);
    float3  _S2190 = _S2188 + make_float3 (pSH17_x_2) * _S2189;
    float3  _S2191 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(22), bounds_stride_14, pair_pitch_14);
    float3  _S2192 = _S2190 + make_float3 (pSH23_x_2) * _S2191;
    float3  _S2193 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(17), bounds_stride_14, pair_pitch_14);
    float3  _S2194 = _S2192 + make_float3 (pSH18_x_2) * _S2193;
    float3  _S2195 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(21), bounds_stride_14, pair_pitch_14);
    float3  _S2196 = _S2194 + make_float3 (pSH22_x_4) * _S2195;
    float3  _S2197 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(20), bounds_stride_14, pair_pitch_14);
    float v_x_32 = v_x_31 + dot_0(_S2110, _S2196 + make_float3 (fTmp0D_9) * _S2197);
    float3  _S2198 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(15), bounds_stride_14, pair_pitch_14);
    float3  _S2199 = make_float3 (pSH16_y_2) * _S2198;
    float3  _S2200 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(23), bounds_stride_14, pair_pitch_14);
    float3  _S2201 = _S2199 + make_float3 (pSH24_y_2) * _S2200;
    float3  _S2202 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(16), bounds_stride_14, pair_pitch_14);
    float3  _S2203 = _S2201 + make_float3 (pSH17_y_2) * _S2202;
    float3  _S2204 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(22), bounds_stride_14, pair_pitch_14);
    float3  _S2205 = _S2203 + make_float3 (pSH23_y_2) * _S2204;
    float3  _S2206 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(17), bounds_stride_14, pair_pitch_14);
    float3  _S2207 = _S2205 + make_float3 (pSH22_x_4) * _S2206;
    float3  _S2208 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(21), bounds_stride_14, pair_pitch_14);
    float3  _S2209 = _S2207 + make_float3 (pSH22_y_2) * _S2208;
    float3  _S2210 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(18), bounds_stride_14, pair_pitch_14);
    float v_y_32 = v_y_31 + dot_0(_S2110, _S2209 + make_float3 (fTmp0D_9) * _S2210);
    float3  _S2211 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(19), bounds_stride_14, pair_pitch_14);
    float3  _S2212 = make_float3 (pSH20_z_2) * _S2211;
    float3  _S2213 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(20), bounds_stride_14, pair_pitch_14);
    float3  _S2214 = _S2212 + make_float3 (pSH21_z_2) * _S2213;
    float3  _S2215 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(18), bounds_stride_14, pair_pitch_14);
    float3  _S2216 = _S2214 + make_float3 (pSH19_z_2) * _S2215;
    float3  _S2217 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(21), bounds_stride_14, pair_pitch_14);
    float3  _S2218 = _S2216 + make_float3 (pSH22_z_2) * _S2217;
    float3  _S2219 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(17), bounds_stride_14, pair_pitch_14);
    float3  _S2220 = _S2218 + make_float3 (pSH18_z_2) * _S2219;
    float3  _S2221 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(22), bounds_stride_14, pair_pitch_14);
    float3  _S2222 = _S2220 + make_float3 (pSH23_z_2) * _S2221;
    float3  _S2223 = _sh_load_q8_0(packed_14, bounds_14, base_14, int(16), bounds_stride_14, pair_pitch_14);
    float3  dir_n_22 = make_float3 (x_40, y_37, z_37);
    float3  v_dir_n_38 = make_float3 (v_x_32, v_y_32, v_z_27 + dot_0(_S2110, _S2222 + make_float3 (pSH17_z_2) * _S2223));
    float3  _S2224 = (v_dir_n_38 - make_float3 (dot_0(v_dir_n_38, dir_n_22)) * dir_n_22) * make_float3 (inv_norm_38);
    Matrix<float, 3, 3>  _S2225 = makeMatrix<float, 3, 3> (0.0f);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S2226;
    (&_S2226)->primal_0 = _S2058;
    (&_S2226)->differential_0 = _S2225;
    float3  _S2227 = make_float3 (0.0f);
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S2228;
    (&_S2228)->primal_0 = t_43;
    (&_S2228)->differential_0 = _S2227;
    s_bwd_prop_mul_0(&_S2226, &_S2228, _S2224);
    Matrix<float, 3, 3>  _S2229 = transpose_0(_S2226.differential_0);
    *v_mean_28 = *v_mean_28 + _S2224;
    *v_R_28 = *v_R_28 + _S2229;
    *v_t_28 = *v_t_28 + _S2228.differential_0;
    return;
}

inline __device__ void sh4_to_color_q8_vjp_atomic(float3  mean_44, Matrix<float, 3, 3>  R_44, float3  t_44, float3  coeff_dc_49, uchar * packed_15, float2  * bounds_15, longlong base_15, longlong bounds_stride_15, longlong pair_pitch_15, float3  v_colors_30, float3  * v_coeff_dc_29, float3  * v_coeffs_29, float3  * v_mean_29, Matrix<float, 3, 3>  * v_R_29, float3  * v_t_29)
{
    Matrix<float, 3, 3>  _S2230 = transpose_0(R_44);
    float3  _S2231 = mean_44 + mul_0(_S2230, t_44);
    float3  colors_45 = make_float3 (0.282094806432724f) * coeff_dc_49;
    float _S2232 = _S2231.x;
    float _S2233 = _S2231.y;
    float _S2234 = _S2231.z;
    float inv_norm_39 = (F32_rsqrt((_S2232 * _S2232 + _S2233 * _S2233 + _S2234 * _S2234)));
    float x_41 = _S2232 * inv_norm_39;
    float y_38 = _S2233 * inv_norm_39;
    float z_38 = _S2234 * inv_norm_39;
    float _S2235 = - y_38;
    float3  _S2236 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(0), bounds_stride_15, pair_pitch_15);
    float3  _S2237 = make_float3 (_S2235) * _S2236;
    float3  _S2238 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(1), bounds_stride_15, pair_pitch_15);
    float3  _S2239 = _S2237 + make_float3 (z_38) * _S2238;
    float3  _S2240 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(2), bounds_stride_15, pair_pitch_15);
    float3  colors_46 = colors_45 + make_float3 (0.48860251903533936f) * (_S2239 - make_float3 (x_41) * _S2240);
    float z2_20 = z_38 * z_38;
    float fTmp0B_30 = -1.09254848957061768f * z_38;
    float fC1_20 = x_41 * x_41 - y_38 * y_38;
    float _S2241 = 2.0f * x_41;
    float fS1_20 = _S2241 * y_38;
    float pSH6_26 = 0.94617468118667603f * z2_20 - 0.31539157032966614f;
    float pSH7_23 = fTmp0B_30 * x_41;
    float pSH5_23 = fTmp0B_30 * y_38;
    float pSH8_23 = 0.54627424478530884f * fC1_20;
    float pSH4_23 = 0.54627424478530884f * fS1_20;
    float3  _S2242 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(3), bounds_stride_15, pair_pitch_15);
    float3  _S2243 = make_float3 (pSH4_23) * _S2242;
    float3  _S2244 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(4), bounds_stride_15, pair_pitch_15);
    float3  _S2245 = _S2243 + make_float3 (pSH5_23) * _S2244;
    float3  _S2246 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(5), bounds_stride_15, pair_pitch_15);
    float3  _S2247 = _S2245 + make_float3 (pSH6_26) * _S2246;
    float3  _S2248 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(6), bounds_stride_15, pair_pitch_15);
    float3  _S2249 = _S2247 + make_float3 (pSH7_23) * _S2248;
    float3  _S2250 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(7), bounds_stride_15, pair_pitch_15);
    float3  colors_47 = colors_46 + (_S2249 + make_float3 (pSH8_23) * _S2250);
    float fTmp0C_20 = -2.28522896766662598f * z2_20 + 0.4570457935333252f;
    float fTmp1B_20 = 1.44530570507049561f * z_38;
    float fC2_10 = x_41 * fC1_20 - y_38 * fS1_20;
    float fS2_10 = x_41 * fS1_20 + y_38 * fC1_20;
    float pSH12_18 = z_38 * (1.86588168144226074f * z2_20 - 1.11952900886535645f);
    float pSH13_15 = fTmp0C_20 * x_41;
    float pSH11_15 = fTmp0C_20 * y_38;
    float pSH14_15 = fTmp1B_20 * fC1_20;
    float pSH10_15 = fTmp1B_20 * fS1_20;
    float pSH15_15 = -0.59004360437393188f * fC2_10;
    float pSH9_15 = -0.59004360437393188f * fS2_10;
    float3  _S2251 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(8), bounds_stride_15, pair_pitch_15);
    float3  _S2252 = make_float3 (pSH9_15) * _S2251;
    float3  _S2253 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(9), bounds_stride_15, pair_pitch_15);
    float3  _S2254 = _S2252 + make_float3 (pSH10_15) * _S2253;
    float3  _S2255 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(10), bounds_stride_15, pair_pitch_15);
    float3  _S2256 = _S2254 + make_float3 (pSH11_15) * _S2255;
    float3  _S2257 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(11), bounds_stride_15, pair_pitch_15);
    float3  _S2258 = _S2256 + make_float3 (pSH12_18) * _S2257;
    float3  _S2259 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(12), bounds_stride_15, pair_pitch_15);
    float3  _S2260 = _S2258 + make_float3 (pSH13_15) * _S2259;
    float3  _S2261 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(13), bounds_stride_15, pair_pitch_15);
    float3  _S2262 = _S2260 + make_float3 (pSH14_15) * _S2261;
    float3  _S2263 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(14), bounds_stride_15, pair_pitch_15);
    float3  colors_48 = colors_47 + (_S2262 + make_float3 (pSH15_15) * _S2263);
    float fTmp0D_10 = z_38 * (-4.68332576751708984f * z2_20 + 2.00713968276977539f);
    float fTmp1C_10 = 3.31161141395568848f * z2_20 - 0.47308734059333801f;
    float fTmp2B_10 = -1.77013075351715088f * z_38;
    float _S2264 = 1.9843134880065918f * z_38 * pSH12_18;
    float pSH20_10 = _S2264 - 1.00623059272766113f * pSH6_26;
    float pSH21_7 = fTmp0D_10 * x_41;
    float pSH19_7 = fTmp0D_10 * y_38;
    float pSH22_7 = fTmp1C_10 * fC1_20;
    float pSH18_7 = fTmp1C_10 * fS1_20;
    float pSH23_7 = fTmp2B_10 * fC2_10;
    float pSH17_7 = fTmp2B_10 * fS2_10;
    float pSH24_7 = 0.62583571672439575f * (x_41 * fC2_10 - y_38 * fS2_10);
    float pSH16_7 = 0.62583571672439575f * (x_41 * fS2_10 + y_38 * fC2_10);
    float3  _S2265 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(15), bounds_stride_15, pair_pitch_15);
    float3  _S2266 = make_float3 (pSH16_7) * _S2265;
    float3  _S2267 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(16), bounds_stride_15, pair_pitch_15);
    float3  _S2268 = _S2266 + make_float3 (pSH17_7) * _S2267;
    float3  _S2269 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(17), bounds_stride_15, pair_pitch_15);
    float3  _S2270 = _S2268 + make_float3 (pSH18_7) * _S2269;
    float3  _S2271 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(18), bounds_stride_15, pair_pitch_15);
    float3  _S2272 = _S2270 + make_float3 (pSH19_7) * _S2271;
    float3  _S2273 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(19), bounds_stride_15, pair_pitch_15);
    float3  _S2274 = _S2272 + make_float3 (pSH20_10) * _S2273;
    float3  _S2275 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(20), bounds_stride_15, pair_pitch_15);
    float3  _S2276 = _S2274 + make_float3 (pSH21_7) * _S2275;
    float3  _S2277 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(21), bounds_stride_15, pair_pitch_15);
    float3  _S2278 = _S2276 + make_float3 (pSH22_7) * _S2277;
    float3  _S2279 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(22), bounds_stride_15, pair_pitch_15);
    float3  _S2280 = _S2278 + make_float3 (pSH23_7) * _S2279;
    float3  _S2281 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(23), bounds_stride_15, pair_pitch_15);
    float3  colors_49 = colors_48 + (_S2280 + make_float3 (pSH24_7) * _S2281);
    float3  _S2282 = v_colors_30 * make_float3 (float((colors_49.x) >= -0.5f), float((colors_49.y) >= -0.5f), float((colors_49.z) >= -0.5f));
    *v_coeff_dc_29 = *v_coeff_dc_29 + make_float3 (0.282094806432724f) * _S2282;
    float3  temp_226 = make_float3 (-0.48860251903533936f * y_38) * _S2282;
    float _S2283 = dot_0(temp_226, temp_226);
    bool _S2284;
    if((F32_isfinite((_S2283))))
    {
        _S2284 = _S2283 != 0.0f;
    }
    else
    {
        _S2284 = false;
    }
    if(_S2284)
    {
        float3  * _S2285 = v_coeffs_29 + int(0);
        float _S2286 = atomicAdd(&(_S2285->x), temp_226.x);
        float _S2287 = atomicAdd(&(_S2285->y), temp_226.y);
        float _S2288 = atomicAdd(&(_S2285->z), temp_226.z);
    }
    float3  temp_227 = make_float3 (0.48860251903533936f * z_38) * _S2282;
    float _S2289 = dot_0(temp_227, temp_227);
    if((F32_isfinite((_S2289))))
    {
        _S2284 = _S2289 != 0.0f;
    }
    else
    {
        _S2284 = false;
    }
    if(_S2284)
    {
        float3  * _S2290 = v_coeffs_29 + int(1);
        float _S2291 = atomicAdd(&(_S2290->x), temp_227.x);
        float _S2292 = atomicAdd(&(_S2290->y), temp_227.y);
        float _S2293 = atomicAdd(&(_S2290->z), temp_227.z);
    }
    float3  temp_228 = make_float3 (-0.48860251903533936f * x_41) * _S2282;
    float _S2294 = dot_0(temp_228, temp_228);
    if((F32_isfinite((_S2294))))
    {
        _S2284 = _S2294 != 0.0f;
    }
    else
    {
        _S2284 = false;
    }
    if(_S2284)
    {
        float3  * _S2295 = v_coeffs_29 + int(2);
        float _S2296 = atomicAdd(&(_S2295->x), temp_228.x);
        float _S2297 = atomicAdd(&(_S2295->y), temp_228.y);
        float _S2298 = atomicAdd(&(_S2295->z), temp_228.z);
    }
    float3  _S2299 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(2), bounds_stride_15, pair_pitch_15);
    float _S2300 = -0.48860251903533936f * dot_0(_S2299, _S2282);
    float3  _S2301 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(0), bounds_stride_15, pair_pitch_15);
    float _S2302 = -0.48860251903533936f * dot_0(_S2301, _S2282);
    float3  _S2303 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(1), bounds_stride_15, pair_pitch_15);
    float _S2304 = 0.48860251903533936f * dot_0(_S2303, _S2282);
    float3  temp_229 = make_float3 (pSH4_23) * _S2282;
    float _S2305 = dot_0(temp_229, temp_229);
    if((F32_isfinite((_S2305))))
    {
        _S2284 = _S2305 != 0.0f;
    }
    else
    {
        _S2284 = false;
    }
    if(_S2284)
    {
        float3  * _S2306 = v_coeffs_29 + int(3);
        float _S2307 = atomicAdd(&(_S2306->x), temp_229.x);
        float _S2308 = atomicAdd(&(_S2306->y), temp_229.y);
        float _S2309 = atomicAdd(&(_S2306->z), temp_229.z);
    }
    float3  temp_230 = make_float3 (pSH5_23) * _S2282;
    float _S2310 = dot_0(temp_230, temp_230);
    if((F32_isfinite((_S2310))))
    {
        _S2284 = _S2310 != 0.0f;
    }
    else
    {
        _S2284 = false;
    }
    if(_S2284)
    {
        float3  * _S2311 = v_coeffs_29 + int(4);
        float _S2312 = atomicAdd(&(_S2311->x), temp_230.x);
        float _S2313 = atomicAdd(&(_S2311->y), temp_230.y);
        float _S2314 = atomicAdd(&(_S2311->z), temp_230.z);
    }
    float3  temp_231 = make_float3 (pSH6_26) * _S2282;
    float _S2315 = dot_0(temp_231, temp_231);
    if((F32_isfinite((_S2315))))
    {
        _S2284 = _S2315 != 0.0f;
    }
    else
    {
        _S2284 = false;
    }
    if(_S2284)
    {
        float3  * _S2316 = v_coeffs_29 + int(5);
        float _S2317 = atomicAdd(&(_S2316->x), temp_231.x);
        float _S2318 = atomicAdd(&(_S2316->y), temp_231.y);
        float _S2319 = atomicAdd(&(_S2316->z), temp_231.z);
    }
    float3  temp_232 = make_float3 (pSH7_23) * _S2282;
    float _S2320 = dot_0(temp_232, temp_232);
    if((F32_isfinite((_S2320))))
    {
        _S2284 = _S2320 != 0.0f;
    }
    else
    {
        _S2284 = false;
    }
    if(_S2284)
    {
        float3  * _S2321 = v_coeffs_29 + int(6);
        float _S2322 = atomicAdd(&(_S2321->x), temp_232.x);
        float _S2323 = atomicAdd(&(_S2321->y), temp_232.y);
        float _S2324 = atomicAdd(&(_S2321->z), temp_232.z);
    }
    float3  temp_233 = make_float3 (pSH8_23) * _S2282;
    float _S2325 = dot_0(temp_233, temp_233);
    if((F32_isfinite((_S2325))))
    {
        _S2284 = _S2325 != 0.0f;
    }
    else
    {
        _S2284 = false;
    }
    if(_S2284)
    {
        float3  * _S2326 = v_coeffs_29 + int(7);
        float _S2327 = atomicAdd(&(_S2326->x), temp_233.x);
        float _S2328 = atomicAdd(&(_S2326->y), temp_233.y);
        float _S2329 = atomicAdd(&(_S2326->z), temp_233.z);
    }
    float fC1_y_11 = -2.0f * y_38;
    float fS1_x_11 = 2.0f * y_38;
    float pSH6_z_13 = 1.89234936237335205f * z_38;
    float pSH7_z_11 = -1.09254848957061768f * x_41;
    float pSH5_z_11 = -1.09254848957061768f * y_38;
    float pSH8_x_17 = 0.54627424478530884f * _S2241;
    float pSH8_y_11 = 0.54627424478530884f * fC1_y_11;
    float pSH4_x_11 = 0.54627424478530884f * fS1_x_11;
    float3  _S2330 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(3), bounds_stride_15, pair_pitch_15);
    float3  _S2331 = make_float3 (pSH4_x_11) * _S2330;
    float3  _S2332 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(7), bounds_stride_15, pair_pitch_15);
    float3  _S2333 = _S2331 + make_float3 (pSH8_x_17) * _S2332;
    float3  _S2334 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(6), bounds_stride_15, pair_pitch_15);
    float v_x_33 = _S2300 + dot_0(_S2282, _S2333 + make_float3 (fTmp0B_30) * _S2334);
    float3  _S2335 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(3), bounds_stride_15, pair_pitch_15);
    float3  _S2336 = make_float3 (pSH8_x_17) * _S2335;
    float3  _S2337 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(7), bounds_stride_15, pair_pitch_15);
    float3  _S2338 = _S2336 + make_float3 (pSH8_y_11) * _S2337;
    float3  _S2339 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(4), bounds_stride_15, pair_pitch_15);
    float v_y_33 = _S2302 + dot_0(_S2282, _S2338 + make_float3 (fTmp0B_30) * _S2339);
    float3  _S2340 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(5), bounds_stride_15, pair_pitch_15);
    float3  _S2341 = make_float3 (pSH6_z_13) * _S2340;
    float3  _S2342 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(6), bounds_stride_15, pair_pitch_15);
    float3  _S2343 = _S2341 + make_float3 (pSH7_z_11) * _S2342;
    float3  _S2344 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(4), bounds_stride_15, pair_pitch_15);
    float v_z_28 = _S2304 + dot_0(_S2282, _S2343 + make_float3 (pSH5_z_11) * _S2344);
    float3  temp_234 = make_float3 (pSH9_15) * _S2282;
    float _S2345 = dot_0(temp_234, temp_234);
    if((F32_isfinite((_S2345))))
    {
        _S2284 = _S2345 != 0.0f;
    }
    else
    {
        _S2284 = false;
    }
    if(_S2284)
    {
        float3  * _S2346 = v_coeffs_29 + int(8);
        float _S2347 = atomicAdd(&(_S2346->x), temp_234.x);
        float _S2348 = atomicAdd(&(_S2346->y), temp_234.y);
        float _S2349 = atomicAdd(&(_S2346->z), temp_234.z);
    }
    float3  temp_235 = make_float3 (pSH10_15) * _S2282;
    float _S2350 = dot_0(temp_235, temp_235);
    if((F32_isfinite((_S2350))))
    {
        _S2284 = _S2350 != 0.0f;
    }
    else
    {
        _S2284 = false;
    }
    if(_S2284)
    {
        float3  * _S2351 = v_coeffs_29 + int(9);
        float _S2352 = atomicAdd(&(_S2351->x), temp_235.x);
        float _S2353 = atomicAdd(&(_S2351->y), temp_235.y);
        float _S2354 = atomicAdd(&(_S2351->z), temp_235.z);
    }
    float3  temp_236 = make_float3 (pSH11_15) * _S2282;
    float _S2355 = dot_0(temp_236, temp_236);
    if((F32_isfinite((_S2355))))
    {
        _S2284 = _S2355 != 0.0f;
    }
    else
    {
        _S2284 = false;
    }
    if(_S2284)
    {
        float3  * _S2356 = v_coeffs_29 + int(10);
        float _S2357 = atomicAdd(&(_S2356->x), temp_236.x);
        float _S2358 = atomicAdd(&(_S2356->y), temp_236.y);
        float _S2359 = atomicAdd(&(_S2356->z), temp_236.z);
    }
    float3  temp_237 = make_float3 (pSH12_18) * _S2282;
    float _S2360 = dot_0(temp_237, temp_237);
    if((F32_isfinite((_S2360))))
    {
        _S2284 = _S2360 != 0.0f;
    }
    else
    {
        _S2284 = false;
    }
    if(_S2284)
    {
        float3  * _S2361 = v_coeffs_29 + int(11);
        float _S2362 = atomicAdd(&(_S2361->x), temp_237.x);
        float _S2363 = atomicAdd(&(_S2361->y), temp_237.y);
        float _S2364 = atomicAdd(&(_S2361->z), temp_237.z);
    }
    float3  temp_238 = make_float3 (pSH13_15) * _S2282;
    float _S2365 = dot_0(temp_238, temp_238);
    if((F32_isfinite((_S2365))))
    {
        _S2284 = _S2365 != 0.0f;
    }
    else
    {
        _S2284 = false;
    }
    if(_S2284)
    {
        float3  * _S2366 = v_coeffs_29 + int(12);
        float _S2367 = atomicAdd(&(_S2366->x), temp_238.x);
        float _S2368 = atomicAdd(&(_S2366->y), temp_238.y);
        float _S2369 = atomicAdd(&(_S2366->z), temp_238.z);
    }
    float3  temp_239 = make_float3 (pSH14_15) * _S2282;
    float _S2370 = dot_0(temp_239, temp_239);
    if((F32_isfinite((_S2370))))
    {
        _S2284 = _S2370 != 0.0f;
    }
    else
    {
        _S2284 = false;
    }
    if(_S2284)
    {
        float3  * _S2371 = v_coeffs_29 + int(13);
        float _S2372 = atomicAdd(&(_S2371->x), temp_239.x);
        float _S2373 = atomicAdd(&(_S2371->y), temp_239.y);
        float _S2374 = atomicAdd(&(_S2371->z), temp_239.z);
    }
    float3  temp_240 = make_float3 (pSH15_15) * _S2282;
    float _S2375 = dot_0(temp_240, temp_240);
    if((F32_isfinite((_S2375))))
    {
        _S2284 = _S2375 != 0.0f;
    }
    else
    {
        _S2284 = false;
    }
    if(_S2284)
    {
        float3  * _S2376 = v_coeffs_29 + int(14);
        float _S2377 = atomicAdd(&(_S2376->x), temp_240.x);
        float _S2378 = atomicAdd(&(_S2376->y), temp_240.y);
        float _S2379 = atomicAdd(&(_S2376->z), temp_240.z);
    }
    float fTmp0C_z_11 = -4.57045793533325195f * z_38;
    float _S2380 = x_41 * _S2241;
    float fC2_x_5 = fC1_20 + _S2380 - y_38 * fS1_x_11;
    float _S2381 = y_38 * _S2241;
    float fC2_y_5 = x_41 * fC1_y_11 - fS1_20 - _S2381;
    float fS2_x_5 = fS1_20 + x_41 * fS1_x_11 + _S2381;
    float fS2_y_5 = _S2380 + fC1_20 + y_38 * fC1_y_11;
    float pSH12_z_9 = 5.59764480590820312f * z2_20 - 1.11952900886535645f;
    float pSH13_z_7 = fTmp0C_z_11 * x_41;
    float pSH11_z_7 = fTmp0C_z_11 * y_38;
    float pSH14_x_11 = fTmp1B_20 * _S2241;
    float pSH14_y_7 = fTmp1B_20 * fC1_y_11;
    float pSH14_z_7 = 1.44530570507049561f * fC1_20;
    float pSH10_x_7 = fTmp1B_20 * fS1_x_11;
    float pSH10_z_7 = 1.44530570507049561f * fS1_20;
    float pSH15_x_7 = -0.59004360437393188f * fC2_x_5;
    float pSH15_y_7 = -0.59004360437393188f * fC2_y_5;
    float pSH9_x_7 = -0.59004360437393188f * fS2_x_5;
    float pSH9_y_7 = -0.59004360437393188f * fS2_y_5;
    float3  _S2382 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(8), bounds_stride_15, pair_pitch_15);
    float3  _S2383 = make_float3 (pSH9_x_7) * _S2382;
    float3  _S2384 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(14), bounds_stride_15, pair_pitch_15);
    float3  _S2385 = _S2383 + make_float3 (pSH15_x_7) * _S2384;
    float3  _S2386 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(9), bounds_stride_15, pair_pitch_15);
    float3  _S2387 = _S2385 + make_float3 (pSH10_x_7) * _S2386;
    float3  _S2388 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(13), bounds_stride_15, pair_pitch_15);
    float3  _S2389 = _S2387 + make_float3 (pSH14_x_11) * _S2388;
    float3  _S2390 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(12), bounds_stride_15, pair_pitch_15);
    float v_x_34 = v_x_33 + dot_0(_S2282, _S2389 + make_float3 (fTmp0C_20) * _S2390);
    float3  _S2391 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(8), bounds_stride_15, pair_pitch_15);
    float3  _S2392 = make_float3 (pSH9_y_7) * _S2391;
    float3  _S2393 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(14), bounds_stride_15, pair_pitch_15);
    float3  _S2394 = _S2392 + make_float3 (pSH15_y_7) * _S2393;
    float3  _S2395 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(9), bounds_stride_15, pair_pitch_15);
    float3  _S2396 = _S2394 + make_float3 (pSH14_x_11) * _S2395;
    float3  _S2397 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(13), bounds_stride_15, pair_pitch_15);
    float3  _S2398 = _S2396 + make_float3 (pSH14_y_7) * _S2397;
    float3  _S2399 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(10), bounds_stride_15, pair_pitch_15);
    float v_y_34 = v_y_33 + dot_0(_S2282, _S2398 + make_float3 (fTmp0C_20) * _S2399);
    float3  _S2400 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(11), bounds_stride_15, pair_pitch_15);
    float3  _S2401 = make_float3 (pSH12_z_9) * _S2400;
    float3  _S2402 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(12), bounds_stride_15, pair_pitch_15);
    float3  _S2403 = _S2401 + make_float3 (pSH13_z_7) * _S2402;
    float3  _S2404 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(10), bounds_stride_15, pair_pitch_15);
    float3  _S2405 = _S2403 + make_float3 (pSH11_z_7) * _S2404;
    float3  _S2406 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(13), bounds_stride_15, pair_pitch_15);
    float3  _S2407 = _S2405 + make_float3 (pSH14_z_7) * _S2406;
    float3  _S2408 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(9), bounds_stride_15, pair_pitch_15);
    float v_z_29 = v_z_28 + dot_0(_S2282, _S2407 + make_float3 (pSH10_z_7) * _S2408);
    float pSH20_11 = _S2264 + -1.00623059272766113f * pSH6_26;
    float3  temp_241 = make_float3 (pSH16_7) * _S2282;
    float _S2409 = dot_0(temp_241, temp_241);
    if((F32_isfinite((_S2409))))
    {
        _S2284 = _S2409 != 0.0f;
    }
    else
    {
        _S2284 = false;
    }
    if(_S2284)
    {
        float3  * _S2410 = v_coeffs_29 + int(15);
        float _S2411 = atomicAdd(&(_S2410->x), temp_241.x);
        float _S2412 = atomicAdd(&(_S2410->y), temp_241.y);
        float _S2413 = atomicAdd(&(_S2410->z), temp_241.z);
    }
    float3  temp_242 = make_float3 (pSH17_7) * _S2282;
    float _S2414 = dot_0(temp_242, temp_242);
    if((F32_isfinite((_S2414))))
    {
        _S2284 = _S2414 != 0.0f;
    }
    else
    {
        _S2284 = false;
    }
    if(_S2284)
    {
        float3  * _S2415 = v_coeffs_29 + int(16);
        float _S2416 = atomicAdd(&(_S2415->x), temp_242.x);
        float _S2417 = atomicAdd(&(_S2415->y), temp_242.y);
        float _S2418 = atomicAdd(&(_S2415->z), temp_242.z);
    }
    float3  temp_243 = make_float3 (pSH18_7) * _S2282;
    float _S2419 = dot_0(temp_243, temp_243);
    if((F32_isfinite((_S2419))))
    {
        _S2284 = _S2419 != 0.0f;
    }
    else
    {
        _S2284 = false;
    }
    if(_S2284)
    {
        float3  * _S2420 = v_coeffs_29 + int(17);
        float _S2421 = atomicAdd(&(_S2420->x), temp_243.x);
        float _S2422 = atomicAdd(&(_S2420->y), temp_243.y);
        float _S2423 = atomicAdd(&(_S2420->z), temp_243.z);
    }
    float3  temp_244 = make_float3 (pSH19_7) * _S2282;
    float _S2424 = dot_0(temp_244, temp_244);
    if((F32_isfinite((_S2424))))
    {
        _S2284 = _S2424 != 0.0f;
    }
    else
    {
        _S2284 = false;
    }
    if(_S2284)
    {
        float3  * _S2425 = v_coeffs_29 + int(18);
        float _S2426 = atomicAdd(&(_S2425->x), temp_244.x);
        float _S2427 = atomicAdd(&(_S2425->y), temp_244.y);
        float _S2428 = atomicAdd(&(_S2425->z), temp_244.z);
    }
    float3  temp_245 = make_float3 (pSH20_11) * _S2282;
    float _S2429 = dot_0(temp_245, temp_245);
    if((F32_isfinite((_S2429))))
    {
        _S2284 = _S2429 != 0.0f;
    }
    else
    {
        _S2284 = false;
    }
    if(_S2284)
    {
        float3  * _S2430 = v_coeffs_29 + int(19);
        float _S2431 = atomicAdd(&(_S2430->x), temp_245.x);
        float _S2432 = atomicAdd(&(_S2430->y), temp_245.y);
        float _S2433 = atomicAdd(&(_S2430->z), temp_245.z);
    }
    float3  temp_246 = make_float3 (pSH21_7) * _S2282;
    float _S2434 = dot_0(temp_246, temp_246);
    if((F32_isfinite((_S2434))))
    {
        _S2284 = _S2434 != 0.0f;
    }
    else
    {
        _S2284 = false;
    }
    if(_S2284)
    {
        float3  * _S2435 = v_coeffs_29 + int(20);
        float _S2436 = atomicAdd(&(_S2435->x), temp_246.x);
        float _S2437 = atomicAdd(&(_S2435->y), temp_246.y);
        float _S2438 = atomicAdd(&(_S2435->z), temp_246.z);
    }
    float3  temp_247 = make_float3 (pSH22_7) * _S2282;
    float _S2439 = dot_0(temp_247, temp_247);
    if((F32_isfinite((_S2439))))
    {
        _S2284 = _S2439 != 0.0f;
    }
    else
    {
        _S2284 = false;
    }
    if(_S2284)
    {
        float3  * _S2440 = v_coeffs_29 + int(21);
        float _S2441 = atomicAdd(&(_S2440->x), temp_247.x);
        float _S2442 = atomicAdd(&(_S2440->y), temp_247.y);
        float _S2443 = atomicAdd(&(_S2440->z), temp_247.z);
    }
    float3  temp_248 = make_float3 (pSH23_7) * _S2282;
    float _S2444 = dot_0(temp_248, temp_248);
    if((F32_isfinite((_S2444))))
    {
        _S2284 = _S2444 != 0.0f;
    }
    else
    {
        _S2284 = false;
    }
    if(_S2284)
    {
        float3  * _S2445 = v_coeffs_29 + int(22);
        float _S2446 = atomicAdd(&(_S2445->x), temp_248.x);
        float _S2447 = atomicAdd(&(_S2445->y), temp_248.y);
        float _S2448 = atomicAdd(&(_S2445->z), temp_248.z);
    }
    float3  temp_249 = make_float3 (pSH24_7) * _S2282;
    float _S2449 = dot_0(temp_249, temp_249);
    if((F32_isfinite((_S2449))))
    {
        _S2284 = _S2449 != 0.0f;
    }
    else
    {
        _S2284 = false;
    }
    if(_S2284)
    {
        float3  * _S2450 = v_coeffs_29 + int(23);
        float _S2451 = atomicAdd(&(_S2450->x), temp_249.x);
        float _S2452 = atomicAdd(&(_S2450->y), temp_249.y);
        float _S2453 = atomicAdd(&(_S2450->z), temp_249.z);
    }
    float fTmp0D_z_5 = -14.04997730255126953f * z2_20 + 2.00713968276977539f;
    float fTmp1C_z_5 = 6.62322282791137695f * z_38;
    float pSH20_z_3 = 1.9843134880065918f * (pSH12_18 + z_38 * pSH12_z_9) + -1.00623059272766113f * pSH6_z_13;
    float pSH21_z_3 = fTmp0D_z_5 * x_41;
    float pSH19_z_3 = fTmp0D_z_5 * y_38;
    float pSH22_x_5 = fTmp1C_10 * _S2241;
    float pSH22_y_3 = fTmp1C_10 * fC1_y_11;
    float pSH22_z_3 = fTmp1C_z_5 * fC1_20;
    float pSH18_x_3 = fTmp1C_10 * fS1_x_11;
    float pSH18_z_3 = fTmp1C_z_5 * fS1_20;
    float pSH23_x_3 = fTmp2B_10 * fC2_x_5;
    float pSH23_y_3 = fTmp2B_10 * fC2_y_5;
    float pSH23_z_3 = -1.77013075351715088f * fC2_10;
    float pSH17_x_3 = fTmp2B_10 * fS2_x_5;
    float pSH17_y_3 = fTmp2B_10 * fS2_y_5;
    float pSH17_z_3 = -1.77013075351715088f * fS2_10;
    float pSH24_x_3 = 0.62583571672439575f * (fC2_10 + x_41 * fC2_x_5 - y_38 * fS2_x_5);
    float pSH24_y_3 = 0.62583571672439575f * (x_41 * fC2_y_5 - fS2_10 - y_38 * fS2_y_5);
    float pSH16_x_3 = 0.62583571672439575f * (fS2_10 + y_38 * fC2_x_5 + x_41 * fS2_x_5);
    float pSH16_y_3 = 0.62583571672439575f * (x_41 * fS2_y_5 + fC2_10 + y_38 * fC2_y_5);
    float3  _S2454 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(15), bounds_stride_15, pair_pitch_15);
    float3  _S2455 = make_float3 (pSH16_x_3) * _S2454;
    float3  _S2456 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(23), bounds_stride_15, pair_pitch_15);
    float3  _S2457 = _S2455 + make_float3 (pSH24_x_3) * _S2456;
    float3  _S2458 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(16), bounds_stride_15, pair_pitch_15);
    float3  _S2459 = _S2457 + make_float3 (pSH17_x_3) * _S2458;
    float3  _S2460 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(22), bounds_stride_15, pair_pitch_15);
    float3  _S2461 = _S2459 + make_float3 (pSH23_x_3) * _S2460;
    float3  _S2462 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(17), bounds_stride_15, pair_pitch_15);
    float3  _S2463 = _S2461 + make_float3 (pSH18_x_3) * _S2462;
    float3  _S2464 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(21), bounds_stride_15, pair_pitch_15);
    float3  _S2465 = _S2463 + make_float3 (pSH22_x_5) * _S2464;
    float3  _S2466 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(20), bounds_stride_15, pair_pitch_15);
    float v_x_35 = v_x_34 + dot_0(_S2282, _S2465 + make_float3 (fTmp0D_10) * _S2466);
    float3  _S2467 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(15), bounds_stride_15, pair_pitch_15);
    float3  _S2468 = make_float3 (pSH16_y_3) * _S2467;
    float3  _S2469 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(23), bounds_stride_15, pair_pitch_15);
    float3  _S2470 = _S2468 + make_float3 (pSH24_y_3) * _S2469;
    float3  _S2471 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(16), bounds_stride_15, pair_pitch_15);
    float3  _S2472 = _S2470 + make_float3 (pSH17_y_3) * _S2471;
    float3  _S2473 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(22), bounds_stride_15, pair_pitch_15);
    float3  _S2474 = _S2472 + make_float3 (pSH23_y_3) * _S2473;
    float3  _S2475 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(17), bounds_stride_15, pair_pitch_15);
    float3  _S2476 = _S2474 + make_float3 (pSH22_x_5) * _S2475;
    float3  _S2477 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(21), bounds_stride_15, pair_pitch_15);
    float3  _S2478 = _S2476 + make_float3 (pSH22_y_3) * _S2477;
    float3  _S2479 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(18), bounds_stride_15, pair_pitch_15);
    float v_y_35 = v_y_34 + dot_0(_S2282, _S2478 + make_float3 (fTmp0D_10) * _S2479);
    float3  _S2480 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(19), bounds_stride_15, pair_pitch_15);
    float3  _S2481 = make_float3 (pSH20_z_3) * _S2480;
    float3  _S2482 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(20), bounds_stride_15, pair_pitch_15);
    float3  _S2483 = _S2481 + make_float3 (pSH21_z_3) * _S2482;
    float3  _S2484 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(18), bounds_stride_15, pair_pitch_15);
    float3  _S2485 = _S2483 + make_float3 (pSH19_z_3) * _S2484;
    float3  _S2486 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(21), bounds_stride_15, pair_pitch_15);
    float3  _S2487 = _S2485 + make_float3 (pSH22_z_3) * _S2486;
    float3  _S2488 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(17), bounds_stride_15, pair_pitch_15);
    float3  _S2489 = _S2487 + make_float3 (pSH18_z_3) * _S2488;
    float3  _S2490 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(22), bounds_stride_15, pair_pitch_15);
    float3  _S2491 = _S2489 + make_float3 (pSH23_z_3) * _S2490;
    float3  _S2492 = _sh_load_q8_0(packed_15, bounds_15, base_15, int(16), bounds_stride_15, pair_pitch_15);
    float3  dir_n_23 = make_float3 (x_41, y_38, z_38);
    float3  v_dir_n_39 = make_float3 (v_x_35, v_y_35, v_z_29 + dot_0(_S2282, _S2491 + make_float3 (pSH17_z_3) * _S2492));
    float3  _S2493 = (v_dir_n_39 - make_float3 (dot_0(v_dir_n_39, dir_n_23)) * dir_n_23) * make_float3 (inv_norm_39);
    Matrix<float, 3, 3>  _S2494 = makeMatrix<float, 3, 3> (0.0f);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S2495;
    (&_S2495)->primal_0 = _S2230;
    (&_S2495)->differential_0 = _S2494;
    float3  _S2496 = make_float3 (0.0f);
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S2497;
    (&_S2497)->primal_0 = t_44;
    (&_S2497)->differential_0 = _S2496;
    s_bwd_prop_mul_0(&_S2495, &_S2497, _S2493);
    Matrix<float, 3, 3>  _S2498 = transpose_0(_S2495.differential_0);
    *v_mean_29 = *v_mean_29 + _S2493;
    *v_R_29 = *v_R_29 + _S2498;
    *v_t_29 = *v_t_29 + _S2497.differential_0;
    return;
}

inline __device__ float3  _sh_load_q16_0(ushort * packed_16, float2  * bounds_16, longlong base_16, int j_2, longlong bounds_stride_16, longlong pair_pitch_16)
{
    int _S2499 = int(3) * j_2;
    int pair_1 = int((I64_min((pair_pitch_16), (1LL))));
    longlong pitch_1 = pair_pitch_16 + longlong(int(1) - pair_1);
    longlong _S2500 = base_16 + longlong(_S2499 >> pair_1) * pitch_1 + longlong(_S2499 & pair_1);
    int _S2501 = _S2499 + int(1);
    longlong _S2502 = base_16 + longlong(_S2501 >> pair_1) * pitch_1 + longlong(_S2501 & pair_1);
    int _S2503 = _S2499 + int(2);
    longlong _S2504 = base_16 + longlong(_S2503 >> pair_1) * pitch_1 + longlong(_S2503 & pair_1);
    float2  mm0_1;
    float2  mm1_1;
    float2  mm2_2;
    if(pair_pitch_16 > 0LL)
    {
        longlong _S2505 = base_16 / bounds_stride_16;
        float2  * _S2506 = bounds_16 + int(_S2505);
        float2  mm2_3 = *_S2506;
        mm0_1 = *_S2506;
        mm1_1 = mm2_3;
        mm2_2 = mm2_3;
    }
    else
    {
        if(bounds_stride_16 == 256LL)
        {
            float2  _S2507 = *(bounds_16 + int(_S2502 >> int(8)));
            float2  _S2508 = *(bounds_16 + int(_S2504 >> int(8)));
            mm0_1 = *(bounds_16 + int(_S2500 >> int(8)));
            mm1_1 = _S2507;
            mm2_2 = _S2508;
        }
        else
        {
            longlong _S2509 = _S2500 / bounds_stride_16;
            float2  _S2510 = *(bounds_16 + int(_S2509));
            longlong _S2511 = _S2502 / bounds_stride_16;
            float2  _S2512 = *(bounds_16 + int(_S2511));
            longlong _S2513 = _S2504 / bounds_stride_16;
            float2  _S2514 = *(bounds_16 + int(_S2513));
            mm0_1 = _S2510;
            mm1_1 = _S2512;
            mm2_2 = _S2514;
        }
    }
    float _S2515 = mm0_1.x;
    float _S2516 = mm1_1.x;
    float _S2517 = mm2_2.x;
    return make_float3 (_S2515 + (mm0_1.y - _S2515) * (float(*(packed_16 + _S2500)) * 0.00001525902189314f), _S2516 + (mm1_1.y - _S2516) * (float(*(packed_16 + _S2502)) * 0.00001525902189314f), _S2517 + (mm2_2.y - _S2517) * (float(*(packed_16 + _S2504)) * 0.00001525902189314f));
}

inline __device__ float3  sh0_to_color_q16(float3  mean_45, Matrix<float, 3, 3>  R_45, float3  t_45, float3  coeff_dc_50, ushort * packed_17, float2  * bounds_17, longlong base_17, longlong bounds_stride_17, longlong pair_pitch_17)
{
    return max_0(make_float3 (0.282094806432724f) * coeff_dc_50 + make_float3 (0.5f), make_float3 (0.0f));
}

inline __device__ void sh0_to_color_q16_vjp_inplace(float3  mean_46, Matrix<float, 3, 3>  R_46, float3  t_46, float3  coeff_dc_51, ushort * packed_18, float2  * bounds_18, longlong base_18, longlong bounds_stride_18, longlong pair_pitch_18, float3  v_colors_31, float3  * v_coeff_dc_30, float3  * v_coeffs_30, float3  * v_mean_30, Matrix<float, 3, 3>  * v_R_30, float3  * v_t_30)
{
    float3  colors_50 = make_float3 (0.282094806432724f) * coeff_dc_51;
    float3  v_viewdir_22 = make_float3 (0.0f);
    *v_coeff_dc_30 = *v_coeff_dc_30 + make_float3 (0.282094806432724f) * (v_colors_31 * make_float3 (float((colors_50.x) >= -0.5f), float((colors_50.y) >= -0.5f), float((colors_50.z) >= -0.5f)));
    Matrix<float, 3, 3>  _S2518 = makeMatrix<float, 3, 3> (0.0f);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S2519;
    (&_S2519)->primal_0 = transpose_0(R_46);
    (&_S2519)->differential_0 = _S2518;
    float3  _S2520 = make_float3 (0.0f);
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S2521;
    (&_S2521)->primal_0 = t_46;
    (&_S2521)->differential_0 = _S2520;
    s_bwd_prop_mul_0(&_S2519, &_S2521, v_viewdir_22);
    *v_R_30 = *v_R_30 + transpose_0(_S2519.differential_0);
    *v_t_30 = *v_t_30 + _S2521.differential_0;
    return;
}

inline __device__ void sh0_to_color_q16_vjp_atomic(float3  mean_47, Matrix<float, 3, 3>  R_47, float3  t_47, float3  coeff_dc_52, ushort * packed_19, float2  * bounds_19, longlong base_19, longlong bounds_stride_19, longlong pair_pitch_19, float3  v_colors_32, float3  * v_coeff_dc_31, float3  * v_coeffs_31, float3  * v_mean_31, Matrix<float, 3, 3>  * v_R_31, float3  * v_t_31)
{
    float3  colors_51 = make_float3 (0.282094806432724f) * coeff_dc_52;
    float3  v_viewdir_23 = make_float3 (0.0f);
    *v_coeff_dc_31 = *v_coeff_dc_31 + make_float3 (0.282094806432724f) * (v_colors_32 * make_float3 (float((colors_51.x) >= -0.5f), float((colors_51.y) >= -0.5f), float((colors_51.z) >= -0.5f)));
    Matrix<float, 3, 3>  _S2522 = makeMatrix<float, 3, 3> (0.0f);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S2523;
    (&_S2523)->primal_0 = transpose_0(R_47);
    (&_S2523)->differential_0 = _S2522;
    float3  _S2524 = make_float3 (0.0f);
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S2525;
    (&_S2525)->primal_0 = t_47;
    (&_S2525)->differential_0 = _S2524;
    s_bwd_prop_mul_0(&_S2523, &_S2525, v_viewdir_23);
    *v_R_31 = *v_R_31 + transpose_0(_S2523.differential_0);
    *v_t_31 = *v_t_31 + _S2525.differential_0;
    return;
}

inline __device__ float3  sh1_to_color_q16(float3  mean_48, Matrix<float, 3, 3>  R_48, float3  t_48, float3  coeff_dc_53, ushort * packed_20, float2  * bounds_20, longlong base_20, longlong bounds_stride_20, longlong pair_pitch_20)
{
    float3  _S2526 = mean_48 + mul_0(transpose_0(R_48), t_48);
    float3  colors_52 = make_float3 (0.282094806432724f) * coeff_dc_53;
    float _S2527 = _S2526.x;
    float _S2528 = _S2526.y;
    float _S2529 = _S2526.z;
    float inv_norm_40 = (F32_rsqrt((_S2527 * _S2527 + _S2528 * _S2528 + _S2529 * _S2529)));
    float x_42 = _S2527 * inv_norm_40;
    float z_39 = _S2529 * inv_norm_40;
    float _S2530 = - (_S2528 * inv_norm_40);
    float3  _S2531 = _sh_load_q16_0(packed_20, bounds_20, base_20, int(0), bounds_stride_20, pair_pitch_20);
    float3  _S2532 = make_float3 (_S2530) * _S2531;
    float3  _S2533 = _sh_load_q16_0(packed_20, bounds_20, base_20, int(1), bounds_stride_20, pair_pitch_20);
    float3  _S2534 = _S2532 + make_float3 (z_39) * _S2533;
    float3  _S2535 = _sh_load_q16_0(packed_20, bounds_20, base_20, int(2), bounds_stride_20, pair_pitch_20);
    return max_0(colors_52 + make_float3 (0.48860251903533936f) * (_S2534 - make_float3 (x_42) * _S2535) + make_float3 (0.5f), make_float3 (0.0f));
}

inline __device__ void sh1_to_color_q16_vjp_inplace(float3  mean_49, Matrix<float, 3, 3>  R_49, float3  t_49, float3  coeff_dc_54, ushort * packed_21, float2  * bounds_21, longlong base_21, longlong bounds_stride_21, longlong pair_pitch_21, float3  v_colors_33, float3  * v_coeff_dc_32, float3  * v_coeffs_32, float3  * v_mean_32, Matrix<float, 3, 3>  * v_R_32, float3  * v_t_32)
{
    Matrix<float, 3, 3>  _S2536 = transpose_0(R_49);
    float3  _S2537 = mean_49 + mul_0(_S2536, t_49);
    float3  colors_53 = make_float3 (0.282094806432724f) * coeff_dc_54;
    float _S2538 = _S2537.x;
    float _S2539 = _S2537.y;
    float _S2540 = _S2537.z;
    float inv_norm_41 = (F32_rsqrt((_S2538 * _S2538 + _S2539 * _S2539 + _S2540 * _S2540)));
    float x_43 = _S2538 * inv_norm_41;
    float y_39 = _S2539 * inv_norm_41;
    float z_40 = _S2540 * inv_norm_41;
    float _S2541 = - y_39;
    float3  _S2542 = _sh_load_q16_0(packed_21, bounds_21, base_21, int(0), bounds_stride_21, pair_pitch_21);
    float3  _S2543 = make_float3 (_S2541) * _S2542;
    float3  _S2544 = _sh_load_q16_0(packed_21, bounds_21, base_21, int(1), bounds_stride_21, pair_pitch_21);
    float3  _S2545 = _S2543 + make_float3 (z_40) * _S2544;
    float3  _S2546 = _sh_load_q16_0(packed_21, bounds_21, base_21, int(2), bounds_stride_21, pair_pitch_21);
    float3  colors_54 = colors_53 + make_float3 (0.48860251903533936f) * (_S2545 - make_float3 (x_43) * _S2546);
    float3  _S2547 = v_colors_33 * make_float3 (float((colors_54.x) >= -0.5f), float((colors_54.y) >= -0.5f), float((colors_54.z) >= -0.5f));
    *v_coeff_dc_32 = *v_coeff_dc_32 + make_float3 (0.282094806432724f) * _S2547;
    float3  * _S2548 = v_coeffs_32 + int(0);
    *_S2548 = *_S2548 + make_float3 (-0.48860251903533936f * y_39) * _S2547;
    float3  * _S2549 = v_coeffs_32 + int(1);
    *_S2549 = *_S2549 + make_float3 (0.48860251903533936f * z_40) * _S2547;
    float3  * _S2550 = v_coeffs_32 + int(2);
    *_S2550 = *_S2550 + make_float3 (-0.48860251903533936f * x_43) * _S2547;
    float3  _S2551 = _sh_load_q16_0(packed_21, bounds_21, base_21, int(2), bounds_stride_21, pair_pitch_21);
    float _S2552 = -0.48860251903533936f * dot_0(_S2551, _S2547);
    float3  _S2553 = _sh_load_q16_0(packed_21, bounds_21, base_21, int(0), bounds_stride_21, pair_pitch_21);
    float _S2554 = -0.48860251903533936f * dot_0(_S2553, _S2547);
    float3  _S2555 = _sh_load_q16_0(packed_21, bounds_21, base_21, int(1), bounds_stride_21, pair_pitch_21);
    float3  dir_n_24 = make_float3 (x_43, y_39, z_40);
    float3  v_dir_n_40 = make_float3 (_S2552, _S2554, 0.48860251903533936f * dot_0(_S2555, _S2547));
    float3  _S2556 = (v_dir_n_40 - make_float3 (dot_0(v_dir_n_40, dir_n_24)) * dir_n_24) * make_float3 (inv_norm_41);
    Matrix<float, 3, 3>  _S2557 = makeMatrix<float, 3, 3> (0.0f);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S2558;
    (&_S2558)->primal_0 = _S2536;
    (&_S2558)->differential_0 = _S2557;
    float3  _S2559 = make_float3 (0.0f);
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S2560;
    (&_S2560)->primal_0 = t_49;
    (&_S2560)->differential_0 = _S2559;
    s_bwd_prop_mul_0(&_S2558, &_S2560, _S2556);
    Matrix<float, 3, 3>  _S2561 = transpose_0(_S2558.differential_0);
    *v_mean_32 = *v_mean_32 + _S2556;
    *v_R_32 = *v_R_32 + _S2561;
    *v_t_32 = *v_t_32 + _S2560.differential_0;
    return;
}

inline __device__ void sh1_to_color_q16_vjp_atomic(float3  mean_50, Matrix<float, 3, 3>  R_50, float3  t_50, float3  coeff_dc_55, ushort * packed_22, float2  * bounds_22, longlong base_22, longlong bounds_stride_22, longlong pair_pitch_22, float3  v_colors_34, float3  * v_coeff_dc_33, float3  * v_coeffs_33, float3  * v_mean_33, Matrix<float, 3, 3>  * v_R_33, float3  * v_t_33)
{
    Matrix<float, 3, 3>  _S2562 = transpose_0(R_50);
    float3  _S2563 = mean_50 + mul_0(_S2562, t_50);
    float3  colors_55 = make_float3 (0.282094806432724f) * coeff_dc_55;
    float _S2564 = _S2563.x;
    float _S2565 = _S2563.y;
    float _S2566 = _S2563.z;
    float inv_norm_42 = (F32_rsqrt((_S2564 * _S2564 + _S2565 * _S2565 + _S2566 * _S2566)));
    float x_44 = _S2564 * inv_norm_42;
    float y_40 = _S2565 * inv_norm_42;
    float z_41 = _S2566 * inv_norm_42;
    float _S2567 = - y_40;
    float3  _S2568 = _sh_load_q16_0(packed_22, bounds_22, base_22, int(0), bounds_stride_22, pair_pitch_22);
    float3  _S2569 = make_float3 (_S2567) * _S2568;
    float3  _S2570 = _sh_load_q16_0(packed_22, bounds_22, base_22, int(1), bounds_stride_22, pair_pitch_22);
    float3  _S2571 = _S2569 + make_float3 (z_41) * _S2570;
    float3  _S2572 = _sh_load_q16_0(packed_22, bounds_22, base_22, int(2), bounds_stride_22, pair_pitch_22);
    float3  colors_56 = colors_55 + make_float3 (0.48860251903533936f) * (_S2571 - make_float3 (x_44) * _S2572);
    float3  _S2573 = v_colors_34 * make_float3 (float((colors_56.x) >= -0.5f), float((colors_56.y) >= -0.5f), float((colors_56.z) >= -0.5f));
    *v_coeff_dc_33 = *v_coeff_dc_33 + make_float3 (0.282094806432724f) * _S2573;
    float3  temp_250 = make_float3 (-0.48860251903533936f * y_40) * _S2573;
    float _S2574 = dot_0(temp_250, temp_250);
    bool _S2575;
    if((F32_isfinite((_S2574))))
    {
        _S2575 = _S2574 != 0.0f;
    }
    else
    {
        _S2575 = false;
    }
    if(_S2575)
    {
        float3  * _S2576 = v_coeffs_33 + int(0);
        float _S2577 = atomicAdd(&(_S2576->x), temp_250.x);
        float _S2578 = atomicAdd(&(_S2576->y), temp_250.y);
        float _S2579 = atomicAdd(&(_S2576->z), temp_250.z);
    }
    float3  temp_251 = make_float3 (0.48860251903533936f * z_41) * _S2573;
    float _S2580 = dot_0(temp_251, temp_251);
    if((F32_isfinite((_S2580))))
    {
        _S2575 = _S2580 != 0.0f;
    }
    else
    {
        _S2575 = false;
    }
    if(_S2575)
    {
        float3  * _S2581 = v_coeffs_33 + int(1);
        float _S2582 = atomicAdd(&(_S2581->x), temp_251.x);
        float _S2583 = atomicAdd(&(_S2581->y), temp_251.y);
        float _S2584 = atomicAdd(&(_S2581->z), temp_251.z);
    }
    float3  temp_252 = make_float3 (-0.48860251903533936f * x_44) * _S2573;
    float _S2585 = dot_0(temp_252, temp_252);
    if((F32_isfinite((_S2585))))
    {
        _S2575 = _S2585 != 0.0f;
    }
    else
    {
        _S2575 = false;
    }
    if(_S2575)
    {
        float3  * _S2586 = v_coeffs_33 + int(2);
        float _S2587 = atomicAdd(&(_S2586->x), temp_252.x);
        float _S2588 = atomicAdd(&(_S2586->y), temp_252.y);
        float _S2589 = atomicAdd(&(_S2586->z), temp_252.z);
    }
    float3  _S2590 = _sh_load_q16_0(packed_22, bounds_22, base_22, int(2), bounds_stride_22, pair_pitch_22);
    float _S2591 = -0.48860251903533936f * dot_0(_S2590, _S2573);
    float3  _S2592 = _sh_load_q16_0(packed_22, bounds_22, base_22, int(0), bounds_stride_22, pair_pitch_22);
    float _S2593 = -0.48860251903533936f * dot_0(_S2592, _S2573);
    float3  _S2594 = _sh_load_q16_0(packed_22, bounds_22, base_22, int(1), bounds_stride_22, pair_pitch_22);
    float3  dir_n_25 = make_float3 (x_44, y_40, z_41);
    float3  v_dir_n_41 = make_float3 (_S2591, _S2593, 0.48860251903533936f * dot_0(_S2594, _S2573));
    float3  _S2595 = (v_dir_n_41 - make_float3 (dot_0(v_dir_n_41, dir_n_25)) * dir_n_25) * make_float3 (inv_norm_42);
    Matrix<float, 3, 3>  _S2596 = makeMatrix<float, 3, 3> (0.0f);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S2597;
    (&_S2597)->primal_0 = _S2562;
    (&_S2597)->differential_0 = _S2596;
    float3  _S2598 = make_float3 (0.0f);
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S2599;
    (&_S2599)->primal_0 = t_50;
    (&_S2599)->differential_0 = _S2598;
    s_bwd_prop_mul_0(&_S2597, &_S2599, _S2595);
    Matrix<float, 3, 3>  _S2600 = transpose_0(_S2597.differential_0);
    *v_mean_33 = *v_mean_33 + _S2595;
    *v_R_33 = *v_R_33 + _S2600;
    *v_t_33 = *v_t_33 + _S2599.differential_0;
    return;
}

inline __device__ float3  sh2_to_color_q16(float3  mean_51, Matrix<float, 3, 3>  R_51, float3  t_51, float3  coeff_dc_56, ushort * packed_23, float2  * bounds_23, longlong base_23, longlong bounds_stride_23, longlong pair_pitch_23)
{
    float3  _S2601 = mean_51 + mul_0(transpose_0(R_51), t_51);
    float3  colors_57 = make_float3 (0.282094806432724f) * coeff_dc_56;
    float _S2602 = _S2601.x;
    float _S2603 = _S2601.y;
    float _S2604 = _S2601.z;
    float inv_norm_43 = (F32_rsqrt((_S2602 * _S2602 + _S2603 * _S2603 + _S2604 * _S2604)));
    float x_45 = _S2602 * inv_norm_43;
    float y_41 = _S2603 * inv_norm_43;
    float z_42 = _S2604 * inv_norm_43;
    float _S2605 = - y_41;
    float3  _S2606 = _sh_load_q16_0(packed_23, bounds_23, base_23, int(0), bounds_stride_23, pair_pitch_23);
    float3  _S2607 = make_float3 (_S2605) * _S2606;
    float3  _S2608 = _sh_load_q16_0(packed_23, bounds_23, base_23, int(1), bounds_stride_23, pair_pitch_23);
    float3  _S2609 = _S2607 + make_float3 (z_42) * _S2608;
    float3  _S2610 = _sh_load_q16_0(packed_23, bounds_23, base_23, int(2), bounds_stride_23, pair_pitch_23);
    float3  colors_58 = colors_57 + make_float3 (0.48860251903533936f) * (_S2609 - make_float3 (x_45) * _S2610);
    float fTmp0B_31 = -1.09254848957061768f * z_42;
    float pSH6_27 = 0.94617468118667603f * (z_42 * z_42) - 0.31539157032966614f;
    float pSH7_24 = fTmp0B_31 * x_45;
    float pSH5_24 = fTmp0B_31 * y_41;
    float pSH8_24 = 0.54627424478530884f * (x_45 * x_45 - y_41 * y_41);
    float pSH4_24 = 0.54627424478530884f * (2.0f * x_45 * y_41);
    float3  _S2611 = _sh_load_q16_0(packed_23, bounds_23, base_23, int(3), bounds_stride_23, pair_pitch_23);
    float3  _S2612 = make_float3 (pSH4_24) * _S2611;
    float3  _S2613 = _sh_load_q16_0(packed_23, bounds_23, base_23, int(4), bounds_stride_23, pair_pitch_23);
    float3  _S2614 = _S2612 + make_float3 (pSH5_24) * _S2613;
    float3  _S2615 = _sh_load_q16_0(packed_23, bounds_23, base_23, int(5), bounds_stride_23, pair_pitch_23);
    float3  _S2616 = _S2614 + make_float3 (pSH6_27) * _S2615;
    float3  _S2617 = _sh_load_q16_0(packed_23, bounds_23, base_23, int(6), bounds_stride_23, pair_pitch_23);
    float3  _S2618 = _S2616 + make_float3 (pSH7_24) * _S2617;
    float3  _S2619 = _sh_load_q16_0(packed_23, bounds_23, base_23, int(7), bounds_stride_23, pair_pitch_23);
    return max_0(colors_58 + (_S2618 + make_float3 (pSH8_24) * _S2619) + make_float3 (0.5f), make_float3 (0.0f));
}

inline __device__ void sh2_to_color_q16_vjp_inplace(float3  mean_52, Matrix<float, 3, 3>  R_52, float3  t_52, float3  coeff_dc_57, ushort * packed_24, float2  * bounds_24, longlong base_24, longlong bounds_stride_24, longlong pair_pitch_24, float3  v_colors_35, float3  * v_coeff_dc_34, float3  * v_coeffs_34, float3  * v_mean_34, Matrix<float, 3, 3>  * v_R_34, float3  * v_t_34)
{
    Matrix<float, 3, 3>  _S2620 = transpose_0(R_52);
    float3  _S2621 = mean_52 + mul_0(_S2620, t_52);
    float3  colors_59 = make_float3 (0.282094806432724f) * coeff_dc_57;
    float _S2622 = _S2621.x;
    float _S2623 = _S2621.y;
    float _S2624 = _S2621.z;
    float inv_norm_44 = (F32_rsqrt((_S2622 * _S2622 + _S2623 * _S2623 + _S2624 * _S2624)));
    float x_46 = _S2622 * inv_norm_44;
    float y_42 = _S2623 * inv_norm_44;
    float z_43 = _S2624 * inv_norm_44;
    float _S2625 = - y_42;
    float3  _S2626 = _sh_load_q16_0(packed_24, bounds_24, base_24, int(0), bounds_stride_24, pair_pitch_24);
    float3  _S2627 = make_float3 (_S2625) * _S2626;
    float3  _S2628 = _sh_load_q16_0(packed_24, bounds_24, base_24, int(1), bounds_stride_24, pair_pitch_24);
    float3  _S2629 = _S2627 + make_float3 (z_43) * _S2628;
    float3  _S2630 = _sh_load_q16_0(packed_24, bounds_24, base_24, int(2), bounds_stride_24, pair_pitch_24);
    float3  colors_60 = colors_59 + make_float3 (0.48860251903533936f) * (_S2629 - make_float3 (x_46) * _S2630);
    float fTmp0B_32 = -1.09254848957061768f * z_43;
    float _S2631 = 2.0f * x_46;
    float pSH6_28 = 0.94617468118667603f * (z_43 * z_43) - 0.31539157032966614f;
    float pSH7_25 = fTmp0B_32 * x_46;
    float pSH5_25 = fTmp0B_32 * y_42;
    float pSH8_25 = 0.54627424478530884f * (x_46 * x_46 - y_42 * y_42);
    float pSH4_25 = 0.54627424478530884f * (_S2631 * y_42);
    float3  _S2632 = _sh_load_q16_0(packed_24, bounds_24, base_24, int(3), bounds_stride_24, pair_pitch_24);
    float3  _S2633 = make_float3 (pSH4_25) * _S2632;
    float3  _S2634 = _sh_load_q16_0(packed_24, bounds_24, base_24, int(4), bounds_stride_24, pair_pitch_24);
    float3  _S2635 = _S2633 + make_float3 (pSH5_25) * _S2634;
    float3  _S2636 = _sh_load_q16_0(packed_24, bounds_24, base_24, int(5), bounds_stride_24, pair_pitch_24);
    float3  _S2637 = _S2635 + make_float3 (pSH6_28) * _S2636;
    float3  _S2638 = _sh_load_q16_0(packed_24, bounds_24, base_24, int(6), bounds_stride_24, pair_pitch_24);
    float3  _S2639 = _S2637 + make_float3 (pSH7_25) * _S2638;
    float3  _S2640 = _sh_load_q16_0(packed_24, bounds_24, base_24, int(7), bounds_stride_24, pair_pitch_24);
    float3  colors_61 = colors_60 + (_S2639 + make_float3 (pSH8_25) * _S2640);
    float3  _S2641 = v_colors_35 * make_float3 (float((colors_61.x) >= -0.5f), float((colors_61.y) >= -0.5f), float((colors_61.z) >= -0.5f));
    *v_coeff_dc_34 = *v_coeff_dc_34 + make_float3 (0.282094806432724f) * _S2641;
    float3  * _S2642 = v_coeffs_34 + int(0);
    *_S2642 = *_S2642 + make_float3 (-0.48860251903533936f * y_42) * _S2641;
    float3  * _S2643 = v_coeffs_34 + int(1);
    *_S2643 = *_S2643 + make_float3 (0.48860251903533936f * z_43) * _S2641;
    float3  * _S2644 = v_coeffs_34 + int(2);
    *_S2644 = *_S2644 + make_float3 (-0.48860251903533936f * x_46) * _S2641;
    float3  _S2645 = _sh_load_q16_0(packed_24, bounds_24, base_24, int(2), bounds_stride_24, pair_pitch_24);
    float _S2646 = -0.48860251903533936f * dot_0(_S2645, _S2641);
    float3  _S2647 = _sh_load_q16_0(packed_24, bounds_24, base_24, int(0), bounds_stride_24, pair_pitch_24);
    float _S2648 = -0.48860251903533936f * dot_0(_S2647, _S2641);
    float3  _S2649 = _sh_load_q16_0(packed_24, bounds_24, base_24, int(1), bounds_stride_24, pair_pitch_24);
    float _S2650 = 0.48860251903533936f * dot_0(_S2649, _S2641);
    float3  * _S2651 = v_coeffs_34 + int(3);
    *_S2651 = *_S2651 + make_float3 (pSH4_25) * _S2641;
    float3  * _S2652 = v_coeffs_34 + int(4);
    *_S2652 = *_S2652 + make_float3 (pSH5_25) * _S2641;
    float3  * _S2653 = v_coeffs_34 + int(5);
    *_S2653 = *_S2653 + make_float3 (pSH6_28) * _S2641;
    float3  * _S2654 = v_coeffs_34 + int(6);
    *_S2654 = *_S2654 + make_float3 (pSH7_25) * _S2641;
    float3  * _S2655 = v_coeffs_34 + int(7);
    *_S2655 = *_S2655 + make_float3 (pSH8_25) * _S2641;
    float pSH6_z_14 = 1.89234936237335205f * z_43;
    float pSH7_z_12 = -1.09254848957061768f * x_46;
    float pSH5_z_12 = -1.09254848957061768f * y_42;
    float pSH8_x_18 = 0.54627424478530884f * _S2631;
    float pSH8_y_12 = 0.54627424478530884f * (-2.0f * y_42);
    float pSH4_x_12 = 0.54627424478530884f * (2.0f * y_42);
    float3  _S2656 = _sh_load_q16_0(packed_24, bounds_24, base_24, int(3), bounds_stride_24, pair_pitch_24);
    float3  _S2657 = make_float3 (pSH4_x_12) * _S2656;
    float3  _S2658 = _sh_load_q16_0(packed_24, bounds_24, base_24, int(7), bounds_stride_24, pair_pitch_24);
    float3  _S2659 = _S2657 + make_float3 (pSH8_x_18) * _S2658;
    float3  _S2660 = _sh_load_q16_0(packed_24, bounds_24, base_24, int(6), bounds_stride_24, pair_pitch_24);
    float v_x_36 = _S2646 + dot_0(_S2641, _S2659 + make_float3 (fTmp0B_32) * _S2660);
    float3  _S2661 = _sh_load_q16_0(packed_24, bounds_24, base_24, int(3), bounds_stride_24, pair_pitch_24);
    float3  _S2662 = make_float3 (pSH8_x_18) * _S2661;
    float3  _S2663 = _sh_load_q16_0(packed_24, bounds_24, base_24, int(7), bounds_stride_24, pair_pitch_24);
    float3  _S2664 = _S2662 + make_float3 (pSH8_y_12) * _S2663;
    float3  _S2665 = _sh_load_q16_0(packed_24, bounds_24, base_24, int(4), bounds_stride_24, pair_pitch_24);
    float v_y_36 = _S2648 + dot_0(_S2641, _S2664 + make_float3 (fTmp0B_32) * _S2665);
    float3  _S2666 = _sh_load_q16_0(packed_24, bounds_24, base_24, int(5), bounds_stride_24, pair_pitch_24);
    float3  _S2667 = make_float3 (pSH6_z_14) * _S2666;
    float3  _S2668 = _sh_load_q16_0(packed_24, bounds_24, base_24, int(6), bounds_stride_24, pair_pitch_24);
    float3  _S2669 = _S2667 + make_float3 (pSH7_z_12) * _S2668;
    float3  _S2670 = _sh_load_q16_0(packed_24, bounds_24, base_24, int(4), bounds_stride_24, pair_pitch_24);
    float3  dir_n_26 = make_float3 (x_46, y_42, z_43);
    float3  v_dir_n_42 = make_float3 (v_x_36, v_y_36, _S2650 + dot_0(_S2641, _S2669 + make_float3 (pSH5_z_12) * _S2670));
    float3  _S2671 = (v_dir_n_42 - make_float3 (dot_0(v_dir_n_42, dir_n_26)) * dir_n_26) * make_float3 (inv_norm_44);
    Matrix<float, 3, 3>  _S2672 = makeMatrix<float, 3, 3> (0.0f);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S2673;
    (&_S2673)->primal_0 = _S2620;
    (&_S2673)->differential_0 = _S2672;
    float3  _S2674 = make_float3 (0.0f);
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S2675;
    (&_S2675)->primal_0 = t_52;
    (&_S2675)->differential_0 = _S2674;
    s_bwd_prop_mul_0(&_S2673, &_S2675, _S2671);
    Matrix<float, 3, 3>  _S2676 = transpose_0(_S2673.differential_0);
    *v_mean_34 = *v_mean_34 + _S2671;
    *v_R_34 = *v_R_34 + _S2676;
    *v_t_34 = *v_t_34 + _S2675.differential_0;
    return;
}

inline __device__ void sh2_to_color_q16_vjp_atomic(float3  mean_53, Matrix<float, 3, 3>  R_53, float3  t_53, float3  coeff_dc_58, ushort * packed_25, float2  * bounds_25, longlong base_25, longlong bounds_stride_25, longlong pair_pitch_25, float3  v_colors_36, float3  * v_coeff_dc_35, float3  * v_coeffs_35, float3  * v_mean_35, Matrix<float, 3, 3>  * v_R_35, float3  * v_t_35)
{
    Matrix<float, 3, 3>  _S2677 = transpose_0(R_53);
    float3  _S2678 = mean_53 + mul_0(_S2677, t_53);
    float3  colors_62 = make_float3 (0.282094806432724f) * coeff_dc_58;
    float _S2679 = _S2678.x;
    float _S2680 = _S2678.y;
    float _S2681 = _S2678.z;
    float inv_norm_45 = (F32_rsqrt((_S2679 * _S2679 + _S2680 * _S2680 + _S2681 * _S2681)));
    float x_47 = _S2679 * inv_norm_45;
    float y_43 = _S2680 * inv_norm_45;
    float z_44 = _S2681 * inv_norm_45;
    float _S2682 = - y_43;
    float3  _S2683 = _sh_load_q16_0(packed_25, bounds_25, base_25, int(0), bounds_stride_25, pair_pitch_25);
    float3  _S2684 = make_float3 (_S2682) * _S2683;
    float3  _S2685 = _sh_load_q16_0(packed_25, bounds_25, base_25, int(1), bounds_stride_25, pair_pitch_25);
    float3  _S2686 = _S2684 + make_float3 (z_44) * _S2685;
    float3  _S2687 = _sh_load_q16_0(packed_25, bounds_25, base_25, int(2), bounds_stride_25, pair_pitch_25);
    float3  colors_63 = colors_62 + make_float3 (0.48860251903533936f) * (_S2686 - make_float3 (x_47) * _S2687);
    float fTmp0B_33 = -1.09254848957061768f * z_44;
    float _S2688 = 2.0f * x_47;
    float pSH6_29 = 0.94617468118667603f * (z_44 * z_44) - 0.31539157032966614f;
    float pSH7_26 = fTmp0B_33 * x_47;
    float pSH5_26 = fTmp0B_33 * y_43;
    float pSH8_26 = 0.54627424478530884f * (x_47 * x_47 - y_43 * y_43);
    float pSH4_26 = 0.54627424478530884f * (_S2688 * y_43);
    float3  _S2689 = _sh_load_q16_0(packed_25, bounds_25, base_25, int(3), bounds_stride_25, pair_pitch_25);
    float3  _S2690 = make_float3 (pSH4_26) * _S2689;
    float3  _S2691 = _sh_load_q16_0(packed_25, bounds_25, base_25, int(4), bounds_stride_25, pair_pitch_25);
    float3  _S2692 = _S2690 + make_float3 (pSH5_26) * _S2691;
    float3  _S2693 = _sh_load_q16_0(packed_25, bounds_25, base_25, int(5), bounds_stride_25, pair_pitch_25);
    float3  _S2694 = _S2692 + make_float3 (pSH6_29) * _S2693;
    float3  _S2695 = _sh_load_q16_0(packed_25, bounds_25, base_25, int(6), bounds_stride_25, pair_pitch_25);
    float3  _S2696 = _S2694 + make_float3 (pSH7_26) * _S2695;
    float3  _S2697 = _sh_load_q16_0(packed_25, bounds_25, base_25, int(7), bounds_stride_25, pair_pitch_25);
    float3  colors_64 = colors_63 + (_S2696 + make_float3 (pSH8_26) * _S2697);
    float3  _S2698 = v_colors_36 * make_float3 (float((colors_64.x) >= -0.5f), float((colors_64.y) >= -0.5f), float((colors_64.z) >= -0.5f));
    *v_coeff_dc_35 = *v_coeff_dc_35 + make_float3 (0.282094806432724f) * _S2698;
    float3  temp_253 = make_float3 (-0.48860251903533936f * y_43) * _S2698;
    float _S2699 = dot_0(temp_253, temp_253);
    bool _S2700;
    if((F32_isfinite((_S2699))))
    {
        _S2700 = _S2699 != 0.0f;
    }
    else
    {
        _S2700 = false;
    }
    if(_S2700)
    {
        float3  * _S2701 = v_coeffs_35 + int(0);
        float _S2702 = atomicAdd(&(_S2701->x), temp_253.x);
        float _S2703 = atomicAdd(&(_S2701->y), temp_253.y);
        float _S2704 = atomicAdd(&(_S2701->z), temp_253.z);
    }
    float3  temp_254 = make_float3 (0.48860251903533936f * z_44) * _S2698;
    float _S2705 = dot_0(temp_254, temp_254);
    if((F32_isfinite((_S2705))))
    {
        _S2700 = _S2705 != 0.0f;
    }
    else
    {
        _S2700 = false;
    }
    if(_S2700)
    {
        float3  * _S2706 = v_coeffs_35 + int(1);
        float _S2707 = atomicAdd(&(_S2706->x), temp_254.x);
        float _S2708 = atomicAdd(&(_S2706->y), temp_254.y);
        float _S2709 = atomicAdd(&(_S2706->z), temp_254.z);
    }
    float3  temp_255 = make_float3 (-0.48860251903533936f * x_47) * _S2698;
    float _S2710 = dot_0(temp_255, temp_255);
    if((F32_isfinite((_S2710))))
    {
        _S2700 = _S2710 != 0.0f;
    }
    else
    {
        _S2700 = false;
    }
    if(_S2700)
    {
        float3  * _S2711 = v_coeffs_35 + int(2);
        float _S2712 = atomicAdd(&(_S2711->x), temp_255.x);
        float _S2713 = atomicAdd(&(_S2711->y), temp_255.y);
        float _S2714 = atomicAdd(&(_S2711->z), temp_255.z);
    }
    float3  _S2715 = _sh_load_q16_0(packed_25, bounds_25, base_25, int(2), bounds_stride_25, pair_pitch_25);
    float _S2716 = -0.48860251903533936f * dot_0(_S2715, _S2698);
    float3  _S2717 = _sh_load_q16_0(packed_25, bounds_25, base_25, int(0), bounds_stride_25, pair_pitch_25);
    float _S2718 = -0.48860251903533936f * dot_0(_S2717, _S2698);
    float3  _S2719 = _sh_load_q16_0(packed_25, bounds_25, base_25, int(1), bounds_stride_25, pair_pitch_25);
    float _S2720 = 0.48860251903533936f * dot_0(_S2719, _S2698);
    float3  temp_256 = make_float3 (pSH4_26) * _S2698;
    float _S2721 = dot_0(temp_256, temp_256);
    if((F32_isfinite((_S2721))))
    {
        _S2700 = _S2721 != 0.0f;
    }
    else
    {
        _S2700 = false;
    }
    if(_S2700)
    {
        float3  * _S2722 = v_coeffs_35 + int(3);
        float _S2723 = atomicAdd(&(_S2722->x), temp_256.x);
        float _S2724 = atomicAdd(&(_S2722->y), temp_256.y);
        float _S2725 = atomicAdd(&(_S2722->z), temp_256.z);
    }
    float3  temp_257 = make_float3 (pSH5_26) * _S2698;
    float _S2726 = dot_0(temp_257, temp_257);
    if((F32_isfinite((_S2726))))
    {
        _S2700 = _S2726 != 0.0f;
    }
    else
    {
        _S2700 = false;
    }
    if(_S2700)
    {
        float3  * _S2727 = v_coeffs_35 + int(4);
        float _S2728 = atomicAdd(&(_S2727->x), temp_257.x);
        float _S2729 = atomicAdd(&(_S2727->y), temp_257.y);
        float _S2730 = atomicAdd(&(_S2727->z), temp_257.z);
    }
    float3  temp_258 = make_float3 (pSH6_29) * _S2698;
    float _S2731 = dot_0(temp_258, temp_258);
    if((F32_isfinite((_S2731))))
    {
        _S2700 = _S2731 != 0.0f;
    }
    else
    {
        _S2700 = false;
    }
    if(_S2700)
    {
        float3  * _S2732 = v_coeffs_35 + int(5);
        float _S2733 = atomicAdd(&(_S2732->x), temp_258.x);
        float _S2734 = atomicAdd(&(_S2732->y), temp_258.y);
        float _S2735 = atomicAdd(&(_S2732->z), temp_258.z);
    }
    float3  temp_259 = make_float3 (pSH7_26) * _S2698;
    float _S2736 = dot_0(temp_259, temp_259);
    if((F32_isfinite((_S2736))))
    {
        _S2700 = _S2736 != 0.0f;
    }
    else
    {
        _S2700 = false;
    }
    if(_S2700)
    {
        float3  * _S2737 = v_coeffs_35 + int(6);
        float _S2738 = atomicAdd(&(_S2737->x), temp_259.x);
        float _S2739 = atomicAdd(&(_S2737->y), temp_259.y);
        float _S2740 = atomicAdd(&(_S2737->z), temp_259.z);
    }
    float3  temp_260 = make_float3 (pSH8_26) * _S2698;
    float _S2741 = dot_0(temp_260, temp_260);
    if((F32_isfinite((_S2741))))
    {
        _S2700 = _S2741 != 0.0f;
    }
    else
    {
        _S2700 = false;
    }
    if(_S2700)
    {
        float3  * _S2742 = v_coeffs_35 + int(7);
        float _S2743 = atomicAdd(&(_S2742->x), temp_260.x);
        float _S2744 = atomicAdd(&(_S2742->y), temp_260.y);
        float _S2745 = atomicAdd(&(_S2742->z), temp_260.z);
    }
    float pSH6_z_15 = 1.89234936237335205f * z_44;
    float pSH7_z_13 = -1.09254848957061768f * x_47;
    float pSH5_z_13 = -1.09254848957061768f * y_43;
    float pSH8_x_19 = 0.54627424478530884f * _S2688;
    float pSH8_y_13 = 0.54627424478530884f * (-2.0f * y_43);
    float pSH4_x_13 = 0.54627424478530884f * (2.0f * y_43);
    float3  _S2746 = _sh_load_q16_0(packed_25, bounds_25, base_25, int(3), bounds_stride_25, pair_pitch_25);
    float3  _S2747 = make_float3 (pSH4_x_13) * _S2746;
    float3  _S2748 = _sh_load_q16_0(packed_25, bounds_25, base_25, int(7), bounds_stride_25, pair_pitch_25);
    float3  _S2749 = _S2747 + make_float3 (pSH8_x_19) * _S2748;
    float3  _S2750 = _sh_load_q16_0(packed_25, bounds_25, base_25, int(6), bounds_stride_25, pair_pitch_25);
    float v_x_37 = _S2716 + dot_0(_S2698, _S2749 + make_float3 (fTmp0B_33) * _S2750);
    float3  _S2751 = _sh_load_q16_0(packed_25, bounds_25, base_25, int(3), bounds_stride_25, pair_pitch_25);
    float3  _S2752 = make_float3 (pSH8_x_19) * _S2751;
    float3  _S2753 = _sh_load_q16_0(packed_25, bounds_25, base_25, int(7), bounds_stride_25, pair_pitch_25);
    float3  _S2754 = _S2752 + make_float3 (pSH8_y_13) * _S2753;
    float3  _S2755 = _sh_load_q16_0(packed_25, bounds_25, base_25, int(4), bounds_stride_25, pair_pitch_25);
    float v_y_37 = _S2718 + dot_0(_S2698, _S2754 + make_float3 (fTmp0B_33) * _S2755);
    float3  _S2756 = _sh_load_q16_0(packed_25, bounds_25, base_25, int(5), bounds_stride_25, pair_pitch_25);
    float3  _S2757 = make_float3 (pSH6_z_15) * _S2756;
    float3  _S2758 = _sh_load_q16_0(packed_25, bounds_25, base_25, int(6), bounds_stride_25, pair_pitch_25);
    float3  _S2759 = _S2757 + make_float3 (pSH7_z_13) * _S2758;
    float3  _S2760 = _sh_load_q16_0(packed_25, bounds_25, base_25, int(4), bounds_stride_25, pair_pitch_25);
    float3  dir_n_27 = make_float3 (x_47, y_43, z_44);
    float3  v_dir_n_43 = make_float3 (v_x_37, v_y_37, _S2720 + dot_0(_S2698, _S2759 + make_float3 (pSH5_z_13) * _S2760));
    float3  _S2761 = (v_dir_n_43 - make_float3 (dot_0(v_dir_n_43, dir_n_27)) * dir_n_27) * make_float3 (inv_norm_45);
    Matrix<float, 3, 3>  _S2762 = makeMatrix<float, 3, 3> (0.0f);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S2763;
    (&_S2763)->primal_0 = _S2677;
    (&_S2763)->differential_0 = _S2762;
    float3  _S2764 = make_float3 (0.0f);
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S2765;
    (&_S2765)->primal_0 = t_53;
    (&_S2765)->differential_0 = _S2764;
    s_bwd_prop_mul_0(&_S2763, &_S2765, _S2761);
    Matrix<float, 3, 3>  _S2766 = transpose_0(_S2763.differential_0);
    *v_mean_35 = *v_mean_35 + _S2761;
    *v_R_35 = *v_R_35 + _S2766;
    *v_t_35 = *v_t_35 + _S2765.differential_0;
    return;
}

inline __device__ float3  sh3_to_color_q16(float3  mean_54, Matrix<float, 3, 3>  R_54, float3  t_54, float3  coeff_dc_59, ushort * packed_26, float2  * bounds_26, longlong base_26, longlong bounds_stride_26, longlong pair_pitch_26)
{
    float3  _S2767 = mean_54 + mul_0(transpose_0(R_54), t_54);
    float3  colors_65 = make_float3 (0.282094806432724f) * coeff_dc_59;
    float _S2768 = _S2767.x;
    float _S2769 = _S2767.y;
    float _S2770 = _S2767.z;
    float inv_norm_46 = (F32_rsqrt((_S2768 * _S2768 + _S2769 * _S2769 + _S2770 * _S2770)));
    float x_48 = _S2768 * inv_norm_46;
    float y_44 = _S2769 * inv_norm_46;
    float z_45 = _S2770 * inv_norm_46;
    float _S2771 = - y_44;
    float3  _S2772 = _sh_load_q16_0(packed_26, bounds_26, base_26, int(0), bounds_stride_26, pair_pitch_26);
    float3  _S2773 = make_float3 (_S2771) * _S2772;
    float3  _S2774 = _sh_load_q16_0(packed_26, bounds_26, base_26, int(1), bounds_stride_26, pair_pitch_26);
    float3  _S2775 = _S2773 + make_float3 (z_45) * _S2774;
    float3  _S2776 = _sh_load_q16_0(packed_26, bounds_26, base_26, int(2), bounds_stride_26, pair_pitch_26);
    float3  colors_66 = colors_65 + make_float3 (0.48860251903533936f) * (_S2775 - make_float3 (x_48) * _S2776);
    float z2_21 = z_45 * z_45;
    float fTmp0B_34 = -1.09254848957061768f * z_45;
    float fC1_21 = x_48 * x_48 - y_44 * y_44;
    float fS1_21 = 2.0f * x_48 * y_44;
    float pSH6_30 = 0.94617468118667603f * z2_21 - 0.31539157032966614f;
    float pSH7_27 = fTmp0B_34 * x_48;
    float pSH5_27 = fTmp0B_34 * y_44;
    float pSH8_27 = 0.54627424478530884f * fC1_21;
    float pSH4_27 = 0.54627424478530884f * fS1_21;
    float3  _S2777 = _sh_load_q16_0(packed_26, bounds_26, base_26, int(3), bounds_stride_26, pair_pitch_26);
    float3  _S2778 = make_float3 (pSH4_27) * _S2777;
    float3  _S2779 = _sh_load_q16_0(packed_26, bounds_26, base_26, int(4), bounds_stride_26, pair_pitch_26);
    float3  _S2780 = _S2778 + make_float3 (pSH5_27) * _S2779;
    float3  _S2781 = _sh_load_q16_0(packed_26, bounds_26, base_26, int(5), bounds_stride_26, pair_pitch_26);
    float3  _S2782 = _S2780 + make_float3 (pSH6_30) * _S2781;
    float3  _S2783 = _sh_load_q16_0(packed_26, bounds_26, base_26, int(6), bounds_stride_26, pair_pitch_26);
    float3  _S2784 = _S2782 + make_float3 (pSH7_27) * _S2783;
    float3  _S2785 = _sh_load_q16_0(packed_26, bounds_26, base_26, int(7), bounds_stride_26, pair_pitch_26);
    float3  colors_67 = colors_66 + (_S2784 + make_float3 (pSH8_27) * _S2785);
    float fTmp0C_21 = -2.28522896766662598f * z2_21 + 0.4570457935333252f;
    float fTmp1B_21 = 1.44530570507049561f * z_45;
    float pSH12_19 = z_45 * (1.86588168144226074f * z2_21 - 1.11952900886535645f);
    float pSH13_16 = fTmp0C_21 * x_48;
    float pSH11_16 = fTmp0C_21 * y_44;
    float pSH14_16 = fTmp1B_21 * fC1_21;
    float pSH10_16 = fTmp1B_21 * fS1_21;
    float pSH15_16 = -0.59004360437393188f * (x_48 * fC1_21 - y_44 * fS1_21);
    float pSH9_16 = -0.59004360437393188f * (x_48 * fS1_21 + y_44 * fC1_21);
    float3  _S2786 = _sh_load_q16_0(packed_26, bounds_26, base_26, int(8), bounds_stride_26, pair_pitch_26);
    float3  _S2787 = make_float3 (pSH9_16) * _S2786;
    float3  _S2788 = _sh_load_q16_0(packed_26, bounds_26, base_26, int(9), bounds_stride_26, pair_pitch_26);
    float3  _S2789 = _S2787 + make_float3 (pSH10_16) * _S2788;
    float3  _S2790 = _sh_load_q16_0(packed_26, bounds_26, base_26, int(10), bounds_stride_26, pair_pitch_26);
    float3  _S2791 = _S2789 + make_float3 (pSH11_16) * _S2790;
    float3  _S2792 = _sh_load_q16_0(packed_26, bounds_26, base_26, int(11), bounds_stride_26, pair_pitch_26);
    float3  _S2793 = _S2791 + make_float3 (pSH12_19) * _S2792;
    float3  _S2794 = _sh_load_q16_0(packed_26, bounds_26, base_26, int(12), bounds_stride_26, pair_pitch_26);
    float3  _S2795 = _S2793 + make_float3 (pSH13_16) * _S2794;
    float3  _S2796 = _sh_load_q16_0(packed_26, bounds_26, base_26, int(13), bounds_stride_26, pair_pitch_26);
    float3  _S2797 = _S2795 + make_float3 (pSH14_16) * _S2796;
    float3  _S2798 = _sh_load_q16_0(packed_26, bounds_26, base_26, int(14), bounds_stride_26, pair_pitch_26);
    return max_0(colors_67 + (_S2797 + make_float3 (pSH15_16) * _S2798) + make_float3 (0.5f), make_float3 (0.0f));
}

inline __device__ void sh3_to_color_q16_vjp_inplace(float3  mean_55, Matrix<float, 3, 3>  R_55, float3  t_55, float3  coeff_dc_60, ushort * packed_27, float2  * bounds_27, longlong base_27, longlong bounds_stride_27, longlong pair_pitch_27, float3  v_colors_37, float3  * v_coeff_dc_36, float3  * v_coeffs_36, float3  * v_mean_36, Matrix<float, 3, 3>  * v_R_36, float3  * v_t_36)
{
    Matrix<float, 3, 3>  _S2799 = transpose_0(R_55);
    float3  _S2800 = mean_55 + mul_0(_S2799, t_55);
    float3  colors_68 = make_float3 (0.282094806432724f) * coeff_dc_60;
    float _S2801 = _S2800.x;
    float _S2802 = _S2800.y;
    float _S2803 = _S2800.z;
    float inv_norm_47 = (F32_rsqrt((_S2801 * _S2801 + _S2802 * _S2802 + _S2803 * _S2803)));
    float x_49 = _S2801 * inv_norm_47;
    float y_45 = _S2802 * inv_norm_47;
    float z_46 = _S2803 * inv_norm_47;
    float _S2804 = - y_45;
    float3  _S2805 = _sh_load_q16_0(packed_27, bounds_27, base_27, int(0), bounds_stride_27, pair_pitch_27);
    float3  _S2806 = make_float3 (_S2804) * _S2805;
    float3  _S2807 = _sh_load_q16_0(packed_27, bounds_27, base_27, int(1), bounds_stride_27, pair_pitch_27);
    float3  _S2808 = _S2806 + make_float3 (z_46) * _S2807;
    float3  _S2809 = _sh_load_q16_0(packed_27, bounds_27, base_27, int(2), bounds_stride_27, pair_pitch_27);
    float3  colors_69 = colors_68 + make_float3 (0.48860251903533936f) * (_S2808 - make_float3 (x_49) * _S2809);
    float z2_22 = z_46 * z_46;
    float fTmp0B_35 = -1.09254848957061768f * z_46;
    float fC1_22 = x_49 * x_49 - y_45 * y_45;
    float _S2810 = 2.0f * x_49;
    float fS1_22 = _S2810 * y_45;
    float pSH6_31 = 0.94617468118667603f * z2_22 - 0.31539157032966614f;
    float pSH7_28 = fTmp0B_35 * x_49;
    float pSH5_28 = fTmp0B_35 * y_45;
    float pSH8_28 = 0.54627424478530884f * fC1_22;
    float pSH4_28 = 0.54627424478530884f * fS1_22;
    float3  _S2811 = _sh_load_q16_0(packed_27, bounds_27, base_27, int(3), bounds_stride_27, pair_pitch_27);
    float3  _S2812 = make_float3 (pSH4_28) * _S2811;
    float3  _S2813 = _sh_load_q16_0(packed_27, bounds_27, base_27, int(4), bounds_stride_27, pair_pitch_27);
    float3  _S2814 = _S2812 + make_float3 (pSH5_28) * _S2813;
    float3  _S2815 = _sh_load_q16_0(packed_27, bounds_27, base_27, int(5), bounds_stride_27, pair_pitch_27);
    float3  _S2816 = _S2814 + make_float3 (pSH6_31) * _S2815;
    float3  _S2817 = _sh_load_q16_0(packed_27, bounds_27, base_27, int(6), bounds_stride_27, pair_pitch_27);
    float3  _S2818 = _S2816 + make_float3 (pSH7_28) * _S2817;
    float3  _S2819 = _sh_load_q16_0(packed_27, bounds_27, base_27, int(7), bounds_stride_27, pair_pitch_27);
    float3  colors_70 = colors_69 + (_S2818 + make_float3 (pSH8_28) * _S2819);
    float fTmp0C_22 = -2.28522896766662598f * z2_22 + 0.4570457935333252f;
    float fTmp1B_22 = 1.44530570507049561f * z_46;
    float pSH12_20 = z_46 * (1.86588168144226074f * z2_22 - 1.11952900886535645f);
    float pSH13_17 = fTmp0C_22 * x_49;
    float pSH11_17 = fTmp0C_22 * y_45;
    float pSH14_17 = fTmp1B_22 * fC1_22;
    float pSH10_17 = fTmp1B_22 * fS1_22;
    float pSH15_17 = -0.59004360437393188f * (x_49 * fC1_22 - y_45 * fS1_22);
    float pSH9_17 = -0.59004360437393188f * (x_49 * fS1_22 + y_45 * fC1_22);
    float3  _S2820 = _sh_load_q16_0(packed_27, bounds_27, base_27, int(8), bounds_stride_27, pair_pitch_27);
    float3  _S2821 = make_float3 (pSH9_17) * _S2820;
    float3  _S2822 = _sh_load_q16_0(packed_27, bounds_27, base_27, int(9), bounds_stride_27, pair_pitch_27);
    float3  _S2823 = _S2821 + make_float3 (pSH10_17) * _S2822;
    float3  _S2824 = _sh_load_q16_0(packed_27, bounds_27, base_27, int(10), bounds_stride_27, pair_pitch_27);
    float3  _S2825 = _S2823 + make_float3 (pSH11_17) * _S2824;
    float3  _S2826 = _sh_load_q16_0(packed_27, bounds_27, base_27, int(11), bounds_stride_27, pair_pitch_27);
    float3  _S2827 = _S2825 + make_float3 (pSH12_20) * _S2826;
    float3  _S2828 = _sh_load_q16_0(packed_27, bounds_27, base_27, int(12), bounds_stride_27, pair_pitch_27);
    float3  _S2829 = _S2827 + make_float3 (pSH13_17) * _S2828;
    float3  _S2830 = _sh_load_q16_0(packed_27, bounds_27, base_27, int(13), bounds_stride_27, pair_pitch_27);
    float3  _S2831 = _S2829 + make_float3 (pSH14_17) * _S2830;
    float3  _S2832 = _sh_load_q16_0(packed_27, bounds_27, base_27, int(14), bounds_stride_27, pair_pitch_27);
    float3  colors_71 = colors_70 + (_S2831 + make_float3 (pSH15_17) * _S2832);
    float3  _S2833 = v_colors_37 * make_float3 (float((colors_71.x) >= -0.5f), float((colors_71.y) >= -0.5f), float((colors_71.z) >= -0.5f));
    *v_coeff_dc_36 = *v_coeff_dc_36 + make_float3 (0.282094806432724f) * _S2833;
    float3  * _S2834 = v_coeffs_36 + int(0);
    *_S2834 = *_S2834 + make_float3 (-0.48860251903533936f * y_45) * _S2833;
    float3  * _S2835 = v_coeffs_36 + int(1);
    *_S2835 = *_S2835 + make_float3 (0.48860251903533936f * z_46) * _S2833;
    float3  * _S2836 = v_coeffs_36 + int(2);
    *_S2836 = *_S2836 + make_float3 (-0.48860251903533936f * x_49) * _S2833;
    float3  _S2837 = _sh_load_q16_0(packed_27, bounds_27, base_27, int(2), bounds_stride_27, pair_pitch_27);
    float _S2838 = -0.48860251903533936f * dot_0(_S2837, _S2833);
    float3  _S2839 = _sh_load_q16_0(packed_27, bounds_27, base_27, int(0), bounds_stride_27, pair_pitch_27);
    float _S2840 = -0.48860251903533936f * dot_0(_S2839, _S2833);
    float3  _S2841 = _sh_load_q16_0(packed_27, bounds_27, base_27, int(1), bounds_stride_27, pair_pitch_27);
    float _S2842 = 0.48860251903533936f * dot_0(_S2841, _S2833);
    float3  * _S2843 = v_coeffs_36 + int(3);
    *_S2843 = *_S2843 + make_float3 (pSH4_28) * _S2833;
    float3  * _S2844 = v_coeffs_36 + int(4);
    *_S2844 = *_S2844 + make_float3 (pSH5_28) * _S2833;
    float3  * _S2845 = v_coeffs_36 + int(5);
    *_S2845 = *_S2845 + make_float3 (pSH6_31) * _S2833;
    float3  * _S2846 = v_coeffs_36 + int(6);
    *_S2846 = *_S2846 + make_float3 (pSH7_28) * _S2833;
    float3  * _S2847 = v_coeffs_36 + int(7);
    *_S2847 = *_S2847 + make_float3 (pSH8_28) * _S2833;
    float fC1_y_12 = -2.0f * y_45;
    float fS1_x_12 = 2.0f * y_45;
    float pSH6_z_16 = 1.89234936237335205f * z_46;
    float pSH7_z_14 = -1.09254848957061768f * x_49;
    float pSH5_z_14 = -1.09254848957061768f * y_45;
    float pSH8_x_20 = 0.54627424478530884f * _S2810;
    float pSH8_y_14 = 0.54627424478530884f * fC1_y_12;
    float pSH4_x_14 = 0.54627424478530884f * fS1_x_12;
    float3  _S2848 = _sh_load_q16_0(packed_27, bounds_27, base_27, int(3), bounds_stride_27, pair_pitch_27);
    float3  _S2849 = make_float3 (pSH4_x_14) * _S2848;
    float3  _S2850 = _sh_load_q16_0(packed_27, bounds_27, base_27, int(7), bounds_stride_27, pair_pitch_27);
    float3  _S2851 = _S2849 + make_float3 (pSH8_x_20) * _S2850;
    float3  _S2852 = _sh_load_q16_0(packed_27, bounds_27, base_27, int(6), bounds_stride_27, pair_pitch_27);
    float v_x_38 = _S2838 + dot_0(_S2833, _S2851 + make_float3 (fTmp0B_35) * _S2852);
    float3  _S2853 = _sh_load_q16_0(packed_27, bounds_27, base_27, int(3), bounds_stride_27, pair_pitch_27);
    float3  _S2854 = make_float3 (pSH8_x_20) * _S2853;
    float3  _S2855 = _sh_load_q16_0(packed_27, bounds_27, base_27, int(7), bounds_stride_27, pair_pitch_27);
    float3  _S2856 = _S2854 + make_float3 (pSH8_y_14) * _S2855;
    float3  _S2857 = _sh_load_q16_0(packed_27, bounds_27, base_27, int(4), bounds_stride_27, pair_pitch_27);
    float v_y_38 = _S2840 + dot_0(_S2833, _S2856 + make_float3 (fTmp0B_35) * _S2857);
    float3  _S2858 = _sh_load_q16_0(packed_27, bounds_27, base_27, int(5), bounds_stride_27, pair_pitch_27);
    float3  _S2859 = make_float3 (pSH6_z_16) * _S2858;
    float3  _S2860 = _sh_load_q16_0(packed_27, bounds_27, base_27, int(6), bounds_stride_27, pair_pitch_27);
    float3  _S2861 = _S2859 + make_float3 (pSH7_z_14) * _S2860;
    float3  _S2862 = _sh_load_q16_0(packed_27, bounds_27, base_27, int(4), bounds_stride_27, pair_pitch_27);
    float v_z_30 = _S2842 + dot_0(_S2833, _S2861 + make_float3 (pSH5_z_14) * _S2862);
    float3  * _S2863 = v_coeffs_36 + int(8);
    *_S2863 = *_S2863 + make_float3 (pSH9_17) * _S2833;
    float3  * _S2864 = v_coeffs_36 + int(9);
    *_S2864 = *_S2864 + make_float3 (pSH10_17) * _S2833;
    float3  * _S2865 = v_coeffs_36 + int(10);
    *_S2865 = *_S2865 + make_float3 (pSH11_17) * _S2833;
    float3  * _S2866 = v_coeffs_36 + int(11);
    *_S2866 = *_S2866 + make_float3 (pSH12_20) * _S2833;
    float3  * _S2867 = v_coeffs_36 + int(12);
    *_S2867 = *_S2867 + make_float3 (pSH13_17) * _S2833;
    float3  * _S2868 = v_coeffs_36 + int(13);
    *_S2868 = *_S2868 + make_float3 (pSH14_17) * _S2833;
    float3  * _S2869 = v_coeffs_36 + int(14);
    *_S2869 = *_S2869 + make_float3 (pSH15_17) * _S2833;
    float fTmp0C_z_12 = -4.57045793533325195f * z_46;
    float _S2870 = x_49 * _S2810;
    float _S2871 = y_45 * _S2810;
    float pSH12_z_10 = 5.59764480590820312f * z2_22 - 1.11952900886535645f;
    float pSH13_z_8 = fTmp0C_z_12 * x_49;
    float pSH11_z_8 = fTmp0C_z_12 * y_45;
    float pSH14_x_12 = fTmp1B_22 * _S2810;
    float pSH14_y_8 = fTmp1B_22 * fC1_y_12;
    float pSH14_z_8 = 1.44530570507049561f * fC1_22;
    float pSH10_x_8 = fTmp1B_22 * fS1_x_12;
    float pSH10_z_8 = 1.44530570507049561f * fS1_22;
    float pSH15_x_8 = -0.59004360437393188f * (fC1_22 + _S2870 - y_45 * fS1_x_12);
    float pSH15_y_8 = -0.59004360437393188f * (x_49 * fC1_y_12 - fS1_22 - _S2871);
    float pSH9_x_8 = -0.59004360437393188f * (fS1_22 + x_49 * fS1_x_12 + _S2871);
    float pSH9_y_8 = -0.59004360437393188f * (_S2870 + fC1_22 + y_45 * fC1_y_12);
    float3  _S2872 = _sh_load_q16_0(packed_27, bounds_27, base_27, int(8), bounds_stride_27, pair_pitch_27);
    float3  _S2873 = make_float3 (pSH9_x_8) * _S2872;
    float3  _S2874 = _sh_load_q16_0(packed_27, bounds_27, base_27, int(14), bounds_stride_27, pair_pitch_27);
    float3  _S2875 = _S2873 + make_float3 (pSH15_x_8) * _S2874;
    float3  _S2876 = _sh_load_q16_0(packed_27, bounds_27, base_27, int(9), bounds_stride_27, pair_pitch_27);
    float3  _S2877 = _S2875 + make_float3 (pSH10_x_8) * _S2876;
    float3  _S2878 = _sh_load_q16_0(packed_27, bounds_27, base_27, int(13), bounds_stride_27, pair_pitch_27);
    float3  _S2879 = _S2877 + make_float3 (pSH14_x_12) * _S2878;
    float3  _S2880 = _sh_load_q16_0(packed_27, bounds_27, base_27, int(12), bounds_stride_27, pair_pitch_27);
    float v_x_39 = v_x_38 + dot_0(_S2833, _S2879 + make_float3 (fTmp0C_22) * _S2880);
    float3  _S2881 = _sh_load_q16_0(packed_27, bounds_27, base_27, int(8), bounds_stride_27, pair_pitch_27);
    float3  _S2882 = make_float3 (pSH9_y_8) * _S2881;
    float3  _S2883 = _sh_load_q16_0(packed_27, bounds_27, base_27, int(14), bounds_stride_27, pair_pitch_27);
    float3  _S2884 = _S2882 + make_float3 (pSH15_y_8) * _S2883;
    float3  _S2885 = _sh_load_q16_0(packed_27, bounds_27, base_27, int(9), bounds_stride_27, pair_pitch_27);
    float3  _S2886 = _S2884 + make_float3 (pSH14_x_12) * _S2885;
    float3  _S2887 = _sh_load_q16_0(packed_27, bounds_27, base_27, int(13), bounds_stride_27, pair_pitch_27);
    float3  _S2888 = _S2886 + make_float3 (pSH14_y_8) * _S2887;
    float3  _S2889 = _sh_load_q16_0(packed_27, bounds_27, base_27, int(10), bounds_stride_27, pair_pitch_27);
    float v_y_39 = v_y_38 + dot_0(_S2833, _S2888 + make_float3 (fTmp0C_22) * _S2889);
    float3  _S2890 = _sh_load_q16_0(packed_27, bounds_27, base_27, int(11), bounds_stride_27, pair_pitch_27);
    float3  _S2891 = make_float3 (pSH12_z_10) * _S2890;
    float3  _S2892 = _sh_load_q16_0(packed_27, bounds_27, base_27, int(12), bounds_stride_27, pair_pitch_27);
    float3  _S2893 = _S2891 + make_float3 (pSH13_z_8) * _S2892;
    float3  _S2894 = _sh_load_q16_0(packed_27, bounds_27, base_27, int(10), bounds_stride_27, pair_pitch_27);
    float3  _S2895 = _S2893 + make_float3 (pSH11_z_8) * _S2894;
    float3  _S2896 = _sh_load_q16_0(packed_27, bounds_27, base_27, int(13), bounds_stride_27, pair_pitch_27);
    float3  _S2897 = _S2895 + make_float3 (pSH14_z_8) * _S2896;
    float3  _S2898 = _sh_load_q16_0(packed_27, bounds_27, base_27, int(9), bounds_stride_27, pair_pitch_27);
    float3  dir_n_28 = make_float3 (x_49, y_45, z_46);
    float3  v_dir_n_44 = make_float3 (v_x_39, v_y_39, v_z_30 + dot_0(_S2833, _S2897 + make_float3 (pSH10_z_8) * _S2898));
    float3  _S2899 = (v_dir_n_44 - make_float3 (dot_0(v_dir_n_44, dir_n_28)) * dir_n_28) * make_float3 (inv_norm_47);
    Matrix<float, 3, 3>  _S2900 = makeMatrix<float, 3, 3> (0.0f);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S2901;
    (&_S2901)->primal_0 = _S2799;
    (&_S2901)->differential_0 = _S2900;
    float3  _S2902 = make_float3 (0.0f);
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S2903;
    (&_S2903)->primal_0 = t_55;
    (&_S2903)->differential_0 = _S2902;
    s_bwd_prop_mul_0(&_S2901, &_S2903, _S2899);
    Matrix<float, 3, 3>  _S2904 = transpose_0(_S2901.differential_0);
    *v_mean_36 = *v_mean_36 + _S2899;
    *v_R_36 = *v_R_36 + _S2904;
    *v_t_36 = *v_t_36 + _S2903.differential_0;
    return;
}

inline __device__ void sh3_to_color_q16_vjp_atomic(float3  mean_56, Matrix<float, 3, 3>  R_56, float3  t_56, float3  coeff_dc_61, ushort * packed_28, float2  * bounds_28, longlong base_28, longlong bounds_stride_28, longlong pair_pitch_28, float3  v_colors_38, float3  * v_coeff_dc_37, float3  * v_coeffs_37, float3  * v_mean_37, Matrix<float, 3, 3>  * v_R_37, float3  * v_t_37)
{
    Matrix<float, 3, 3>  _S2905 = transpose_0(R_56);
    float3  _S2906 = mean_56 + mul_0(_S2905, t_56);
    float3  colors_72 = make_float3 (0.282094806432724f) * coeff_dc_61;
    float _S2907 = _S2906.x;
    float _S2908 = _S2906.y;
    float _S2909 = _S2906.z;
    float inv_norm_48 = (F32_rsqrt((_S2907 * _S2907 + _S2908 * _S2908 + _S2909 * _S2909)));
    float x_50 = _S2907 * inv_norm_48;
    float y_46 = _S2908 * inv_norm_48;
    float z_47 = _S2909 * inv_norm_48;
    float _S2910 = - y_46;
    float3  _S2911 = _sh_load_q16_0(packed_28, bounds_28, base_28, int(0), bounds_stride_28, pair_pitch_28);
    float3  _S2912 = make_float3 (_S2910) * _S2911;
    float3  _S2913 = _sh_load_q16_0(packed_28, bounds_28, base_28, int(1), bounds_stride_28, pair_pitch_28);
    float3  _S2914 = _S2912 + make_float3 (z_47) * _S2913;
    float3  _S2915 = _sh_load_q16_0(packed_28, bounds_28, base_28, int(2), bounds_stride_28, pair_pitch_28);
    float3  colors_73 = colors_72 + make_float3 (0.48860251903533936f) * (_S2914 - make_float3 (x_50) * _S2915);
    float z2_23 = z_47 * z_47;
    float fTmp0B_36 = -1.09254848957061768f * z_47;
    float fC1_23 = x_50 * x_50 - y_46 * y_46;
    float _S2916 = 2.0f * x_50;
    float fS1_23 = _S2916 * y_46;
    float pSH6_32 = 0.94617468118667603f * z2_23 - 0.31539157032966614f;
    float pSH7_29 = fTmp0B_36 * x_50;
    float pSH5_29 = fTmp0B_36 * y_46;
    float pSH8_29 = 0.54627424478530884f * fC1_23;
    float pSH4_29 = 0.54627424478530884f * fS1_23;
    float3  _S2917 = _sh_load_q16_0(packed_28, bounds_28, base_28, int(3), bounds_stride_28, pair_pitch_28);
    float3  _S2918 = make_float3 (pSH4_29) * _S2917;
    float3  _S2919 = _sh_load_q16_0(packed_28, bounds_28, base_28, int(4), bounds_stride_28, pair_pitch_28);
    float3  _S2920 = _S2918 + make_float3 (pSH5_29) * _S2919;
    float3  _S2921 = _sh_load_q16_0(packed_28, bounds_28, base_28, int(5), bounds_stride_28, pair_pitch_28);
    float3  _S2922 = _S2920 + make_float3 (pSH6_32) * _S2921;
    float3  _S2923 = _sh_load_q16_0(packed_28, bounds_28, base_28, int(6), bounds_stride_28, pair_pitch_28);
    float3  _S2924 = _S2922 + make_float3 (pSH7_29) * _S2923;
    float3  _S2925 = _sh_load_q16_0(packed_28, bounds_28, base_28, int(7), bounds_stride_28, pair_pitch_28);
    float3  colors_74 = colors_73 + (_S2924 + make_float3 (pSH8_29) * _S2925);
    float fTmp0C_23 = -2.28522896766662598f * z2_23 + 0.4570457935333252f;
    float fTmp1B_23 = 1.44530570507049561f * z_47;
    float pSH12_21 = z_47 * (1.86588168144226074f * z2_23 - 1.11952900886535645f);
    float pSH13_18 = fTmp0C_23 * x_50;
    float pSH11_18 = fTmp0C_23 * y_46;
    float pSH14_18 = fTmp1B_23 * fC1_23;
    float pSH10_18 = fTmp1B_23 * fS1_23;
    float pSH15_18 = -0.59004360437393188f * (x_50 * fC1_23 - y_46 * fS1_23);
    float pSH9_18 = -0.59004360437393188f * (x_50 * fS1_23 + y_46 * fC1_23);
    float3  _S2926 = _sh_load_q16_0(packed_28, bounds_28, base_28, int(8), bounds_stride_28, pair_pitch_28);
    float3  _S2927 = make_float3 (pSH9_18) * _S2926;
    float3  _S2928 = _sh_load_q16_0(packed_28, bounds_28, base_28, int(9), bounds_stride_28, pair_pitch_28);
    float3  _S2929 = _S2927 + make_float3 (pSH10_18) * _S2928;
    float3  _S2930 = _sh_load_q16_0(packed_28, bounds_28, base_28, int(10), bounds_stride_28, pair_pitch_28);
    float3  _S2931 = _S2929 + make_float3 (pSH11_18) * _S2930;
    float3  _S2932 = _sh_load_q16_0(packed_28, bounds_28, base_28, int(11), bounds_stride_28, pair_pitch_28);
    float3  _S2933 = _S2931 + make_float3 (pSH12_21) * _S2932;
    float3  _S2934 = _sh_load_q16_0(packed_28, bounds_28, base_28, int(12), bounds_stride_28, pair_pitch_28);
    float3  _S2935 = _S2933 + make_float3 (pSH13_18) * _S2934;
    float3  _S2936 = _sh_load_q16_0(packed_28, bounds_28, base_28, int(13), bounds_stride_28, pair_pitch_28);
    float3  _S2937 = _S2935 + make_float3 (pSH14_18) * _S2936;
    float3  _S2938 = _sh_load_q16_0(packed_28, bounds_28, base_28, int(14), bounds_stride_28, pair_pitch_28);
    float3  colors_75 = colors_74 + (_S2937 + make_float3 (pSH15_18) * _S2938);
    float3  _S2939 = v_colors_38 * make_float3 (float((colors_75.x) >= -0.5f), float((colors_75.y) >= -0.5f), float((colors_75.z) >= -0.5f));
    *v_coeff_dc_37 = *v_coeff_dc_37 + make_float3 (0.282094806432724f) * _S2939;
    float3  temp_261 = make_float3 (-0.48860251903533936f * y_46) * _S2939;
    float _S2940 = dot_0(temp_261, temp_261);
    bool _S2941;
    if((F32_isfinite((_S2940))))
    {
        _S2941 = _S2940 != 0.0f;
    }
    else
    {
        _S2941 = false;
    }
    if(_S2941)
    {
        float3  * _S2942 = v_coeffs_37 + int(0);
        float _S2943 = atomicAdd(&(_S2942->x), temp_261.x);
        float _S2944 = atomicAdd(&(_S2942->y), temp_261.y);
        float _S2945 = atomicAdd(&(_S2942->z), temp_261.z);
    }
    float3  temp_262 = make_float3 (0.48860251903533936f * z_47) * _S2939;
    float _S2946 = dot_0(temp_262, temp_262);
    if((F32_isfinite((_S2946))))
    {
        _S2941 = _S2946 != 0.0f;
    }
    else
    {
        _S2941 = false;
    }
    if(_S2941)
    {
        float3  * _S2947 = v_coeffs_37 + int(1);
        float _S2948 = atomicAdd(&(_S2947->x), temp_262.x);
        float _S2949 = atomicAdd(&(_S2947->y), temp_262.y);
        float _S2950 = atomicAdd(&(_S2947->z), temp_262.z);
    }
    float3  temp_263 = make_float3 (-0.48860251903533936f * x_50) * _S2939;
    float _S2951 = dot_0(temp_263, temp_263);
    if((F32_isfinite((_S2951))))
    {
        _S2941 = _S2951 != 0.0f;
    }
    else
    {
        _S2941 = false;
    }
    if(_S2941)
    {
        float3  * _S2952 = v_coeffs_37 + int(2);
        float _S2953 = atomicAdd(&(_S2952->x), temp_263.x);
        float _S2954 = atomicAdd(&(_S2952->y), temp_263.y);
        float _S2955 = atomicAdd(&(_S2952->z), temp_263.z);
    }
    float3  _S2956 = _sh_load_q16_0(packed_28, bounds_28, base_28, int(2), bounds_stride_28, pair_pitch_28);
    float _S2957 = -0.48860251903533936f * dot_0(_S2956, _S2939);
    float3  _S2958 = _sh_load_q16_0(packed_28, bounds_28, base_28, int(0), bounds_stride_28, pair_pitch_28);
    float _S2959 = -0.48860251903533936f * dot_0(_S2958, _S2939);
    float3  _S2960 = _sh_load_q16_0(packed_28, bounds_28, base_28, int(1), bounds_stride_28, pair_pitch_28);
    float _S2961 = 0.48860251903533936f * dot_0(_S2960, _S2939);
    float3  temp_264 = make_float3 (pSH4_29) * _S2939;
    float _S2962 = dot_0(temp_264, temp_264);
    if((F32_isfinite((_S2962))))
    {
        _S2941 = _S2962 != 0.0f;
    }
    else
    {
        _S2941 = false;
    }
    if(_S2941)
    {
        float3  * _S2963 = v_coeffs_37 + int(3);
        float _S2964 = atomicAdd(&(_S2963->x), temp_264.x);
        float _S2965 = atomicAdd(&(_S2963->y), temp_264.y);
        float _S2966 = atomicAdd(&(_S2963->z), temp_264.z);
    }
    float3  temp_265 = make_float3 (pSH5_29) * _S2939;
    float _S2967 = dot_0(temp_265, temp_265);
    if((F32_isfinite((_S2967))))
    {
        _S2941 = _S2967 != 0.0f;
    }
    else
    {
        _S2941 = false;
    }
    if(_S2941)
    {
        float3  * _S2968 = v_coeffs_37 + int(4);
        float _S2969 = atomicAdd(&(_S2968->x), temp_265.x);
        float _S2970 = atomicAdd(&(_S2968->y), temp_265.y);
        float _S2971 = atomicAdd(&(_S2968->z), temp_265.z);
    }
    float3  temp_266 = make_float3 (pSH6_32) * _S2939;
    float _S2972 = dot_0(temp_266, temp_266);
    if((F32_isfinite((_S2972))))
    {
        _S2941 = _S2972 != 0.0f;
    }
    else
    {
        _S2941 = false;
    }
    if(_S2941)
    {
        float3  * _S2973 = v_coeffs_37 + int(5);
        float _S2974 = atomicAdd(&(_S2973->x), temp_266.x);
        float _S2975 = atomicAdd(&(_S2973->y), temp_266.y);
        float _S2976 = atomicAdd(&(_S2973->z), temp_266.z);
    }
    float3  temp_267 = make_float3 (pSH7_29) * _S2939;
    float _S2977 = dot_0(temp_267, temp_267);
    if((F32_isfinite((_S2977))))
    {
        _S2941 = _S2977 != 0.0f;
    }
    else
    {
        _S2941 = false;
    }
    if(_S2941)
    {
        float3  * _S2978 = v_coeffs_37 + int(6);
        float _S2979 = atomicAdd(&(_S2978->x), temp_267.x);
        float _S2980 = atomicAdd(&(_S2978->y), temp_267.y);
        float _S2981 = atomicAdd(&(_S2978->z), temp_267.z);
    }
    float3  temp_268 = make_float3 (pSH8_29) * _S2939;
    float _S2982 = dot_0(temp_268, temp_268);
    if((F32_isfinite((_S2982))))
    {
        _S2941 = _S2982 != 0.0f;
    }
    else
    {
        _S2941 = false;
    }
    if(_S2941)
    {
        float3  * _S2983 = v_coeffs_37 + int(7);
        float _S2984 = atomicAdd(&(_S2983->x), temp_268.x);
        float _S2985 = atomicAdd(&(_S2983->y), temp_268.y);
        float _S2986 = atomicAdd(&(_S2983->z), temp_268.z);
    }
    float fC1_y_13 = -2.0f * y_46;
    float fS1_x_13 = 2.0f * y_46;
    float pSH6_z_17 = 1.89234936237335205f * z_47;
    float pSH7_z_15 = -1.09254848957061768f * x_50;
    float pSH5_z_15 = -1.09254848957061768f * y_46;
    float pSH8_x_21 = 0.54627424478530884f * _S2916;
    float pSH8_y_15 = 0.54627424478530884f * fC1_y_13;
    float pSH4_x_15 = 0.54627424478530884f * fS1_x_13;
    float3  _S2987 = _sh_load_q16_0(packed_28, bounds_28, base_28, int(3), bounds_stride_28, pair_pitch_28);
    float3  _S2988 = make_float3 (pSH4_x_15) * _S2987;
    float3  _S2989 = _sh_load_q16_0(packed_28, bounds_28, base_28, int(7), bounds_stride_28, pair_pitch_28);
    float3  _S2990 = _S2988 + make_float3 (pSH8_x_21) * _S2989;
    float3  _S2991 = _sh_load_q16_0(packed_28, bounds_28, base_28, int(6), bounds_stride_28, pair_pitch_28);
    float v_x_40 = _S2957 + dot_0(_S2939, _S2990 + make_float3 (fTmp0B_36) * _S2991);
    float3  _S2992 = _sh_load_q16_0(packed_28, bounds_28, base_28, int(3), bounds_stride_28, pair_pitch_28);
    float3  _S2993 = make_float3 (pSH8_x_21) * _S2992;
    float3  _S2994 = _sh_load_q16_0(packed_28, bounds_28, base_28, int(7), bounds_stride_28, pair_pitch_28);
    float3  _S2995 = _S2993 + make_float3 (pSH8_y_15) * _S2994;
    float3  _S2996 = _sh_load_q16_0(packed_28, bounds_28, base_28, int(4), bounds_stride_28, pair_pitch_28);
    float v_y_40 = _S2959 + dot_0(_S2939, _S2995 + make_float3 (fTmp0B_36) * _S2996);
    float3  _S2997 = _sh_load_q16_0(packed_28, bounds_28, base_28, int(5), bounds_stride_28, pair_pitch_28);
    float3  _S2998 = make_float3 (pSH6_z_17) * _S2997;
    float3  _S2999 = _sh_load_q16_0(packed_28, bounds_28, base_28, int(6), bounds_stride_28, pair_pitch_28);
    float3  _S3000 = _S2998 + make_float3 (pSH7_z_15) * _S2999;
    float3  _S3001 = _sh_load_q16_0(packed_28, bounds_28, base_28, int(4), bounds_stride_28, pair_pitch_28);
    float v_z_31 = _S2961 + dot_0(_S2939, _S3000 + make_float3 (pSH5_z_15) * _S3001);
    float3  temp_269 = make_float3 (pSH9_18) * _S2939;
    float _S3002 = dot_0(temp_269, temp_269);
    if((F32_isfinite((_S3002))))
    {
        _S2941 = _S3002 != 0.0f;
    }
    else
    {
        _S2941 = false;
    }
    if(_S2941)
    {
        float3  * _S3003 = v_coeffs_37 + int(8);
        float _S3004 = atomicAdd(&(_S3003->x), temp_269.x);
        float _S3005 = atomicAdd(&(_S3003->y), temp_269.y);
        float _S3006 = atomicAdd(&(_S3003->z), temp_269.z);
    }
    float3  temp_270 = make_float3 (pSH10_18) * _S2939;
    float _S3007 = dot_0(temp_270, temp_270);
    if((F32_isfinite((_S3007))))
    {
        _S2941 = _S3007 != 0.0f;
    }
    else
    {
        _S2941 = false;
    }
    if(_S2941)
    {
        float3  * _S3008 = v_coeffs_37 + int(9);
        float _S3009 = atomicAdd(&(_S3008->x), temp_270.x);
        float _S3010 = atomicAdd(&(_S3008->y), temp_270.y);
        float _S3011 = atomicAdd(&(_S3008->z), temp_270.z);
    }
    float3  temp_271 = make_float3 (pSH11_18) * _S2939;
    float _S3012 = dot_0(temp_271, temp_271);
    if((F32_isfinite((_S3012))))
    {
        _S2941 = _S3012 != 0.0f;
    }
    else
    {
        _S2941 = false;
    }
    if(_S2941)
    {
        float3  * _S3013 = v_coeffs_37 + int(10);
        float _S3014 = atomicAdd(&(_S3013->x), temp_271.x);
        float _S3015 = atomicAdd(&(_S3013->y), temp_271.y);
        float _S3016 = atomicAdd(&(_S3013->z), temp_271.z);
    }
    float3  temp_272 = make_float3 (pSH12_21) * _S2939;
    float _S3017 = dot_0(temp_272, temp_272);
    if((F32_isfinite((_S3017))))
    {
        _S2941 = _S3017 != 0.0f;
    }
    else
    {
        _S2941 = false;
    }
    if(_S2941)
    {
        float3  * _S3018 = v_coeffs_37 + int(11);
        float _S3019 = atomicAdd(&(_S3018->x), temp_272.x);
        float _S3020 = atomicAdd(&(_S3018->y), temp_272.y);
        float _S3021 = atomicAdd(&(_S3018->z), temp_272.z);
    }
    float3  temp_273 = make_float3 (pSH13_18) * _S2939;
    float _S3022 = dot_0(temp_273, temp_273);
    if((F32_isfinite((_S3022))))
    {
        _S2941 = _S3022 != 0.0f;
    }
    else
    {
        _S2941 = false;
    }
    if(_S2941)
    {
        float3  * _S3023 = v_coeffs_37 + int(12);
        float _S3024 = atomicAdd(&(_S3023->x), temp_273.x);
        float _S3025 = atomicAdd(&(_S3023->y), temp_273.y);
        float _S3026 = atomicAdd(&(_S3023->z), temp_273.z);
    }
    float3  temp_274 = make_float3 (pSH14_18) * _S2939;
    float _S3027 = dot_0(temp_274, temp_274);
    if((F32_isfinite((_S3027))))
    {
        _S2941 = _S3027 != 0.0f;
    }
    else
    {
        _S2941 = false;
    }
    if(_S2941)
    {
        float3  * _S3028 = v_coeffs_37 + int(13);
        float _S3029 = atomicAdd(&(_S3028->x), temp_274.x);
        float _S3030 = atomicAdd(&(_S3028->y), temp_274.y);
        float _S3031 = atomicAdd(&(_S3028->z), temp_274.z);
    }
    float3  temp_275 = make_float3 (pSH15_18) * _S2939;
    float _S3032 = dot_0(temp_275, temp_275);
    if((F32_isfinite((_S3032))))
    {
        _S2941 = _S3032 != 0.0f;
    }
    else
    {
        _S2941 = false;
    }
    if(_S2941)
    {
        float3  * _S3033 = v_coeffs_37 + int(14);
        float _S3034 = atomicAdd(&(_S3033->x), temp_275.x);
        float _S3035 = atomicAdd(&(_S3033->y), temp_275.y);
        float _S3036 = atomicAdd(&(_S3033->z), temp_275.z);
    }
    float fTmp0C_z_13 = -4.57045793533325195f * z_47;
    float _S3037 = x_50 * _S2916;
    float _S3038 = y_46 * _S2916;
    float pSH12_z_11 = 5.59764480590820312f * z2_23 - 1.11952900886535645f;
    float pSH13_z_9 = fTmp0C_z_13 * x_50;
    float pSH11_z_9 = fTmp0C_z_13 * y_46;
    float pSH14_x_13 = fTmp1B_23 * _S2916;
    float pSH14_y_9 = fTmp1B_23 * fC1_y_13;
    float pSH14_z_9 = 1.44530570507049561f * fC1_23;
    float pSH10_x_9 = fTmp1B_23 * fS1_x_13;
    float pSH10_z_9 = 1.44530570507049561f * fS1_23;
    float pSH15_x_9 = -0.59004360437393188f * (fC1_23 + _S3037 - y_46 * fS1_x_13);
    float pSH15_y_9 = -0.59004360437393188f * (x_50 * fC1_y_13 - fS1_23 - _S3038);
    float pSH9_x_9 = -0.59004360437393188f * (fS1_23 + x_50 * fS1_x_13 + _S3038);
    float pSH9_y_9 = -0.59004360437393188f * (_S3037 + fC1_23 + y_46 * fC1_y_13);
    float3  _S3039 = _sh_load_q16_0(packed_28, bounds_28, base_28, int(8), bounds_stride_28, pair_pitch_28);
    float3  _S3040 = make_float3 (pSH9_x_9) * _S3039;
    float3  _S3041 = _sh_load_q16_0(packed_28, bounds_28, base_28, int(14), bounds_stride_28, pair_pitch_28);
    float3  _S3042 = _S3040 + make_float3 (pSH15_x_9) * _S3041;
    float3  _S3043 = _sh_load_q16_0(packed_28, bounds_28, base_28, int(9), bounds_stride_28, pair_pitch_28);
    float3  _S3044 = _S3042 + make_float3 (pSH10_x_9) * _S3043;
    float3  _S3045 = _sh_load_q16_0(packed_28, bounds_28, base_28, int(13), bounds_stride_28, pair_pitch_28);
    float3  _S3046 = _S3044 + make_float3 (pSH14_x_13) * _S3045;
    float3  _S3047 = _sh_load_q16_0(packed_28, bounds_28, base_28, int(12), bounds_stride_28, pair_pitch_28);
    float v_x_41 = v_x_40 + dot_0(_S2939, _S3046 + make_float3 (fTmp0C_23) * _S3047);
    float3  _S3048 = _sh_load_q16_0(packed_28, bounds_28, base_28, int(8), bounds_stride_28, pair_pitch_28);
    float3  _S3049 = make_float3 (pSH9_y_9) * _S3048;
    float3  _S3050 = _sh_load_q16_0(packed_28, bounds_28, base_28, int(14), bounds_stride_28, pair_pitch_28);
    float3  _S3051 = _S3049 + make_float3 (pSH15_y_9) * _S3050;
    float3  _S3052 = _sh_load_q16_0(packed_28, bounds_28, base_28, int(9), bounds_stride_28, pair_pitch_28);
    float3  _S3053 = _S3051 + make_float3 (pSH14_x_13) * _S3052;
    float3  _S3054 = _sh_load_q16_0(packed_28, bounds_28, base_28, int(13), bounds_stride_28, pair_pitch_28);
    float3  _S3055 = _S3053 + make_float3 (pSH14_y_9) * _S3054;
    float3  _S3056 = _sh_load_q16_0(packed_28, bounds_28, base_28, int(10), bounds_stride_28, pair_pitch_28);
    float v_y_41 = v_y_40 + dot_0(_S2939, _S3055 + make_float3 (fTmp0C_23) * _S3056);
    float3  _S3057 = _sh_load_q16_0(packed_28, bounds_28, base_28, int(11), bounds_stride_28, pair_pitch_28);
    float3  _S3058 = make_float3 (pSH12_z_11) * _S3057;
    float3  _S3059 = _sh_load_q16_0(packed_28, bounds_28, base_28, int(12), bounds_stride_28, pair_pitch_28);
    float3  _S3060 = _S3058 + make_float3 (pSH13_z_9) * _S3059;
    float3  _S3061 = _sh_load_q16_0(packed_28, bounds_28, base_28, int(10), bounds_stride_28, pair_pitch_28);
    float3  _S3062 = _S3060 + make_float3 (pSH11_z_9) * _S3061;
    float3  _S3063 = _sh_load_q16_0(packed_28, bounds_28, base_28, int(13), bounds_stride_28, pair_pitch_28);
    float3  _S3064 = _S3062 + make_float3 (pSH14_z_9) * _S3063;
    float3  _S3065 = _sh_load_q16_0(packed_28, bounds_28, base_28, int(9), bounds_stride_28, pair_pitch_28);
    float3  dir_n_29 = make_float3 (x_50, y_46, z_47);
    float3  v_dir_n_45 = make_float3 (v_x_41, v_y_41, v_z_31 + dot_0(_S2939, _S3064 + make_float3 (pSH10_z_9) * _S3065));
    float3  _S3066 = (v_dir_n_45 - make_float3 (dot_0(v_dir_n_45, dir_n_29)) * dir_n_29) * make_float3 (inv_norm_48);
    Matrix<float, 3, 3>  _S3067 = makeMatrix<float, 3, 3> (0.0f);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S3068;
    (&_S3068)->primal_0 = _S2905;
    (&_S3068)->differential_0 = _S3067;
    float3  _S3069 = make_float3 (0.0f);
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S3070;
    (&_S3070)->primal_0 = t_56;
    (&_S3070)->differential_0 = _S3069;
    s_bwd_prop_mul_0(&_S3068, &_S3070, _S3066);
    Matrix<float, 3, 3>  _S3071 = transpose_0(_S3068.differential_0);
    *v_mean_37 = *v_mean_37 + _S3066;
    *v_R_37 = *v_R_37 + _S3071;
    *v_t_37 = *v_t_37 + _S3070.differential_0;
    return;
}

inline __device__ float3  sh4_to_color_q16(float3  mean_57, Matrix<float, 3, 3>  R_57, float3  t_57, float3  coeff_dc_62, ushort * packed_29, float2  * bounds_29, longlong base_29, longlong bounds_stride_29, longlong pair_pitch_29)
{
    float3  _S3072 = mean_57 + mul_0(transpose_0(R_57), t_57);
    float3  colors_76 = make_float3 (0.282094806432724f) * coeff_dc_62;
    float _S3073 = _S3072.x;
    float _S3074 = _S3072.y;
    float _S3075 = _S3072.z;
    float inv_norm_49 = (F32_rsqrt((_S3073 * _S3073 + _S3074 * _S3074 + _S3075 * _S3075)));
    float x_51 = _S3073 * inv_norm_49;
    float y_47 = _S3074 * inv_norm_49;
    float z_48 = _S3075 * inv_norm_49;
    float _S3076 = - y_47;
    float3  _S3077 = _sh_load_q16_0(packed_29, bounds_29, base_29, int(0), bounds_stride_29, pair_pitch_29);
    float3  _S3078 = make_float3 (_S3076) * _S3077;
    float3  _S3079 = _sh_load_q16_0(packed_29, bounds_29, base_29, int(1), bounds_stride_29, pair_pitch_29);
    float3  _S3080 = _S3078 + make_float3 (z_48) * _S3079;
    float3  _S3081 = _sh_load_q16_0(packed_29, bounds_29, base_29, int(2), bounds_stride_29, pair_pitch_29);
    float3  colors_77 = colors_76 + make_float3 (0.48860251903533936f) * (_S3080 - make_float3 (x_51) * _S3081);
    float z2_24 = z_48 * z_48;
    float fTmp0B_37 = -1.09254848957061768f * z_48;
    float fC1_24 = x_51 * x_51 - y_47 * y_47;
    float fS1_24 = 2.0f * x_51 * y_47;
    float pSH6_33 = 0.94617468118667603f * z2_24 - 0.31539157032966614f;
    float pSH7_30 = fTmp0B_37 * x_51;
    float pSH5_30 = fTmp0B_37 * y_47;
    float pSH8_30 = 0.54627424478530884f * fC1_24;
    float pSH4_30 = 0.54627424478530884f * fS1_24;
    float3  _S3082 = _sh_load_q16_0(packed_29, bounds_29, base_29, int(3), bounds_stride_29, pair_pitch_29);
    float3  _S3083 = make_float3 (pSH4_30) * _S3082;
    float3  _S3084 = _sh_load_q16_0(packed_29, bounds_29, base_29, int(4), bounds_stride_29, pair_pitch_29);
    float3  _S3085 = _S3083 + make_float3 (pSH5_30) * _S3084;
    float3  _S3086 = _sh_load_q16_0(packed_29, bounds_29, base_29, int(5), bounds_stride_29, pair_pitch_29);
    float3  _S3087 = _S3085 + make_float3 (pSH6_33) * _S3086;
    float3  _S3088 = _sh_load_q16_0(packed_29, bounds_29, base_29, int(6), bounds_stride_29, pair_pitch_29);
    float3  _S3089 = _S3087 + make_float3 (pSH7_30) * _S3088;
    float3  _S3090 = _sh_load_q16_0(packed_29, bounds_29, base_29, int(7), bounds_stride_29, pair_pitch_29);
    float3  colors_78 = colors_77 + (_S3089 + make_float3 (pSH8_30) * _S3090);
    float fTmp0C_24 = -2.28522896766662598f * z2_24 + 0.4570457935333252f;
    float fTmp1B_24 = 1.44530570507049561f * z_48;
    float fC2_11 = x_51 * fC1_24 - y_47 * fS1_24;
    float fS2_11 = x_51 * fS1_24 + y_47 * fC1_24;
    float pSH12_22 = z_48 * (1.86588168144226074f * z2_24 - 1.11952900886535645f);
    float pSH13_19 = fTmp0C_24 * x_51;
    float pSH11_19 = fTmp0C_24 * y_47;
    float pSH14_19 = fTmp1B_24 * fC1_24;
    float pSH10_19 = fTmp1B_24 * fS1_24;
    float pSH15_19 = -0.59004360437393188f * fC2_11;
    float pSH9_19 = -0.59004360437393188f * fS2_11;
    float3  _S3091 = _sh_load_q16_0(packed_29, bounds_29, base_29, int(8), bounds_stride_29, pair_pitch_29);
    float3  _S3092 = make_float3 (pSH9_19) * _S3091;
    float3  _S3093 = _sh_load_q16_0(packed_29, bounds_29, base_29, int(9), bounds_stride_29, pair_pitch_29);
    float3  _S3094 = _S3092 + make_float3 (pSH10_19) * _S3093;
    float3  _S3095 = _sh_load_q16_0(packed_29, bounds_29, base_29, int(10), bounds_stride_29, pair_pitch_29);
    float3  _S3096 = _S3094 + make_float3 (pSH11_19) * _S3095;
    float3  _S3097 = _sh_load_q16_0(packed_29, bounds_29, base_29, int(11), bounds_stride_29, pair_pitch_29);
    float3  _S3098 = _S3096 + make_float3 (pSH12_22) * _S3097;
    float3  _S3099 = _sh_load_q16_0(packed_29, bounds_29, base_29, int(12), bounds_stride_29, pair_pitch_29);
    float3  _S3100 = _S3098 + make_float3 (pSH13_19) * _S3099;
    float3  _S3101 = _sh_load_q16_0(packed_29, bounds_29, base_29, int(13), bounds_stride_29, pair_pitch_29);
    float3  _S3102 = _S3100 + make_float3 (pSH14_19) * _S3101;
    float3  _S3103 = _sh_load_q16_0(packed_29, bounds_29, base_29, int(14), bounds_stride_29, pair_pitch_29);
    float3  colors_79 = colors_78 + (_S3102 + make_float3 (pSH15_19) * _S3103);
    float fTmp0D_11 = z_48 * (-4.68332576751708984f * z2_24 + 2.00713968276977539f);
    float fTmp1C_11 = 3.31161141395568848f * z2_24 - 0.47308734059333801f;
    float fTmp2B_11 = -1.77013075351715088f * z_48;
    float pSH20_12 = 1.9843134880065918f * z_48 * pSH12_22 - 1.00623059272766113f * pSH6_33;
    float pSH21_8 = fTmp0D_11 * x_51;
    float pSH19_8 = fTmp0D_11 * y_47;
    float pSH22_8 = fTmp1C_11 * fC1_24;
    float pSH18_8 = fTmp1C_11 * fS1_24;
    float pSH23_8 = fTmp2B_11 * fC2_11;
    float pSH17_8 = fTmp2B_11 * fS2_11;
    float pSH24_8 = 0.62583571672439575f * (x_51 * fC2_11 - y_47 * fS2_11);
    float pSH16_8 = 0.62583571672439575f * (x_51 * fS2_11 + y_47 * fC2_11);
    float3  _S3104 = _sh_load_q16_0(packed_29, bounds_29, base_29, int(15), bounds_stride_29, pair_pitch_29);
    float3  _S3105 = make_float3 (pSH16_8) * _S3104;
    float3  _S3106 = _sh_load_q16_0(packed_29, bounds_29, base_29, int(16), bounds_stride_29, pair_pitch_29);
    float3  _S3107 = _S3105 + make_float3 (pSH17_8) * _S3106;
    float3  _S3108 = _sh_load_q16_0(packed_29, bounds_29, base_29, int(17), bounds_stride_29, pair_pitch_29);
    float3  _S3109 = _S3107 + make_float3 (pSH18_8) * _S3108;
    float3  _S3110 = _sh_load_q16_0(packed_29, bounds_29, base_29, int(18), bounds_stride_29, pair_pitch_29);
    float3  _S3111 = _S3109 + make_float3 (pSH19_8) * _S3110;
    float3  _S3112 = _sh_load_q16_0(packed_29, bounds_29, base_29, int(19), bounds_stride_29, pair_pitch_29);
    float3  _S3113 = _S3111 + make_float3 (pSH20_12) * _S3112;
    float3  _S3114 = _sh_load_q16_0(packed_29, bounds_29, base_29, int(20), bounds_stride_29, pair_pitch_29);
    float3  _S3115 = _S3113 + make_float3 (pSH21_8) * _S3114;
    float3  _S3116 = _sh_load_q16_0(packed_29, bounds_29, base_29, int(21), bounds_stride_29, pair_pitch_29);
    float3  _S3117 = _S3115 + make_float3 (pSH22_8) * _S3116;
    float3  _S3118 = _sh_load_q16_0(packed_29, bounds_29, base_29, int(22), bounds_stride_29, pair_pitch_29);
    float3  _S3119 = _S3117 + make_float3 (pSH23_8) * _S3118;
    float3  _S3120 = _sh_load_q16_0(packed_29, bounds_29, base_29, int(23), bounds_stride_29, pair_pitch_29);
    return max_0(colors_79 + (_S3119 + make_float3 (pSH24_8) * _S3120) + make_float3 (0.5f), make_float3 (0.0f));
}

inline __device__ void sh4_to_color_q16_vjp_inplace(float3  mean_58, Matrix<float, 3, 3>  R_58, float3  t_58, float3  coeff_dc_63, ushort * packed_30, float2  * bounds_30, longlong base_30, longlong bounds_stride_30, longlong pair_pitch_30, float3  v_colors_39, float3  * v_coeff_dc_38, float3  * v_coeffs_38, float3  * v_mean_38, Matrix<float, 3, 3>  * v_R_38, float3  * v_t_38)
{
    Matrix<float, 3, 3>  _S3121 = transpose_0(R_58);
    float3  _S3122 = mean_58 + mul_0(_S3121, t_58);
    float3  colors_80 = make_float3 (0.282094806432724f) * coeff_dc_63;
    float _S3123 = _S3122.x;
    float _S3124 = _S3122.y;
    float _S3125 = _S3122.z;
    float inv_norm_50 = (F32_rsqrt((_S3123 * _S3123 + _S3124 * _S3124 + _S3125 * _S3125)));
    float x_52 = _S3123 * inv_norm_50;
    float y_48 = _S3124 * inv_norm_50;
    float z_49 = _S3125 * inv_norm_50;
    float _S3126 = - y_48;
    float3  _S3127 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(0), bounds_stride_30, pair_pitch_30);
    float3  _S3128 = make_float3 (_S3126) * _S3127;
    float3  _S3129 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(1), bounds_stride_30, pair_pitch_30);
    float3  _S3130 = _S3128 + make_float3 (z_49) * _S3129;
    float3  _S3131 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(2), bounds_stride_30, pair_pitch_30);
    float3  colors_81 = colors_80 + make_float3 (0.48860251903533936f) * (_S3130 - make_float3 (x_52) * _S3131);
    float z2_25 = z_49 * z_49;
    float fTmp0B_38 = -1.09254848957061768f * z_49;
    float fC1_25 = x_52 * x_52 - y_48 * y_48;
    float _S3132 = 2.0f * x_52;
    float fS1_25 = _S3132 * y_48;
    float pSH6_34 = 0.94617468118667603f * z2_25 - 0.31539157032966614f;
    float pSH7_31 = fTmp0B_38 * x_52;
    float pSH5_31 = fTmp0B_38 * y_48;
    float pSH8_31 = 0.54627424478530884f * fC1_25;
    float pSH4_31 = 0.54627424478530884f * fS1_25;
    float3  _S3133 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(3), bounds_stride_30, pair_pitch_30);
    float3  _S3134 = make_float3 (pSH4_31) * _S3133;
    float3  _S3135 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(4), bounds_stride_30, pair_pitch_30);
    float3  _S3136 = _S3134 + make_float3 (pSH5_31) * _S3135;
    float3  _S3137 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(5), bounds_stride_30, pair_pitch_30);
    float3  _S3138 = _S3136 + make_float3 (pSH6_34) * _S3137;
    float3  _S3139 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(6), bounds_stride_30, pair_pitch_30);
    float3  _S3140 = _S3138 + make_float3 (pSH7_31) * _S3139;
    float3  _S3141 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(7), bounds_stride_30, pair_pitch_30);
    float3  colors_82 = colors_81 + (_S3140 + make_float3 (pSH8_31) * _S3141);
    float fTmp0C_25 = -2.28522896766662598f * z2_25 + 0.4570457935333252f;
    float fTmp1B_25 = 1.44530570507049561f * z_49;
    float fC2_12 = x_52 * fC1_25 - y_48 * fS1_25;
    float fS2_12 = x_52 * fS1_25 + y_48 * fC1_25;
    float pSH12_23 = z_49 * (1.86588168144226074f * z2_25 - 1.11952900886535645f);
    float pSH13_20 = fTmp0C_25 * x_52;
    float pSH11_20 = fTmp0C_25 * y_48;
    float pSH14_20 = fTmp1B_25 * fC1_25;
    float pSH10_20 = fTmp1B_25 * fS1_25;
    float pSH15_20 = -0.59004360437393188f * fC2_12;
    float pSH9_20 = -0.59004360437393188f * fS2_12;
    float3  _S3142 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(8), bounds_stride_30, pair_pitch_30);
    float3  _S3143 = make_float3 (pSH9_20) * _S3142;
    float3  _S3144 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(9), bounds_stride_30, pair_pitch_30);
    float3  _S3145 = _S3143 + make_float3 (pSH10_20) * _S3144;
    float3  _S3146 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(10), bounds_stride_30, pair_pitch_30);
    float3  _S3147 = _S3145 + make_float3 (pSH11_20) * _S3146;
    float3  _S3148 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(11), bounds_stride_30, pair_pitch_30);
    float3  _S3149 = _S3147 + make_float3 (pSH12_23) * _S3148;
    float3  _S3150 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(12), bounds_stride_30, pair_pitch_30);
    float3  _S3151 = _S3149 + make_float3 (pSH13_20) * _S3150;
    float3  _S3152 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(13), bounds_stride_30, pair_pitch_30);
    float3  _S3153 = _S3151 + make_float3 (pSH14_20) * _S3152;
    float3  _S3154 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(14), bounds_stride_30, pair_pitch_30);
    float3  colors_83 = colors_82 + (_S3153 + make_float3 (pSH15_20) * _S3154);
    float fTmp0D_12 = z_49 * (-4.68332576751708984f * z2_25 + 2.00713968276977539f);
    float fTmp1C_12 = 3.31161141395568848f * z2_25 - 0.47308734059333801f;
    float fTmp2B_12 = -1.77013075351715088f * z_49;
    float _S3155 = 1.9843134880065918f * z_49 * pSH12_23;
    float pSH20_13 = _S3155 - 1.00623059272766113f * pSH6_34;
    float pSH21_9 = fTmp0D_12 * x_52;
    float pSH19_9 = fTmp0D_12 * y_48;
    float pSH22_9 = fTmp1C_12 * fC1_25;
    float pSH18_9 = fTmp1C_12 * fS1_25;
    float pSH23_9 = fTmp2B_12 * fC2_12;
    float pSH17_9 = fTmp2B_12 * fS2_12;
    float pSH24_9 = 0.62583571672439575f * (x_52 * fC2_12 - y_48 * fS2_12);
    float pSH16_9 = 0.62583571672439575f * (x_52 * fS2_12 + y_48 * fC2_12);
    float3  _S3156 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(15), bounds_stride_30, pair_pitch_30);
    float3  _S3157 = make_float3 (pSH16_9) * _S3156;
    float3  _S3158 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(16), bounds_stride_30, pair_pitch_30);
    float3  _S3159 = _S3157 + make_float3 (pSH17_9) * _S3158;
    float3  _S3160 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(17), bounds_stride_30, pair_pitch_30);
    float3  _S3161 = _S3159 + make_float3 (pSH18_9) * _S3160;
    float3  _S3162 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(18), bounds_stride_30, pair_pitch_30);
    float3  _S3163 = _S3161 + make_float3 (pSH19_9) * _S3162;
    float3  _S3164 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(19), bounds_stride_30, pair_pitch_30);
    float3  _S3165 = _S3163 + make_float3 (pSH20_13) * _S3164;
    float3  _S3166 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(20), bounds_stride_30, pair_pitch_30);
    float3  _S3167 = _S3165 + make_float3 (pSH21_9) * _S3166;
    float3  _S3168 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(21), bounds_stride_30, pair_pitch_30);
    float3  _S3169 = _S3167 + make_float3 (pSH22_9) * _S3168;
    float3  _S3170 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(22), bounds_stride_30, pair_pitch_30);
    float3  _S3171 = _S3169 + make_float3 (pSH23_9) * _S3170;
    float3  _S3172 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(23), bounds_stride_30, pair_pitch_30);
    float3  colors_84 = colors_83 + (_S3171 + make_float3 (pSH24_9) * _S3172);
    float3  _S3173 = v_colors_39 * make_float3 (float((colors_84.x) >= -0.5f), float((colors_84.y) >= -0.5f), float((colors_84.z) >= -0.5f));
    *v_coeff_dc_38 = *v_coeff_dc_38 + make_float3 (0.282094806432724f) * _S3173;
    float3  * _S3174 = v_coeffs_38 + int(0);
    *_S3174 = *_S3174 + make_float3 (-0.48860251903533936f * y_48) * _S3173;
    float3  * _S3175 = v_coeffs_38 + int(1);
    *_S3175 = *_S3175 + make_float3 (0.48860251903533936f * z_49) * _S3173;
    float3  * _S3176 = v_coeffs_38 + int(2);
    *_S3176 = *_S3176 + make_float3 (-0.48860251903533936f * x_52) * _S3173;
    float3  _S3177 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(2), bounds_stride_30, pair_pitch_30);
    float _S3178 = -0.48860251903533936f * dot_0(_S3177, _S3173);
    float3  _S3179 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(0), bounds_stride_30, pair_pitch_30);
    float _S3180 = -0.48860251903533936f * dot_0(_S3179, _S3173);
    float3  _S3181 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(1), bounds_stride_30, pair_pitch_30);
    float _S3182 = 0.48860251903533936f * dot_0(_S3181, _S3173);
    float3  * _S3183 = v_coeffs_38 + int(3);
    *_S3183 = *_S3183 + make_float3 (pSH4_31) * _S3173;
    float3  * _S3184 = v_coeffs_38 + int(4);
    *_S3184 = *_S3184 + make_float3 (pSH5_31) * _S3173;
    float3  * _S3185 = v_coeffs_38 + int(5);
    *_S3185 = *_S3185 + make_float3 (pSH6_34) * _S3173;
    float3  * _S3186 = v_coeffs_38 + int(6);
    *_S3186 = *_S3186 + make_float3 (pSH7_31) * _S3173;
    float3  * _S3187 = v_coeffs_38 + int(7);
    *_S3187 = *_S3187 + make_float3 (pSH8_31) * _S3173;
    float fC1_y_14 = -2.0f * y_48;
    float fS1_x_14 = 2.0f * y_48;
    float pSH6_z_18 = 1.89234936237335205f * z_49;
    float pSH7_z_16 = -1.09254848957061768f * x_52;
    float pSH5_z_16 = -1.09254848957061768f * y_48;
    float pSH8_x_22 = 0.54627424478530884f * _S3132;
    float pSH8_y_16 = 0.54627424478530884f * fC1_y_14;
    float pSH4_x_16 = 0.54627424478530884f * fS1_x_14;
    float3  _S3188 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(3), bounds_stride_30, pair_pitch_30);
    float3  _S3189 = make_float3 (pSH4_x_16) * _S3188;
    float3  _S3190 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(7), bounds_stride_30, pair_pitch_30);
    float3  _S3191 = _S3189 + make_float3 (pSH8_x_22) * _S3190;
    float3  _S3192 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(6), bounds_stride_30, pair_pitch_30);
    float v_x_42 = _S3178 + dot_0(_S3173, _S3191 + make_float3 (fTmp0B_38) * _S3192);
    float3  _S3193 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(3), bounds_stride_30, pair_pitch_30);
    float3  _S3194 = make_float3 (pSH8_x_22) * _S3193;
    float3  _S3195 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(7), bounds_stride_30, pair_pitch_30);
    float3  _S3196 = _S3194 + make_float3 (pSH8_y_16) * _S3195;
    float3  _S3197 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(4), bounds_stride_30, pair_pitch_30);
    float v_y_42 = _S3180 + dot_0(_S3173, _S3196 + make_float3 (fTmp0B_38) * _S3197);
    float3  _S3198 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(5), bounds_stride_30, pair_pitch_30);
    float3  _S3199 = make_float3 (pSH6_z_18) * _S3198;
    float3  _S3200 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(6), bounds_stride_30, pair_pitch_30);
    float3  _S3201 = _S3199 + make_float3 (pSH7_z_16) * _S3200;
    float3  _S3202 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(4), bounds_stride_30, pair_pitch_30);
    float v_z_32 = _S3182 + dot_0(_S3173, _S3201 + make_float3 (pSH5_z_16) * _S3202);
    float3  * _S3203 = v_coeffs_38 + int(8);
    *_S3203 = *_S3203 + make_float3 (pSH9_20) * _S3173;
    float3  * _S3204 = v_coeffs_38 + int(9);
    *_S3204 = *_S3204 + make_float3 (pSH10_20) * _S3173;
    float3  * _S3205 = v_coeffs_38 + int(10);
    *_S3205 = *_S3205 + make_float3 (pSH11_20) * _S3173;
    float3  * _S3206 = v_coeffs_38 + int(11);
    *_S3206 = *_S3206 + make_float3 (pSH12_23) * _S3173;
    float3  * _S3207 = v_coeffs_38 + int(12);
    *_S3207 = *_S3207 + make_float3 (pSH13_20) * _S3173;
    float3  * _S3208 = v_coeffs_38 + int(13);
    *_S3208 = *_S3208 + make_float3 (pSH14_20) * _S3173;
    float3  * _S3209 = v_coeffs_38 + int(14);
    *_S3209 = *_S3209 + make_float3 (pSH15_20) * _S3173;
    float fTmp0C_z_14 = -4.57045793533325195f * z_49;
    float _S3210 = x_52 * _S3132;
    float fC2_x_6 = fC1_25 + _S3210 - y_48 * fS1_x_14;
    float _S3211 = y_48 * _S3132;
    float fC2_y_6 = x_52 * fC1_y_14 - fS1_25 - _S3211;
    float fS2_x_6 = fS1_25 + x_52 * fS1_x_14 + _S3211;
    float fS2_y_6 = _S3210 + fC1_25 + y_48 * fC1_y_14;
    float pSH12_z_12 = 5.59764480590820312f * z2_25 - 1.11952900886535645f;
    float pSH13_z_10 = fTmp0C_z_14 * x_52;
    float pSH11_z_10 = fTmp0C_z_14 * y_48;
    float pSH14_x_14 = fTmp1B_25 * _S3132;
    float pSH14_y_10 = fTmp1B_25 * fC1_y_14;
    float pSH14_z_10 = 1.44530570507049561f * fC1_25;
    float pSH10_x_10 = fTmp1B_25 * fS1_x_14;
    float pSH10_z_10 = 1.44530570507049561f * fS1_25;
    float pSH15_x_10 = -0.59004360437393188f * fC2_x_6;
    float pSH15_y_10 = -0.59004360437393188f * fC2_y_6;
    float pSH9_x_10 = -0.59004360437393188f * fS2_x_6;
    float pSH9_y_10 = -0.59004360437393188f * fS2_y_6;
    float3  _S3212 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(8), bounds_stride_30, pair_pitch_30);
    float3  _S3213 = make_float3 (pSH9_x_10) * _S3212;
    float3  _S3214 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(14), bounds_stride_30, pair_pitch_30);
    float3  _S3215 = _S3213 + make_float3 (pSH15_x_10) * _S3214;
    float3  _S3216 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(9), bounds_stride_30, pair_pitch_30);
    float3  _S3217 = _S3215 + make_float3 (pSH10_x_10) * _S3216;
    float3  _S3218 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(13), bounds_stride_30, pair_pitch_30);
    float3  _S3219 = _S3217 + make_float3 (pSH14_x_14) * _S3218;
    float3  _S3220 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(12), bounds_stride_30, pair_pitch_30);
    float v_x_43 = v_x_42 + dot_0(_S3173, _S3219 + make_float3 (fTmp0C_25) * _S3220);
    float3  _S3221 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(8), bounds_stride_30, pair_pitch_30);
    float3  _S3222 = make_float3 (pSH9_y_10) * _S3221;
    float3  _S3223 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(14), bounds_stride_30, pair_pitch_30);
    float3  _S3224 = _S3222 + make_float3 (pSH15_y_10) * _S3223;
    float3  _S3225 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(9), bounds_stride_30, pair_pitch_30);
    float3  _S3226 = _S3224 + make_float3 (pSH14_x_14) * _S3225;
    float3  _S3227 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(13), bounds_stride_30, pair_pitch_30);
    float3  _S3228 = _S3226 + make_float3 (pSH14_y_10) * _S3227;
    float3  _S3229 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(10), bounds_stride_30, pair_pitch_30);
    float v_y_43 = v_y_42 + dot_0(_S3173, _S3228 + make_float3 (fTmp0C_25) * _S3229);
    float3  _S3230 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(11), bounds_stride_30, pair_pitch_30);
    float3  _S3231 = make_float3 (pSH12_z_12) * _S3230;
    float3  _S3232 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(12), bounds_stride_30, pair_pitch_30);
    float3  _S3233 = _S3231 + make_float3 (pSH13_z_10) * _S3232;
    float3  _S3234 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(10), bounds_stride_30, pair_pitch_30);
    float3  _S3235 = _S3233 + make_float3 (pSH11_z_10) * _S3234;
    float3  _S3236 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(13), bounds_stride_30, pair_pitch_30);
    float3  _S3237 = _S3235 + make_float3 (pSH14_z_10) * _S3236;
    float3  _S3238 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(9), bounds_stride_30, pair_pitch_30);
    float v_z_33 = v_z_32 + dot_0(_S3173, _S3237 + make_float3 (pSH10_z_10) * _S3238);
    float pSH20_14 = _S3155 + -1.00623059272766113f * pSH6_34;
    float3  * _S3239 = v_coeffs_38 + int(15);
    *_S3239 = *_S3239 + make_float3 (pSH16_9) * _S3173;
    float3  * _S3240 = v_coeffs_38 + int(16);
    *_S3240 = *_S3240 + make_float3 (pSH17_9) * _S3173;
    float3  * _S3241 = v_coeffs_38 + int(17);
    *_S3241 = *_S3241 + make_float3 (pSH18_9) * _S3173;
    float3  * _S3242 = v_coeffs_38 + int(18);
    *_S3242 = *_S3242 + make_float3 (pSH19_9) * _S3173;
    float3  * _S3243 = v_coeffs_38 + int(19);
    *_S3243 = *_S3243 + make_float3 (pSH20_14) * _S3173;
    float3  * _S3244 = v_coeffs_38 + int(20);
    *_S3244 = *_S3244 + make_float3 (pSH21_9) * _S3173;
    float3  * _S3245 = v_coeffs_38 + int(21);
    *_S3245 = *_S3245 + make_float3 (pSH22_9) * _S3173;
    float3  * _S3246 = v_coeffs_38 + int(22);
    *_S3246 = *_S3246 + make_float3 (pSH23_9) * _S3173;
    float3  * _S3247 = v_coeffs_38 + int(23);
    *_S3247 = *_S3247 + make_float3 (pSH24_9) * _S3173;
    float fTmp0D_z_6 = -14.04997730255126953f * z2_25 + 2.00713968276977539f;
    float fTmp1C_z_6 = 6.62322282791137695f * z_49;
    float pSH20_z_4 = 1.9843134880065918f * (pSH12_23 + z_49 * pSH12_z_12) + -1.00623059272766113f * pSH6_z_18;
    float pSH21_z_4 = fTmp0D_z_6 * x_52;
    float pSH19_z_4 = fTmp0D_z_6 * y_48;
    float pSH22_x_6 = fTmp1C_12 * _S3132;
    float pSH22_y_4 = fTmp1C_12 * fC1_y_14;
    float pSH22_z_4 = fTmp1C_z_6 * fC1_25;
    float pSH18_x_4 = fTmp1C_12 * fS1_x_14;
    float pSH18_z_4 = fTmp1C_z_6 * fS1_25;
    float pSH23_x_4 = fTmp2B_12 * fC2_x_6;
    float pSH23_y_4 = fTmp2B_12 * fC2_y_6;
    float pSH23_z_4 = -1.77013075351715088f * fC2_12;
    float pSH17_x_4 = fTmp2B_12 * fS2_x_6;
    float pSH17_y_4 = fTmp2B_12 * fS2_y_6;
    float pSH17_z_4 = -1.77013075351715088f * fS2_12;
    float pSH24_x_4 = 0.62583571672439575f * (fC2_12 + x_52 * fC2_x_6 - y_48 * fS2_x_6);
    float pSH24_y_4 = 0.62583571672439575f * (x_52 * fC2_y_6 - fS2_12 - y_48 * fS2_y_6);
    float pSH16_x_4 = 0.62583571672439575f * (fS2_12 + y_48 * fC2_x_6 + x_52 * fS2_x_6);
    float pSH16_y_4 = 0.62583571672439575f * (x_52 * fS2_y_6 + fC2_12 + y_48 * fC2_y_6);
    float3  _S3248 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(15), bounds_stride_30, pair_pitch_30);
    float3  _S3249 = make_float3 (pSH16_x_4) * _S3248;
    float3  _S3250 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(23), bounds_stride_30, pair_pitch_30);
    float3  _S3251 = _S3249 + make_float3 (pSH24_x_4) * _S3250;
    float3  _S3252 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(16), bounds_stride_30, pair_pitch_30);
    float3  _S3253 = _S3251 + make_float3 (pSH17_x_4) * _S3252;
    float3  _S3254 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(22), bounds_stride_30, pair_pitch_30);
    float3  _S3255 = _S3253 + make_float3 (pSH23_x_4) * _S3254;
    float3  _S3256 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(17), bounds_stride_30, pair_pitch_30);
    float3  _S3257 = _S3255 + make_float3 (pSH18_x_4) * _S3256;
    float3  _S3258 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(21), bounds_stride_30, pair_pitch_30);
    float3  _S3259 = _S3257 + make_float3 (pSH22_x_6) * _S3258;
    float3  _S3260 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(20), bounds_stride_30, pair_pitch_30);
    float v_x_44 = v_x_43 + dot_0(_S3173, _S3259 + make_float3 (fTmp0D_12) * _S3260);
    float3  _S3261 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(15), bounds_stride_30, pair_pitch_30);
    float3  _S3262 = make_float3 (pSH16_y_4) * _S3261;
    float3  _S3263 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(23), bounds_stride_30, pair_pitch_30);
    float3  _S3264 = _S3262 + make_float3 (pSH24_y_4) * _S3263;
    float3  _S3265 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(16), bounds_stride_30, pair_pitch_30);
    float3  _S3266 = _S3264 + make_float3 (pSH17_y_4) * _S3265;
    float3  _S3267 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(22), bounds_stride_30, pair_pitch_30);
    float3  _S3268 = _S3266 + make_float3 (pSH23_y_4) * _S3267;
    float3  _S3269 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(17), bounds_stride_30, pair_pitch_30);
    float3  _S3270 = _S3268 + make_float3 (pSH22_x_6) * _S3269;
    float3  _S3271 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(21), bounds_stride_30, pair_pitch_30);
    float3  _S3272 = _S3270 + make_float3 (pSH22_y_4) * _S3271;
    float3  _S3273 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(18), bounds_stride_30, pair_pitch_30);
    float v_y_44 = v_y_43 + dot_0(_S3173, _S3272 + make_float3 (fTmp0D_12) * _S3273);
    float3  _S3274 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(19), bounds_stride_30, pair_pitch_30);
    float3  _S3275 = make_float3 (pSH20_z_4) * _S3274;
    float3  _S3276 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(20), bounds_stride_30, pair_pitch_30);
    float3  _S3277 = _S3275 + make_float3 (pSH21_z_4) * _S3276;
    float3  _S3278 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(18), bounds_stride_30, pair_pitch_30);
    float3  _S3279 = _S3277 + make_float3 (pSH19_z_4) * _S3278;
    float3  _S3280 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(21), bounds_stride_30, pair_pitch_30);
    float3  _S3281 = _S3279 + make_float3 (pSH22_z_4) * _S3280;
    float3  _S3282 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(17), bounds_stride_30, pair_pitch_30);
    float3  _S3283 = _S3281 + make_float3 (pSH18_z_4) * _S3282;
    float3  _S3284 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(22), bounds_stride_30, pair_pitch_30);
    float3  _S3285 = _S3283 + make_float3 (pSH23_z_4) * _S3284;
    float3  _S3286 = _sh_load_q16_0(packed_30, bounds_30, base_30, int(16), bounds_stride_30, pair_pitch_30);
    float3  dir_n_30 = make_float3 (x_52, y_48, z_49);
    float3  v_dir_n_46 = make_float3 (v_x_44, v_y_44, v_z_33 + dot_0(_S3173, _S3285 + make_float3 (pSH17_z_4) * _S3286));
    float3  _S3287 = (v_dir_n_46 - make_float3 (dot_0(v_dir_n_46, dir_n_30)) * dir_n_30) * make_float3 (inv_norm_50);
    Matrix<float, 3, 3>  _S3288 = makeMatrix<float, 3, 3> (0.0f);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S3289;
    (&_S3289)->primal_0 = _S3121;
    (&_S3289)->differential_0 = _S3288;
    float3  _S3290 = make_float3 (0.0f);
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S3291;
    (&_S3291)->primal_0 = t_58;
    (&_S3291)->differential_0 = _S3290;
    s_bwd_prop_mul_0(&_S3289, &_S3291, _S3287);
    Matrix<float, 3, 3>  _S3292 = transpose_0(_S3289.differential_0);
    *v_mean_38 = *v_mean_38 + _S3287;
    *v_R_38 = *v_R_38 + _S3292;
    *v_t_38 = *v_t_38 + _S3291.differential_0;
    return;
}

inline __device__ void sh4_to_color_q16_vjp_atomic(float3  mean_59, Matrix<float, 3, 3>  R_59, float3  t_59, float3  coeff_dc_64, ushort * packed_31, float2  * bounds_31, longlong base_31, longlong bounds_stride_31, longlong pair_pitch_31, float3  v_colors_40, float3  * v_coeff_dc_39, float3  * v_coeffs_39, float3  * v_mean_39, Matrix<float, 3, 3>  * v_R_39, float3  * v_t_39)
{
    Matrix<float, 3, 3>  _S3293 = transpose_0(R_59);
    float3  _S3294 = mean_59 + mul_0(_S3293, t_59);
    float3  colors_85 = make_float3 (0.282094806432724f) * coeff_dc_64;
    float _S3295 = _S3294.x;
    float _S3296 = _S3294.y;
    float _S3297 = _S3294.z;
    float inv_norm_51 = (F32_rsqrt((_S3295 * _S3295 + _S3296 * _S3296 + _S3297 * _S3297)));
    float x_53 = _S3295 * inv_norm_51;
    float y_49 = _S3296 * inv_norm_51;
    float z_50 = _S3297 * inv_norm_51;
    float _S3298 = - y_49;
    float3  _S3299 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(0), bounds_stride_31, pair_pitch_31);
    float3  _S3300 = make_float3 (_S3298) * _S3299;
    float3  _S3301 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(1), bounds_stride_31, pair_pitch_31);
    float3  _S3302 = _S3300 + make_float3 (z_50) * _S3301;
    float3  _S3303 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(2), bounds_stride_31, pair_pitch_31);
    float3  colors_86 = colors_85 + make_float3 (0.48860251903533936f) * (_S3302 - make_float3 (x_53) * _S3303);
    float z2_26 = z_50 * z_50;
    float fTmp0B_39 = -1.09254848957061768f * z_50;
    float fC1_26 = x_53 * x_53 - y_49 * y_49;
    float _S3304 = 2.0f * x_53;
    float fS1_26 = _S3304 * y_49;
    float pSH6_35 = 0.94617468118667603f * z2_26 - 0.31539157032966614f;
    float pSH7_32 = fTmp0B_39 * x_53;
    float pSH5_32 = fTmp0B_39 * y_49;
    float pSH8_32 = 0.54627424478530884f * fC1_26;
    float pSH4_32 = 0.54627424478530884f * fS1_26;
    float3  _S3305 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(3), bounds_stride_31, pair_pitch_31);
    float3  _S3306 = make_float3 (pSH4_32) * _S3305;
    float3  _S3307 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(4), bounds_stride_31, pair_pitch_31);
    float3  _S3308 = _S3306 + make_float3 (pSH5_32) * _S3307;
    float3  _S3309 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(5), bounds_stride_31, pair_pitch_31);
    float3  _S3310 = _S3308 + make_float3 (pSH6_35) * _S3309;
    float3  _S3311 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(6), bounds_stride_31, pair_pitch_31);
    float3  _S3312 = _S3310 + make_float3 (pSH7_32) * _S3311;
    float3  _S3313 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(7), bounds_stride_31, pair_pitch_31);
    float3  colors_87 = colors_86 + (_S3312 + make_float3 (pSH8_32) * _S3313);
    float fTmp0C_26 = -2.28522896766662598f * z2_26 + 0.4570457935333252f;
    float fTmp1B_26 = 1.44530570507049561f * z_50;
    float fC2_13 = x_53 * fC1_26 - y_49 * fS1_26;
    float fS2_13 = x_53 * fS1_26 + y_49 * fC1_26;
    float pSH12_24 = z_50 * (1.86588168144226074f * z2_26 - 1.11952900886535645f);
    float pSH13_21 = fTmp0C_26 * x_53;
    float pSH11_21 = fTmp0C_26 * y_49;
    float pSH14_21 = fTmp1B_26 * fC1_26;
    float pSH10_21 = fTmp1B_26 * fS1_26;
    float pSH15_21 = -0.59004360437393188f * fC2_13;
    float pSH9_21 = -0.59004360437393188f * fS2_13;
    float3  _S3314 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(8), bounds_stride_31, pair_pitch_31);
    float3  _S3315 = make_float3 (pSH9_21) * _S3314;
    float3  _S3316 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(9), bounds_stride_31, pair_pitch_31);
    float3  _S3317 = _S3315 + make_float3 (pSH10_21) * _S3316;
    float3  _S3318 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(10), bounds_stride_31, pair_pitch_31);
    float3  _S3319 = _S3317 + make_float3 (pSH11_21) * _S3318;
    float3  _S3320 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(11), bounds_stride_31, pair_pitch_31);
    float3  _S3321 = _S3319 + make_float3 (pSH12_24) * _S3320;
    float3  _S3322 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(12), bounds_stride_31, pair_pitch_31);
    float3  _S3323 = _S3321 + make_float3 (pSH13_21) * _S3322;
    float3  _S3324 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(13), bounds_stride_31, pair_pitch_31);
    float3  _S3325 = _S3323 + make_float3 (pSH14_21) * _S3324;
    float3  _S3326 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(14), bounds_stride_31, pair_pitch_31);
    float3  colors_88 = colors_87 + (_S3325 + make_float3 (pSH15_21) * _S3326);
    float fTmp0D_13 = z_50 * (-4.68332576751708984f * z2_26 + 2.00713968276977539f);
    float fTmp1C_13 = 3.31161141395568848f * z2_26 - 0.47308734059333801f;
    float fTmp2B_13 = -1.77013075351715088f * z_50;
    float _S3327 = 1.9843134880065918f * z_50 * pSH12_24;
    float pSH20_15 = _S3327 - 1.00623059272766113f * pSH6_35;
    float pSH21_10 = fTmp0D_13 * x_53;
    float pSH19_10 = fTmp0D_13 * y_49;
    float pSH22_10 = fTmp1C_13 * fC1_26;
    float pSH18_10 = fTmp1C_13 * fS1_26;
    float pSH23_10 = fTmp2B_13 * fC2_13;
    float pSH17_10 = fTmp2B_13 * fS2_13;
    float pSH24_10 = 0.62583571672439575f * (x_53 * fC2_13 - y_49 * fS2_13);
    float pSH16_10 = 0.62583571672439575f * (x_53 * fS2_13 + y_49 * fC2_13);
    float3  _S3328 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(15), bounds_stride_31, pair_pitch_31);
    float3  _S3329 = make_float3 (pSH16_10) * _S3328;
    float3  _S3330 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(16), bounds_stride_31, pair_pitch_31);
    float3  _S3331 = _S3329 + make_float3 (pSH17_10) * _S3330;
    float3  _S3332 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(17), bounds_stride_31, pair_pitch_31);
    float3  _S3333 = _S3331 + make_float3 (pSH18_10) * _S3332;
    float3  _S3334 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(18), bounds_stride_31, pair_pitch_31);
    float3  _S3335 = _S3333 + make_float3 (pSH19_10) * _S3334;
    float3  _S3336 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(19), bounds_stride_31, pair_pitch_31);
    float3  _S3337 = _S3335 + make_float3 (pSH20_15) * _S3336;
    float3  _S3338 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(20), bounds_stride_31, pair_pitch_31);
    float3  _S3339 = _S3337 + make_float3 (pSH21_10) * _S3338;
    float3  _S3340 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(21), bounds_stride_31, pair_pitch_31);
    float3  _S3341 = _S3339 + make_float3 (pSH22_10) * _S3340;
    float3  _S3342 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(22), bounds_stride_31, pair_pitch_31);
    float3  _S3343 = _S3341 + make_float3 (pSH23_10) * _S3342;
    float3  _S3344 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(23), bounds_stride_31, pair_pitch_31);
    float3  colors_89 = colors_88 + (_S3343 + make_float3 (pSH24_10) * _S3344);
    float3  _S3345 = v_colors_40 * make_float3 (float((colors_89.x) >= -0.5f), float((colors_89.y) >= -0.5f), float((colors_89.z) >= -0.5f));
    *v_coeff_dc_39 = *v_coeff_dc_39 + make_float3 (0.282094806432724f) * _S3345;
    float3  temp_276 = make_float3 (-0.48860251903533936f * y_49) * _S3345;
    float _S3346 = dot_0(temp_276, temp_276);
    bool _S3347;
    if((F32_isfinite((_S3346))))
    {
        _S3347 = _S3346 != 0.0f;
    }
    else
    {
        _S3347 = false;
    }
    if(_S3347)
    {
        float3  * _S3348 = v_coeffs_39 + int(0);
        float _S3349 = atomicAdd(&(_S3348->x), temp_276.x);
        float _S3350 = atomicAdd(&(_S3348->y), temp_276.y);
        float _S3351 = atomicAdd(&(_S3348->z), temp_276.z);
    }
    float3  temp_277 = make_float3 (0.48860251903533936f * z_50) * _S3345;
    float _S3352 = dot_0(temp_277, temp_277);
    if((F32_isfinite((_S3352))))
    {
        _S3347 = _S3352 != 0.0f;
    }
    else
    {
        _S3347 = false;
    }
    if(_S3347)
    {
        float3  * _S3353 = v_coeffs_39 + int(1);
        float _S3354 = atomicAdd(&(_S3353->x), temp_277.x);
        float _S3355 = atomicAdd(&(_S3353->y), temp_277.y);
        float _S3356 = atomicAdd(&(_S3353->z), temp_277.z);
    }
    float3  temp_278 = make_float3 (-0.48860251903533936f * x_53) * _S3345;
    float _S3357 = dot_0(temp_278, temp_278);
    if((F32_isfinite((_S3357))))
    {
        _S3347 = _S3357 != 0.0f;
    }
    else
    {
        _S3347 = false;
    }
    if(_S3347)
    {
        float3  * _S3358 = v_coeffs_39 + int(2);
        float _S3359 = atomicAdd(&(_S3358->x), temp_278.x);
        float _S3360 = atomicAdd(&(_S3358->y), temp_278.y);
        float _S3361 = atomicAdd(&(_S3358->z), temp_278.z);
    }
    float3  _S3362 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(2), bounds_stride_31, pair_pitch_31);
    float _S3363 = -0.48860251903533936f * dot_0(_S3362, _S3345);
    float3  _S3364 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(0), bounds_stride_31, pair_pitch_31);
    float _S3365 = -0.48860251903533936f * dot_0(_S3364, _S3345);
    float3  _S3366 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(1), bounds_stride_31, pair_pitch_31);
    float _S3367 = 0.48860251903533936f * dot_0(_S3366, _S3345);
    float3  temp_279 = make_float3 (pSH4_32) * _S3345;
    float _S3368 = dot_0(temp_279, temp_279);
    if((F32_isfinite((_S3368))))
    {
        _S3347 = _S3368 != 0.0f;
    }
    else
    {
        _S3347 = false;
    }
    if(_S3347)
    {
        float3  * _S3369 = v_coeffs_39 + int(3);
        float _S3370 = atomicAdd(&(_S3369->x), temp_279.x);
        float _S3371 = atomicAdd(&(_S3369->y), temp_279.y);
        float _S3372 = atomicAdd(&(_S3369->z), temp_279.z);
    }
    float3  temp_280 = make_float3 (pSH5_32) * _S3345;
    float _S3373 = dot_0(temp_280, temp_280);
    if((F32_isfinite((_S3373))))
    {
        _S3347 = _S3373 != 0.0f;
    }
    else
    {
        _S3347 = false;
    }
    if(_S3347)
    {
        float3  * _S3374 = v_coeffs_39 + int(4);
        float _S3375 = atomicAdd(&(_S3374->x), temp_280.x);
        float _S3376 = atomicAdd(&(_S3374->y), temp_280.y);
        float _S3377 = atomicAdd(&(_S3374->z), temp_280.z);
    }
    float3  temp_281 = make_float3 (pSH6_35) * _S3345;
    float _S3378 = dot_0(temp_281, temp_281);
    if((F32_isfinite((_S3378))))
    {
        _S3347 = _S3378 != 0.0f;
    }
    else
    {
        _S3347 = false;
    }
    if(_S3347)
    {
        float3  * _S3379 = v_coeffs_39 + int(5);
        float _S3380 = atomicAdd(&(_S3379->x), temp_281.x);
        float _S3381 = atomicAdd(&(_S3379->y), temp_281.y);
        float _S3382 = atomicAdd(&(_S3379->z), temp_281.z);
    }
    float3  temp_282 = make_float3 (pSH7_32) * _S3345;
    float _S3383 = dot_0(temp_282, temp_282);
    if((F32_isfinite((_S3383))))
    {
        _S3347 = _S3383 != 0.0f;
    }
    else
    {
        _S3347 = false;
    }
    if(_S3347)
    {
        float3  * _S3384 = v_coeffs_39 + int(6);
        float _S3385 = atomicAdd(&(_S3384->x), temp_282.x);
        float _S3386 = atomicAdd(&(_S3384->y), temp_282.y);
        float _S3387 = atomicAdd(&(_S3384->z), temp_282.z);
    }
    float3  temp_283 = make_float3 (pSH8_32) * _S3345;
    float _S3388 = dot_0(temp_283, temp_283);
    if((F32_isfinite((_S3388))))
    {
        _S3347 = _S3388 != 0.0f;
    }
    else
    {
        _S3347 = false;
    }
    if(_S3347)
    {
        float3  * _S3389 = v_coeffs_39 + int(7);
        float _S3390 = atomicAdd(&(_S3389->x), temp_283.x);
        float _S3391 = atomicAdd(&(_S3389->y), temp_283.y);
        float _S3392 = atomicAdd(&(_S3389->z), temp_283.z);
    }
    float fC1_y_15 = -2.0f * y_49;
    float fS1_x_15 = 2.0f * y_49;
    float pSH6_z_19 = 1.89234936237335205f * z_50;
    float pSH7_z_17 = -1.09254848957061768f * x_53;
    float pSH5_z_17 = -1.09254848957061768f * y_49;
    float pSH8_x_23 = 0.54627424478530884f * _S3304;
    float pSH8_y_17 = 0.54627424478530884f * fC1_y_15;
    float pSH4_x_17 = 0.54627424478530884f * fS1_x_15;
    float3  _S3393 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(3), bounds_stride_31, pair_pitch_31);
    float3  _S3394 = make_float3 (pSH4_x_17) * _S3393;
    float3  _S3395 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(7), bounds_stride_31, pair_pitch_31);
    float3  _S3396 = _S3394 + make_float3 (pSH8_x_23) * _S3395;
    float3  _S3397 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(6), bounds_stride_31, pair_pitch_31);
    float v_x_45 = _S3363 + dot_0(_S3345, _S3396 + make_float3 (fTmp0B_39) * _S3397);
    float3  _S3398 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(3), bounds_stride_31, pair_pitch_31);
    float3  _S3399 = make_float3 (pSH8_x_23) * _S3398;
    float3  _S3400 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(7), bounds_stride_31, pair_pitch_31);
    float3  _S3401 = _S3399 + make_float3 (pSH8_y_17) * _S3400;
    float3  _S3402 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(4), bounds_stride_31, pair_pitch_31);
    float v_y_45 = _S3365 + dot_0(_S3345, _S3401 + make_float3 (fTmp0B_39) * _S3402);
    float3  _S3403 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(5), bounds_stride_31, pair_pitch_31);
    float3  _S3404 = make_float3 (pSH6_z_19) * _S3403;
    float3  _S3405 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(6), bounds_stride_31, pair_pitch_31);
    float3  _S3406 = _S3404 + make_float3 (pSH7_z_17) * _S3405;
    float3  _S3407 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(4), bounds_stride_31, pair_pitch_31);
    float v_z_34 = _S3367 + dot_0(_S3345, _S3406 + make_float3 (pSH5_z_17) * _S3407);
    float3  temp_284 = make_float3 (pSH9_21) * _S3345;
    float _S3408 = dot_0(temp_284, temp_284);
    if((F32_isfinite((_S3408))))
    {
        _S3347 = _S3408 != 0.0f;
    }
    else
    {
        _S3347 = false;
    }
    if(_S3347)
    {
        float3  * _S3409 = v_coeffs_39 + int(8);
        float _S3410 = atomicAdd(&(_S3409->x), temp_284.x);
        float _S3411 = atomicAdd(&(_S3409->y), temp_284.y);
        float _S3412 = atomicAdd(&(_S3409->z), temp_284.z);
    }
    float3  temp_285 = make_float3 (pSH10_21) * _S3345;
    float _S3413 = dot_0(temp_285, temp_285);
    if((F32_isfinite((_S3413))))
    {
        _S3347 = _S3413 != 0.0f;
    }
    else
    {
        _S3347 = false;
    }
    if(_S3347)
    {
        float3  * _S3414 = v_coeffs_39 + int(9);
        float _S3415 = atomicAdd(&(_S3414->x), temp_285.x);
        float _S3416 = atomicAdd(&(_S3414->y), temp_285.y);
        float _S3417 = atomicAdd(&(_S3414->z), temp_285.z);
    }
    float3  temp_286 = make_float3 (pSH11_21) * _S3345;
    float _S3418 = dot_0(temp_286, temp_286);
    if((F32_isfinite((_S3418))))
    {
        _S3347 = _S3418 != 0.0f;
    }
    else
    {
        _S3347 = false;
    }
    if(_S3347)
    {
        float3  * _S3419 = v_coeffs_39 + int(10);
        float _S3420 = atomicAdd(&(_S3419->x), temp_286.x);
        float _S3421 = atomicAdd(&(_S3419->y), temp_286.y);
        float _S3422 = atomicAdd(&(_S3419->z), temp_286.z);
    }
    float3  temp_287 = make_float3 (pSH12_24) * _S3345;
    float _S3423 = dot_0(temp_287, temp_287);
    if((F32_isfinite((_S3423))))
    {
        _S3347 = _S3423 != 0.0f;
    }
    else
    {
        _S3347 = false;
    }
    if(_S3347)
    {
        float3  * _S3424 = v_coeffs_39 + int(11);
        float _S3425 = atomicAdd(&(_S3424->x), temp_287.x);
        float _S3426 = atomicAdd(&(_S3424->y), temp_287.y);
        float _S3427 = atomicAdd(&(_S3424->z), temp_287.z);
    }
    float3  temp_288 = make_float3 (pSH13_21) * _S3345;
    float _S3428 = dot_0(temp_288, temp_288);
    if((F32_isfinite((_S3428))))
    {
        _S3347 = _S3428 != 0.0f;
    }
    else
    {
        _S3347 = false;
    }
    if(_S3347)
    {
        float3  * _S3429 = v_coeffs_39 + int(12);
        float _S3430 = atomicAdd(&(_S3429->x), temp_288.x);
        float _S3431 = atomicAdd(&(_S3429->y), temp_288.y);
        float _S3432 = atomicAdd(&(_S3429->z), temp_288.z);
    }
    float3  temp_289 = make_float3 (pSH14_21) * _S3345;
    float _S3433 = dot_0(temp_289, temp_289);
    if((F32_isfinite((_S3433))))
    {
        _S3347 = _S3433 != 0.0f;
    }
    else
    {
        _S3347 = false;
    }
    if(_S3347)
    {
        float3  * _S3434 = v_coeffs_39 + int(13);
        float _S3435 = atomicAdd(&(_S3434->x), temp_289.x);
        float _S3436 = atomicAdd(&(_S3434->y), temp_289.y);
        float _S3437 = atomicAdd(&(_S3434->z), temp_289.z);
    }
    float3  temp_290 = make_float3 (pSH15_21) * _S3345;
    float _S3438 = dot_0(temp_290, temp_290);
    if((F32_isfinite((_S3438))))
    {
        _S3347 = _S3438 != 0.0f;
    }
    else
    {
        _S3347 = false;
    }
    if(_S3347)
    {
        float3  * _S3439 = v_coeffs_39 + int(14);
        float _S3440 = atomicAdd(&(_S3439->x), temp_290.x);
        float _S3441 = atomicAdd(&(_S3439->y), temp_290.y);
        float _S3442 = atomicAdd(&(_S3439->z), temp_290.z);
    }
    float fTmp0C_z_15 = -4.57045793533325195f * z_50;
    float _S3443 = x_53 * _S3304;
    float fC2_x_7 = fC1_26 + _S3443 - y_49 * fS1_x_15;
    float _S3444 = y_49 * _S3304;
    float fC2_y_7 = x_53 * fC1_y_15 - fS1_26 - _S3444;
    float fS2_x_7 = fS1_26 + x_53 * fS1_x_15 + _S3444;
    float fS2_y_7 = _S3443 + fC1_26 + y_49 * fC1_y_15;
    float pSH12_z_13 = 5.59764480590820312f * z2_26 - 1.11952900886535645f;
    float pSH13_z_11 = fTmp0C_z_15 * x_53;
    float pSH11_z_11 = fTmp0C_z_15 * y_49;
    float pSH14_x_15 = fTmp1B_26 * _S3304;
    float pSH14_y_11 = fTmp1B_26 * fC1_y_15;
    float pSH14_z_11 = 1.44530570507049561f * fC1_26;
    float pSH10_x_11 = fTmp1B_26 * fS1_x_15;
    float pSH10_z_11 = 1.44530570507049561f * fS1_26;
    float pSH15_x_11 = -0.59004360437393188f * fC2_x_7;
    float pSH15_y_11 = -0.59004360437393188f * fC2_y_7;
    float pSH9_x_11 = -0.59004360437393188f * fS2_x_7;
    float pSH9_y_11 = -0.59004360437393188f * fS2_y_7;
    float3  _S3445 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(8), bounds_stride_31, pair_pitch_31);
    float3  _S3446 = make_float3 (pSH9_x_11) * _S3445;
    float3  _S3447 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(14), bounds_stride_31, pair_pitch_31);
    float3  _S3448 = _S3446 + make_float3 (pSH15_x_11) * _S3447;
    float3  _S3449 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(9), bounds_stride_31, pair_pitch_31);
    float3  _S3450 = _S3448 + make_float3 (pSH10_x_11) * _S3449;
    float3  _S3451 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(13), bounds_stride_31, pair_pitch_31);
    float3  _S3452 = _S3450 + make_float3 (pSH14_x_15) * _S3451;
    float3  _S3453 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(12), bounds_stride_31, pair_pitch_31);
    float v_x_46 = v_x_45 + dot_0(_S3345, _S3452 + make_float3 (fTmp0C_26) * _S3453);
    float3  _S3454 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(8), bounds_stride_31, pair_pitch_31);
    float3  _S3455 = make_float3 (pSH9_y_11) * _S3454;
    float3  _S3456 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(14), bounds_stride_31, pair_pitch_31);
    float3  _S3457 = _S3455 + make_float3 (pSH15_y_11) * _S3456;
    float3  _S3458 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(9), bounds_stride_31, pair_pitch_31);
    float3  _S3459 = _S3457 + make_float3 (pSH14_x_15) * _S3458;
    float3  _S3460 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(13), bounds_stride_31, pair_pitch_31);
    float3  _S3461 = _S3459 + make_float3 (pSH14_y_11) * _S3460;
    float3  _S3462 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(10), bounds_stride_31, pair_pitch_31);
    float v_y_46 = v_y_45 + dot_0(_S3345, _S3461 + make_float3 (fTmp0C_26) * _S3462);
    float3  _S3463 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(11), bounds_stride_31, pair_pitch_31);
    float3  _S3464 = make_float3 (pSH12_z_13) * _S3463;
    float3  _S3465 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(12), bounds_stride_31, pair_pitch_31);
    float3  _S3466 = _S3464 + make_float3 (pSH13_z_11) * _S3465;
    float3  _S3467 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(10), bounds_stride_31, pair_pitch_31);
    float3  _S3468 = _S3466 + make_float3 (pSH11_z_11) * _S3467;
    float3  _S3469 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(13), bounds_stride_31, pair_pitch_31);
    float3  _S3470 = _S3468 + make_float3 (pSH14_z_11) * _S3469;
    float3  _S3471 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(9), bounds_stride_31, pair_pitch_31);
    float v_z_35 = v_z_34 + dot_0(_S3345, _S3470 + make_float3 (pSH10_z_11) * _S3471);
    float pSH20_16 = _S3327 + -1.00623059272766113f * pSH6_35;
    float3  temp_291 = make_float3 (pSH16_10) * _S3345;
    float _S3472 = dot_0(temp_291, temp_291);
    if((F32_isfinite((_S3472))))
    {
        _S3347 = _S3472 != 0.0f;
    }
    else
    {
        _S3347 = false;
    }
    if(_S3347)
    {
        float3  * _S3473 = v_coeffs_39 + int(15);
        float _S3474 = atomicAdd(&(_S3473->x), temp_291.x);
        float _S3475 = atomicAdd(&(_S3473->y), temp_291.y);
        float _S3476 = atomicAdd(&(_S3473->z), temp_291.z);
    }
    float3  temp_292 = make_float3 (pSH17_10) * _S3345;
    float _S3477 = dot_0(temp_292, temp_292);
    if((F32_isfinite((_S3477))))
    {
        _S3347 = _S3477 != 0.0f;
    }
    else
    {
        _S3347 = false;
    }
    if(_S3347)
    {
        float3  * _S3478 = v_coeffs_39 + int(16);
        float _S3479 = atomicAdd(&(_S3478->x), temp_292.x);
        float _S3480 = atomicAdd(&(_S3478->y), temp_292.y);
        float _S3481 = atomicAdd(&(_S3478->z), temp_292.z);
    }
    float3  temp_293 = make_float3 (pSH18_10) * _S3345;
    float _S3482 = dot_0(temp_293, temp_293);
    if((F32_isfinite((_S3482))))
    {
        _S3347 = _S3482 != 0.0f;
    }
    else
    {
        _S3347 = false;
    }
    if(_S3347)
    {
        float3  * _S3483 = v_coeffs_39 + int(17);
        float _S3484 = atomicAdd(&(_S3483->x), temp_293.x);
        float _S3485 = atomicAdd(&(_S3483->y), temp_293.y);
        float _S3486 = atomicAdd(&(_S3483->z), temp_293.z);
    }
    float3  temp_294 = make_float3 (pSH19_10) * _S3345;
    float _S3487 = dot_0(temp_294, temp_294);
    if((F32_isfinite((_S3487))))
    {
        _S3347 = _S3487 != 0.0f;
    }
    else
    {
        _S3347 = false;
    }
    if(_S3347)
    {
        float3  * _S3488 = v_coeffs_39 + int(18);
        float _S3489 = atomicAdd(&(_S3488->x), temp_294.x);
        float _S3490 = atomicAdd(&(_S3488->y), temp_294.y);
        float _S3491 = atomicAdd(&(_S3488->z), temp_294.z);
    }
    float3  temp_295 = make_float3 (pSH20_16) * _S3345;
    float _S3492 = dot_0(temp_295, temp_295);
    if((F32_isfinite((_S3492))))
    {
        _S3347 = _S3492 != 0.0f;
    }
    else
    {
        _S3347 = false;
    }
    if(_S3347)
    {
        float3  * _S3493 = v_coeffs_39 + int(19);
        float _S3494 = atomicAdd(&(_S3493->x), temp_295.x);
        float _S3495 = atomicAdd(&(_S3493->y), temp_295.y);
        float _S3496 = atomicAdd(&(_S3493->z), temp_295.z);
    }
    float3  temp_296 = make_float3 (pSH21_10) * _S3345;
    float _S3497 = dot_0(temp_296, temp_296);
    if((F32_isfinite((_S3497))))
    {
        _S3347 = _S3497 != 0.0f;
    }
    else
    {
        _S3347 = false;
    }
    if(_S3347)
    {
        float3  * _S3498 = v_coeffs_39 + int(20);
        float _S3499 = atomicAdd(&(_S3498->x), temp_296.x);
        float _S3500 = atomicAdd(&(_S3498->y), temp_296.y);
        float _S3501 = atomicAdd(&(_S3498->z), temp_296.z);
    }
    float3  temp_297 = make_float3 (pSH22_10) * _S3345;
    float _S3502 = dot_0(temp_297, temp_297);
    if((F32_isfinite((_S3502))))
    {
        _S3347 = _S3502 != 0.0f;
    }
    else
    {
        _S3347 = false;
    }
    if(_S3347)
    {
        float3  * _S3503 = v_coeffs_39 + int(21);
        float _S3504 = atomicAdd(&(_S3503->x), temp_297.x);
        float _S3505 = atomicAdd(&(_S3503->y), temp_297.y);
        float _S3506 = atomicAdd(&(_S3503->z), temp_297.z);
    }
    float3  temp_298 = make_float3 (pSH23_10) * _S3345;
    float _S3507 = dot_0(temp_298, temp_298);
    if((F32_isfinite((_S3507))))
    {
        _S3347 = _S3507 != 0.0f;
    }
    else
    {
        _S3347 = false;
    }
    if(_S3347)
    {
        float3  * _S3508 = v_coeffs_39 + int(22);
        float _S3509 = atomicAdd(&(_S3508->x), temp_298.x);
        float _S3510 = atomicAdd(&(_S3508->y), temp_298.y);
        float _S3511 = atomicAdd(&(_S3508->z), temp_298.z);
    }
    float3  temp_299 = make_float3 (pSH24_10) * _S3345;
    float _S3512 = dot_0(temp_299, temp_299);
    if((F32_isfinite((_S3512))))
    {
        _S3347 = _S3512 != 0.0f;
    }
    else
    {
        _S3347 = false;
    }
    if(_S3347)
    {
        float3  * _S3513 = v_coeffs_39 + int(23);
        float _S3514 = atomicAdd(&(_S3513->x), temp_299.x);
        float _S3515 = atomicAdd(&(_S3513->y), temp_299.y);
        float _S3516 = atomicAdd(&(_S3513->z), temp_299.z);
    }
    float fTmp0D_z_7 = -14.04997730255126953f * z2_26 + 2.00713968276977539f;
    float fTmp1C_z_7 = 6.62322282791137695f * z_50;
    float pSH20_z_5 = 1.9843134880065918f * (pSH12_24 + z_50 * pSH12_z_13) + -1.00623059272766113f * pSH6_z_19;
    float pSH21_z_5 = fTmp0D_z_7 * x_53;
    float pSH19_z_5 = fTmp0D_z_7 * y_49;
    float pSH22_x_7 = fTmp1C_13 * _S3304;
    float pSH22_y_5 = fTmp1C_13 * fC1_y_15;
    float pSH22_z_5 = fTmp1C_z_7 * fC1_26;
    float pSH18_x_5 = fTmp1C_13 * fS1_x_15;
    float pSH18_z_5 = fTmp1C_z_7 * fS1_26;
    float pSH23_x_5 = fTmp2B_13 * fC2_x_7;
    float pSH23_y_5 = fTmp2B_13 * fC2_y_7;
    float pSH23_z_5 = -1.77013075351715088f * fC2_13;
    float pSH17_x_5 = fTmp2B_13 * fS2_x_7;
    float pSH17_y_5 = fTmp2B_13 * fS2_y_7;
    float pSH17_z_5 = -1.77013075351715088f * fS2_13;
    float pSH24_x_5 = 0.62583571672439575f * (fC2_13 + x_53 * fC2_x_7 - y_49 * fS2_x_7);
    float pSH24_y_5 = 0.62583571672439575f * (x_53 * fC2_y_7 - fS2_13 - y_49 * fS2_y_7);
    float pSH16_x_5 = 0.62583571672439575f * (fS2_13 + y_49 * fC2_x_7 + x_53 * fS2_x_7);
    float pSH16_y_5 = 0.62583571672439575f * (x_53 * fS2_y_7 + fC2_13 + y_49 * fC2_y_7);
    float3  _S3517 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(15), bounds_stride_31, pair_pitch_31);
    float3  _S3518 = make_float3 (pSH16_x_5) * _S3517;
    float3  _S3519 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(23), bounds_stride_31, pair_pitch_31);
    float3  _S3520 = _S3518 + make_float3 (pSH24_x_5) * _S3519;
    float3  _S3521 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(16), bounds_stride_31, pair_pitch_31);
    float3  _S3522 = _S3520 + make_float3 (pSH17_x_5) * _S3521;
    float3  _S3523 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(22), bounds_stride_31, pair_pitch_31);
    float3  _S3524 = _S3522 + make_float3 (pSH23_x_5) * _S3523;
    float3  _S3525 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(17), bounds_stride_31, pair_pitch_31);
    float3  _S3526 = _S3524 + make_float3 (pSH18_x_5) * _S3525;
    float3  _S3527 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(21), bounds_stride_31, pair_pitch_31);
    float3  _S3528 = _S3526 + make_float3 (pSH22_x_7) * _S3527;
    float3  _S3529 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(20), bounds_stride_31, pair_pitch_31);
    float v_x_47 = v_x_46 + dot_0(_S3345, _S3528 + make_float3 (fTmp0D_13) * _S3529);
    float3  _S3530 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(15), bounds_stride_31, pair_pitch_31);
    float3  _S3531 = make_float3 (pSH16_y_5) * _S3530;
    float3  _S3532 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(23), bounds_stride_31, pair_pitch_31);
    float3  _S3533 = _S3531 + make_float3 (pSH24_y_5) * _S3532;
    float3  _S3534 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(16), bounds_stride_31, pair_pitch_31);
    float3  _S3535 = _S3533 + make_float3 (pSH17_y_5) * _S3534;
    float3  _S3536 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(22), bounds_stride_31, pair_pitch_31);
    float3  _S3537 = _S3535 + make_float3 (pSH23_y_5) * _S3536;
    float3  _S3538 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(17), bounds_stride_31, pair_pitch_31);
    float3  _S3539 = _S3537 + make_float3 (pSH22_x_7) * _S3538;
    float3  _S3540 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(21), bounds_stride_31, pair_pitch_31);
    float3  _S3541 = _S3539 + make_float3 (pSH22_y_5) * _S3540;
    float3  _S3542 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(18), bounds_stride_31, pair_pitch_31);
    float v_y_47 = v_y_46 + dot_0(_S3345, _S3541 + make_float3 (fTmp0D_13) * _S3542);
    float3  _S3543 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(19), bounds_stride_31, pair_pitch_31);
    float3  _S3544 = make_float3 (pSH20_z_5) * _S3543;
    float3  _S3545 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(20), bounds_stride_31, pair_pitch_31);
    float3  _S3546 = _S3544 + make_float3 (pSH21_z_5) * _S3545;
    float3  _S3547 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(18), bounds_stride_31, pair_pitch_31);
    float3  _S3548 = _S3546 + make_float3 (pSH19_z_5) * _S3547;
    float3  _S3549 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(21), bounds_stride_31, pair_pitch_31);
    float3  _S3550 = _S3548 + make_float3 (pSH22_z_5) * _S3549;
    float3  _S3551 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(17), bounds_stride_31, pair_pitch_31);
    float3  _S3552 = _S3550 + make_float3 (pSH18_z_5) * _S3551;
    float3  _S3553 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(22), bounds_stride_31, pair_pitch_31);
    float3  _S3554 = _S3552 + make_float3 (pSH23_z_5) * _S3553;
    float3  _S3555 = _sh_load_q16_0(packed_31, bounds_31, base_31, int(16), bounds_stride_31, pair_pitch_31);
    float3  dir_n_31 = make_float3 (x_53, y_49, z_50);
    float3  v_dir_n_47 = make_float3 (v_x_47, v_y_47, v_z_35 + dot_0(_S3345, _S3554 + make_float3 (pSH17_z_5) * _S3555));
    float3  _S3556 = (v_dir_n_47 - make_float3 (dot_0(v_dir_n_47, dir_n_31)) * dir_n_31) * make_float3 (inv_norm_51);
    Matrix<float, 3, 3>  _S3557 = makeMatrix<float, 3, 3> (0.0f);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S3558;
    (&_S3558)->primal_0 = _S3293;
    (&_S3558)->differential_0 = _S3557;
    float3  _S3559 = make_float3 (0.0f);
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S3560;
    (&_S3560)->primal_0 = t_59;
    (&_S3560)->differential_0 = _S3559;
    s_bwd_prop_mul_0(&_S3558, &_S3560, _S3556);
    Matrix<float, 3, 3>  _S3561 = transpose_0(_S3558.differential_0);
    *v_mean_39 = *v_mean_39 + _S3556;
    *v_R_39 = *v_R_39 + _S3561;
    *v_t_39 = *v_t_39 + _S3560.differential_0;
    return;
}

struct ColorRowF32_0
{
    float3  * coeffs_35;
};

inline __device__ ColorRowF32_0 ColorRowF32_x24init_0(float3  * coeffs_36)
{
    ColorRowF32_0 _S3562;
    (&_S3562)->coeffs_35 = coeffs_36;
    return _S3562;
}

inline __device__ float length_0(float3  x_54)
{
    return (F32_sqrt((dot_0(x_54, x_54))));
}

inline __device__ float3  normalize_0(float3  x_55)
{
    return x_55 / make_float3 (length_0(x_55));
}

inline __device__ float3  row_to_color(int degree_1, int lobes_0, int sb_base_0, float3  mean_60, Matrix<float, 3, 3>  R_60, float3  t_60, float3  coeff_dc_65, float3  * coeffs_37)
{
    float3  c_1;
    float3  _S3563;
    float3  _S3564;
    float3  _S3565;
    ColorRowF32_0 row_0 = ColorRowF32_x24init_0(coeffs_37);
    for(;;)
    {
        float3  _S3566 = mean_60 + mul_0(transpose_0(R_60), t_60);
        _S3563 = _S3566;
        for(;;)
        {
            float3  colors_90 = make_float3 (0.282094806432724f) * coeff_dc_65;
            if(degree_1 <= int(0))
            {
                c_1 = colors_90;
                break;
            }
            float _S3567 = _S3566.x;
            float _S3568 = _S3566.y;
            float _S3569 = _S3566.z;
            float inv_norm_52 = (F32_rsqrt((_S3567 * _S3567 + _S3568 * _S3568 + _S3569 * _S3569)));
            float x_56 = _S3567 * inv_norm_52;
            float y_50 = _S3568 * inv_norm_52;
            float z_51 = _S3569 * inv_norm_52;
            float3  colors_91 = colors_90 + make_float3 (0.48860251903533936f) * (make_float3 (- y_50) * *(coeffs_37 + int(0)) + make_float3 (z_51) * *(coeffs_37 + int(1)) - make_float3 (x_56) * *(coeffs_37 + int(2)));
            if(degree_1 <= int(1))
            {
                c_1 = colors_91;
                break;
            }
            float z2_27 = z_51 * z_51;
            float fTmp0B_40 = -1.09254848957061768f * z_51;
            float fC1_27 = x_56 * x_56 - y_50 * y_50;
            float fS1_27 = 2.0f * x_56 * y_50;
            float pSH6_36 = 0.94617468118667603f * z2_27 - 0.31539157032966614f;
            float3  colors_92 = colors_91 + (make_float3 (0.54627424478530884f * fS1_27) * *(coeffs_37 + int(3)) + make_float3 (fTmp0B_40 * y_50) * *(coeffs_37 + int(4)) + make_float3 (pSH6_36) * *(coeffs_37 + int(5)) + make_float3 (fTmp0B_40 * x_56) * *(coeffs_37 + int(6)) + make_float3 (0.54627424478530884f * fC1_27) * *(coeffs_37 + int(7)));
            if(degree_1 <= int(2))
            {
                c_1 = colors_92;
                break;
            }
            float fTmp0C_27 = -2.28522896766662598f * z2_27 + 0.4570457935333252f;
            float fTmp1B_27 = 1.44530570507049561f * z_51;
            float fC2_14 = x_56 * fC1_27 - y_50 * fS1_27;
            float fS2_14 = x_56 * fS1_27 + y_50 * fC1_27;
            float pSH12_25 = z_51 * (1.86588168144226074f * z2_27 - 1.11952900886535645f);
            float3  colors_93 = colors_92 + (make_float3 (-0.59004360437393188f * fS2_14) * *(coeffs_37 + int(8)) + make_float3 (fTmp1B_27 * fS1_27) * *(coeffs_37 + int(9)) + make_float3 (fTmp0C_27 * y_50) * *(coeffs_37 + int(10)) + make_float3 (pSH12_25) * *(coeffs_37 + int(11)) + make_float3 (fTmp0C_27 * x_56) * *(coeffs_37 + int(12)) + make_float3 (fTmp1B_27 * fC1_27) * *(coeffs_37 + int(13)) + make_float3 (-0.59004360437393188f * fC2_14) * *(coeffs_37 + int(14)));
            if(degree_1 <= int(3))
            {
                c_1 = colors_93;
                break;
            }
            float fTmp0D_14 = z_51 * (-4.68332576751708984f * z2_27 + 2.00713968276977539f);
            float fTmp1C_14 = 3.31161141395568848f * z2_27 - 0.47308734059333801f;
            float fTmp2B_14 = -1.77013075351715088f * z_51;
            c_1 = colors_93 + (make_float3 (0.62583571672439575f * (x_56 * fS2_14 + y_50 * fC2_14)) * *(coeffs_37 + int(15)) + make_float3 (fTmp2B_14 * fS2_14) * *(coeffs_37 + int(16)) + make_float3 (fTmp1C_14 * fS1_27) * *(coeffs_37 + int(17)) + make_float3 (fTmp0D_14 * y_50) * *(coeffs_37 + int(18)) + make_float3 (1.9843134880065918f * z_51 * pSH12_25 - 1.00623059272766113f * pSH6_36) * *(coeffs_37 + int(19)) + make_float3 (fTmp0D_14 * x_56) * *(coeffs_37 + int(20)) + make_float3 (fTmp1C_14 * fC1_27) * *(coeffs_37 + int(21)) + make_float3 (fTmp2B_14 * fC2_14) * *(coeffs_37 + int(22)) + make_float3 (0.62583571672439575f * (x_56 * fC2_14 - y_50 * fS2_14)) * *(coeffs_37 + int(23)));
            break;
        }
        float3  _S3570 = c_1 + make_float3 (0.5f);
        float3  _S3571 = make_float3 (0.0f);
        _S3564 = _S3571;
        _S3565 = max_0(_S3570, _S3571);
        break;
    }
    for(;;)
    {
        if(lobes_0 <= int(0))
        {
            c_1 = _S3564;
            break;
        }
        float3  _S3572 = normalize_0(_S3563);
        int l_0 = int(0);
        c_1 = _S3564;
        for(;;)
        {
            if(l_0 < lobes_0)
            {
            }
            else
            {
                break;
            }
            float3  _S3573;
            int _S3574 = sb_base_0 + int(2) * l_0;
            float3  _S3575 = *(row_0.coeffs_35 + _S3574);
            float3  _S3576 = *(row_0.coeffs_35 + (_S3574 + int(1)));
            for(;;)
            {
                float _S3577 = _S3576.x;
                float _S3578 = _S3576.y;
                float st_0 = (F32_sin((_S3577)));
                float _S3579 = (F32_min((dot_0(_S3572, make_float3 (st_0 * (F32_cos((_S3578))), st_0 * (F32_sin((_S3578))), (F32_cos((_S3577)))))), (1.0f)));
                if(!(_S3579 > 0.0f))
                {
                    _S3573 = _S3564;
                    break;
                }
                float bx_0 = 6.93147182464599609f * _S3575.x;
                float bx_1 = 6.93147182464599609f * _S3575.y;
                float bx_2 = 6.93147182464599609f * _S3575.z;
                _S3573 = make_float3 ((F32_pow((_S3579), (4.0f * (F32_exp(((F32_min((_S3576.z), (80.0f)))))))))) * make_float3 (((F32_max((bx_0), (0.0f))) + (F32_log((1.0f + (F32_exp((- (F32_abs((bx_0)))))))))) / 6.93147182464599609f, ((F32_max((bx_1), (0.0f))) + (F32_log((1.0f + (F32_exp((- (F32_abs((bx_1)))))))))) / 6.93147182464599609f, ((F32_max((bx_2), (0.0f))) + (F32_log((1.0f + (F32_exp((- (F32_abs((bx_2)))))))))) / 6.93147182464599609f);
                break;
            }
            float3  c_2 = c_1 + _S3573;
            l_0 = l_0 + int(1);
            c_1 = c_2;
        }
        break;
    }
    return _S3565 + c_1;
}

inline __device__ float3  exp_0(float3  x_57)
{
    float3  result_5;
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
        *_slang_vector_get_element_ptr(&result_5, i_3) = (F32_exp((_slang_vector_get_element(x_57, i_3))));
        i_3 = i_3 + int(1);
    }
    return result_5;
}

inline __device__ void row_to_color_vjp_inplace(int degree_2, int lobes_1, int sb_base_1, float3  mean_61, Matrix<float, 3, 3>  R_61, float3  t_61, float3  coeff_dc_66, float3  * coeffs_38, float3  v_colors_41, float3  * v_coeff_dc_40, float3  * v_coeffs_40, float3  * v_mean_40, Matrix<float, 3, 3>  * v_R_40, float3  * v_t_40)
{
    float3  _S3580;
    bool _S3581;
    float3  _S3582;
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S3583;
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S3584;
    ColorRowF32_0 row_1 = ColorRowF32_x24init_0(coeffs_38);
    for(;;)
    {
        for(;;)
        {
            float3  v_viewdir_24;
            Matrix<float, 3, 3>  _S3585 = transpose_0(R_61);
            float3  _S3586 = mean_61 + mul_0(_S3585, t_61);
            _S3580 = _S3586;
            for(;;)
            {
                float3  colors_94 = make_float3 (0.282094806432724f) * coeff_dc_66;
                bool _S3587 = degree_2 <= int(0);
                _S3581 = _S3587;
                if(_S3587)
                {
                    v_viewdir_24 = colors_94;
                    break;
                }
                float _S3588 = _S3586.x;
                float _S3589 = _S3586.y;
                float _S3590 = _S3586.z;
                float inv_norm_53 = (F32_rsqrt((_S3588 * _S3588 + _S3589 * _S3589 + _S3590 * _S3590)));
                float x_58 = _S3588 * inv_norm_53;
                float y_51 = _S3589 * inv_norm_53;
                float z_52 = _S3590 * inv_norm_53;
                float3  colors_95 = colors_94 + make_float3 (0.48860251903533936f) * (make_float3 (- y_51) * *(coeffs_38 + int(0)) + make_float3 (z_52) * *(coeffs_38 + int(1)) - make_float3 (x_58) * *(coeffs_38 + int(2)));
                if(degree_2 <= int(1))
                {
                    v_viewdir_24 = colors_95;
                    break;
                }
                float z2_28 = z_52 * z_52;
                float fTmp0B_41 = -1.09254848957061768f * z_52;
                float fC1_28 = x_58 * x_58 - y_51 * y_51;
                float fS1_28 = 2.0f * x_58 * y_51;
                float pSH6_37 = 0.94617468118667603f * z2_28 - 0.31539157032966614f;
                float3  colors_96 = colors_95 + (make_float3 (0.54627424478530884f * fS1_28) * *(coeffs_38 + int(3)) + make_float3 (fTmp0B_41 * y_51) * *(coeffs_38 + int(4)) + make_float3 (pSH6_37) * *(coeffs_38 + int(5)) + make_float3 (fTmp0B_41 * x_58) * *(coeffs_38 + int(6)) + make_float3 (0.54627424478530884f * fC1_28) * *(coeffs_38 + int(7)));
                if(degree_2 <= int(2))
                {
                    v_viewdir_24 = colors_96;
                    break;
                }
                float fTmp0C_28 = -2.28522896766662598f * z2_28 + 0.4570457935333252f;
                float fTmp1B_28 = 1.44530570507049561f * z_52;
                float fC2_15 = x_58 * fC1_28 - y_51 * fS1_28;
                float fS2_15 = x_58 * fS1_28 + y_51 * fC1_28;
                float pSH12_26 = z_52 * (1.86588168144226074f * z2_28 - 1.11952900886535645f);
                float3  colors_97 = colors_96 + (make_float3 (-0.59004360437393188f * fS2_15) * *(coeffs_38 + int(8)) + make_float3 (fTmp1B_28 * fS1_28) * *(coeffs_38 + int(9)) + make_float3 (fTmp0C_28 * y_51) * *(coeffs_38 + int(10)) + make_float3 (pSH12_26) * *(coeffs_38 + int(11)) + make_float3 (fTmp0C_28 * x_58) * *(coeffs_38 + int(12)) + make_float3 (fTmp1B_28 * fC1_28) * *(coeffs_38 + int(13)) + make_float3 (-0.59004360437393188f * fC2_15) * *(coeffs_38 + int(14)));
                if(degree_2 <= int(3))
                {
                    v_viewdir_24 = colors_97;
                    break;
                }
                float fTmp0D_15 = z_52 * (-4.68332576751708984f * z2_28 + 2.00713968276977539f);
                float fTmp1C_15 = 3.31161141395568848f * z2_28 - 0.47308734059333801f;
                float fTmp2B_15 = -1.77013075351715088f * z_52;
                v_viewdir_24 = colors_97 + (make_float3 (0.62583571672439575f * (x_58 * fS2_15 + y_51 * fC2_15)) * *(coeffs_38 + int(15)) + make_float3 (fTmp2B_15 * fS2_15) * *(coeffs_38 + int(16)) + make_float3 (fTmp1C_15 * fS1_28) * *(coeffs_38 + int(17)) + make_float3 (fTmp0D_15 * y_51) * *(coeffs_38 + int(18)) + make_float3 (1.9843134880065918f * z_52 * pSH12_26 - 1.00623059272766113f * pSH6_37) * *(coeffs_38 + int(19)) + make_float3 (fTmp0D_15 * x_58) * *(coeffs_38 + int(20)) + make_float3 (fTmp1C_15 * fC1_28) * *(coeffs_38 + int(21)) + make_float3 (fTmp2B_15 * fC2_15) * *(coeffs_38 + int(22)) + make_float3 (0.62583571672439575f * (x_58 * fC2_15 - y_51 * fS2_15)) * *(coeffs_38 + int(23)));
                break;
            }
            float3  _S3591 = v_colors_41 * make_float3 (float((v_viewdir_24.x) >= -0.5f), float((v_viewdir_24.y) >= -0.5f), float((v_viewdir_24.z) >= -0.5f));
            float3  v_viewdir_25 = make_float3 (0.0f);
            _S3582 = v_viewdir_25;
            for(;;)
            {
                *v_coeff_dc_40 = *v_coeff_dc_40 + make_float3 (0.282094806432724f) * _S3591;
                if(_S3581)
                {
                    v_viewdir_24 = v_viewdir_25;
                    break;
                }
                float _S3592 = _S3586.x;
                float _S3593 = _S3586.y;
                float _S3594 = _S3586.z;
                float inorm_1 = (F32_rsqrt((_S3592 * _S3592 + _S3593 * _S3593 + _S3594 * _S3594)));
                float x_59 = _S3592 * inorm_1;
                float y_52 = _S3593 * inorm_1;
                float z_53 = _S3594 * inorm_1;
                float3  * _S3595 = v_coeffs_40 + int(0);
                *_S3595 = *_S3595 + make_float3 (-0.48860251903533936f * y_52) * _S3591;
                float3  * _S3596 = v_coeffs_40 + int(1);
                *_S3596 = *_S3596 + make_float3 (0.48860251903533936f * z_53) * _S3591;
                float3  * _S3597 = v_coeffs_40 + int(2);
                *_S3597 = *_S3597 + make_float3 (-0.48860251903533936f * x_59) * _S3591;
                float _S3598 = -0.48860251903533936f * dot_0(*(coeffs_38 + int(2)), _S3591);
                float _S3599 = -0.48860251903533936f * dot_0(*(coeffs_38 + int(0)), _S3591);
                float _S3600 = 0.48860251903533936f * dot_0(*(coeffs_38 + int(1)), _S3591);
                if(degree_2 <= int(1))
                {
                    float3  dir_n_32 = make_float3 (x_59, y_52, z_53);
                    float3  v_dir_n_48 = make_float3 (_S3598, _S3599, _S3600);
                    v_viewdir_24 = (v_dir_n_48 - make_float3 (dot_0(v_dir_n_48, dir_n_32)) * dir_n_32) * make_float3 (inorm_1);
                    break;
                }
                float z2_29 = z_53 * z_53;
                float fTmp0B_42 = -1.09254848957061768f * z_53;
                float fC1_29 = x_59 * x_59 - y_52 * y_52;
                float _S3601 = 2.0f * x_59;
                float fS1_29 = _S3601 * y_52;
                float pSH6_38 = 0.94617468118667603f * z2_29 - 0.31539157032966614f;
                float pSH7_33 = fTmp0B_42 * x_59;
                float pSH5_33 = fTmp0B_42 * y_52;
                float pSH8_33 = 0.54627424478530884f * fC1_29;
                float pSH4_33 = 0.54627424478530884f * fS1_29;
                float3  * _S3602 = v_coeffs_40 + int(3);
                *_S3602 = *_S3602 + make_float3 (pSH4_33) * _S3591;
                float3  * _S3603 = v_coeffs_40 + int(4);
                *_S3603 = *_S3603 + make_float3 (pSH5_33) * _S3591;
                float3  * _S3604 = v_coeffs_40 + int(5);
                *_S3604 = *_S3604 + make_float3 (pSH6_38) * _S3591;
                float3  * _S3605 = v_coeffs_40 + int(6);
                *_S3605 = *_S3605 + make_float3 (pSH7_33) * _S3591;
                float3  * _S3606 = v_coeffs_40 + int(7);
                *_S3606 = *_S3606 + make_float3 (pSH8_33) * _S3591;
                float fC1_y_16 = -2.0f * y_52;
                float fS1_x_16 = 2.0f * y_52;
                float pSH6_z_20 = 1.89234936237335205f * z_53;
                float pSH8_x_24 = 0.54627424478530884f * _S3601;
                float3  * _S3607 = coeffs_38 + int(3);
                float3  * _S3608 = coeffs_38 + int(7);
                float3  * _S3609 = coeffs_38 + int(6);
                float v_x_48 = _S3598 + dot_0(_S3591, make_float3 (0.54627424478530884f * fS1_x_16) * *_S3607 + make_float3 (pSH8_x_24) * *_S3608 + make_float3 (fTmp0B_42) * *_S3609);
                float3  * _S3610 = coeffs_38 + int(4);
                float v_y_48 = _S3599 + dot_0(_S3591, make_float3 (pSH8_x_24) * *_S3607 + make_float3 (0.54627424478530884f * fC1_y_16) * *_S3608 + make_float3 (fTmp0B_42) * *_S3610);
                float v_z_36 = _S3600 + dot_0(_S3591, make_float3 (pSH6_z_20) * *(coeffs_38 + int(5)) + make_float3 (-1.09254848957061768f * x_59) * *_S3609 + make_float3 (-1.09254848957061768f * y_52) * *_S3610);
                if(degree_2 <= int(2))
                {
                    float3  dir_n_33 = make_float3 (x_59, y_52, z_53);
                    float3  v_dir_n_49 = make_float3 (v_x_48, v_y_48, v_z_36);
                    v_viewdir_24 = (v_dir_n_49 - make_float3 (dot_0(v_dir_n_49, dir_n_33)) * dir_n_33) * make_float3 (inorm_1);
                    break;
                }
                float fTmp0C_29 = -2.28522896766662598f * z2_29 + 0.4570457935333252f;
                float fTmp1B_29 = 1.44530570507049561f * z_53;
                float fC2_16 = x_59 * fC1_29 - y_52 * fS1_29;
                float fS2_16 = x_59 * fS1_29 + y_52 * fC1_29;
                float pSH12_27 = z_53 * (1.86588168144226074f * z2_29 - 1.11952900886535645f);
                float pSH13_22 = fTmp0C_29 * x_59;
                float pSH11_22 = fTmp0C_29 * y_52;
                float pSH14_22 = fTmp1B_29 * fC1_29;
                float pSH10_22 = fTmp1B_29 * fS1_29;
                float pSH15_22 = -0.59004360437393188f * fC2_16;
                float pSH9_22 = -0.59004360437393188f * fS2_16;
                float3  * _S3611 = v_coeffs_40 + int(8);
                *_S3611 = *_S3611 + make_float3 (pSH9_22) * _S3591;
                float3  * _S3612 = v_coeffs_40 + int(9);
                *_S3612 = *_S3612 + make_float3 (pSH10_22) * _S3591;
                float3  * _S3613 = v_coeffs_40 + int(10);
                *_S3613 = *_S3613 + make_float3 (pSH11_22) * _S3591;
                float3  * _S3614 = v_coeffs_40 + int(11);
                *_S3614 = *_S3614 + make_float3 (pSH12_27) * _S3591;
                float3  * _S3615 = v_coeffs_40 + int(12);
                *_S3615 = *_S3615 + make_float3 (pSH13_22) * _S3591;
                float3  * _S3616 = v_coeffs_40 + int(13);
                *_S3616 = *_S3616 + make_float3 (pSH14_22) * _S3591;
                float3  * _S3617 = v_coeffs_40 + int(14);
                *_S3617 = *_S3617 + make_float3 (pSH15_22) * _S3591;
                float fTmp0C_z_16 = -4.57045793533325195f * z_53;
                float _S3618 = x_59 * _S3601;
                float fC2_x_8 = fC1_29 + _S3618 - y_52 * fS1_x_16;
                float _S3619 = y_52 * _S3601;
                float fC2_y_8 = x_59 * fC1_y_16 - fS1_29 - _S3619;
                float fS2_x_8 = fS1_29 + x_59 * fS1_x_16 + _S3619;
                float fS2_y_8 = _S3618 + fC1_29 + y_52 * fC1_y_16;
                float pSH12_z_14 = 5.59764480590820312f * z2_29 - 1.11952900886535645f;
                float pSH14_x_16 = fTmp1B_29 * _S3601;
                float3  * _S3620 = coeffs_38 + int(8);
                float3  * _S3621 = coeffs_38 + int(14);
                float3  * _S3622 = coeffs_38 + int(9);
                float3  * _S3623 = coeffs_38 + int(13);
                float3  * _S3624 = coeffs_38 + int(12);
                float v_x_49 = v_x_48 + dot_0(_S3591, make_float3 (-0.59004360437393188f * fS2_x_8) * *_S3620 + make_float3 (-0.59004360437393188f * fC2_x_8) * *_S3621 + make_float3 (fTmp1B_29 * fS1_x_16) * *_S3622 + make_float3 (pSH14_x_16) * *_S3623 + make_float3 (fTmp0C_29) * *_S3624);
                float3  * _S3625 = coeffs_38 + int(10);
                float v_y_49 = v_y_48 + dot_0(_S3591, make_float3 (-0.59004360437393188f * fS2_y_8) * *_S3620 + make_float3 (-0.59004360437393188f * fC2_y_8) * *_S3621 + make_float3 (pSH14_x_16) * *_S3622 + make_float3 (fTmp1B_29 * fC1_y_16) * *_S3623 + make_float3 (fTmp0C_29) * *_S3625);
                float v_z_37 = v_z_36 + dot_0(_S3591, make_float3 (pSH12_z_14) * *(coeffs_38 + int(11)) + make_float3 (fTmp0C_z_16 * x_59) * *_S3624 + make_float3 (fTmp0C_z_16 * y_52) * *_S3625 + make_float3 (1.44530570507049561f * fC1_29) * *_S3623 + make_float3 (1.44530570507049561f * fS1_29) * *_S3622);
                if(degree_2 <= int(3))
                {
                    float3  dir_n_34 = make_float3 (x_59, y_52, z_53);
                    float3  v_dir_n_50 = make_float3 (v_x_49, v_y_49, v_z_37);
                    v_viewdir_24 = (v_dir_n_50 - make_float3 (dot_0(v_dir_n_50, dir_n_34)) * dir_n_34) * make_float3 (inorm_1);
                    break;
                }
                float fTmp0D_16 = z_53 * (-4.68332576751708984f * z2_29 + 2.00713968276977539f);
                float fTmp1C_16 = 3.31161141395568848f * z2_29 - 0.47308734059333801f;
                float fTmp2B_16 = -1.77013075351715088f * z_53;
                float pSH20_17 = 1.9843134880065918f * z_53 * pSH12_27 + -1.00623059272766113f * pSH6_38;
                float pSH21_11 = fTmp0D_16 * x_59;
                float pSH19_11 = fTmp0D_16 * y_52;
                float pSH22_11 = fTmp1C_16 * fC1_29;
                float pSH18_11 = fTmp1C_16 * fS1_29;
                float pSH23_11 = fTmp2B_16 * fC2_16;
                float pSH17_11 = fTmp2B_16 * fS2_16;
                float pSH24_11 = 0.62583571672439575f * (x_59 * fC2_16 - y_52 * fS2_16);
                float pSH16_11 = 0.62583571672439575f * (x_59 * fS2_16 + y_52 * fC2_16);
                float3  * _S3626 = v_coeffs_40 + int(15);
                *_S3626 = *_S3626 + make_float3 (pSH16_11) * _S3591;
                float3  * _S3627 = v_coeffs_40 + int(16);
                *_S3627 = *_S3627 + make_float3 (pSH17_11) * _S3591;
                float3  * _S3628 = v_coeffs_40 + int(17);
                *_S3628 = *_S3628 + make_float3 (pSH18_11) * _S3591;
                float3  * _S3629 = v_coeffs_40 + int(18);
                *_S3629 = *_S3629 + make_float3 (pSH19_11) * _S3591;
                float3  * _S3630 = v_coeffs_40 + int(19);
                *_S3630 = *_S3630 + make_float3 (pSH20_17) * _S3591;
                float3  * _S3631 = v_coeffs_40 + int(20);
                *_S3631 = *_S3631 + make_float3 (pSH21_11) * _S3591;
                float3  * _S3632 = v_coeffs_40 + int(21);
                *_S3632 = *_S3632 + make_float3 (pSH22_11) * _S3591;
                float3  * _S3633 = v_coeffs_40 + int(22);
                *_S3633 = *_S3633 + make_float3 (pSH23_11) * _S3591;
                float3  * _S3634 = v_coeffs_40 + int(23);
                *_S3634 = *_S3634 + make_float3 (pSH24_11) * _S3591;
                float fTmp0D_z_8 = -14.04997730255126953f * z2_29 + 2.00713968276977539f;
                float fTmp1C_z_8 = 6.62322282791137695f * z_53;
                float pSH22_x_8 = fTmp1C_16 * _S3601;
                float3  * _S3635 = coeffs_38 + int(15);
                float3  * _S3636 = coeffs_38 + int(23);
                float3  * _S3637 = coeffs_38 + int(16);
                float3  * _S3638 = coeffs_38 + int(22);
                float3  * _S3639 = coeffs_38 + int(17);
                float3  * _S3640 = coeffs_38 + int(21);
                float3  * _S3641 = coeffs_38 + int(20);
                float3  * _S3642 = coeffs_38 + int(18);
                float3  dir_n_35 = make_float3 (x_59, y_52, z_53);
                float3  v_dir_n_51 = make_float3 (v_x_49 + dot_0(_S3591, make_float3 (0.62583571672439575f * (fS2_16 + y_52 * fC2_x_8 + x_59 * fS2_x_8)) * *_S3635 + make_float3 (0.62583571672439575f * (fC2_16 + x_59 * fC2_x_8 - y_52 * fS2_x_8)) * *_S3636 + make_float3 (fTmp2B_16 * fS2_x_8) * *_S3637 + make_float3 (fTmp2B_16 * fC2_x_8) * *_S3638 + make_float3 (fTmp1C_16 * fS1_x_16) * *_S3639 + make_float3 (pSH22_x_8) * *_S3640 + make_float3 (fTmp0D_16) * *_S3641), v_y_49 + dot_0(_S3591, make_float3 (0.62583571672439575f * (x_59 * fS2_y_8 + fC2_16 + y_52 * fC2_y_8)) * *_S3635 + make_float3 (0.62583571672439575f * (x_59 * fC2_y_8 - fS2_16 - y_52 * fS2_y_8)) * *_S3636 + make_float3 (fTmp2B_16 * fS2_y_8) * *_S3637 + make_float3 (fTmp2B_16 * fC2_y_8) * *_S3638 + make_float3 (pSH22_x_8) * *_S3639 + make_float3 (fTmp1C_16 * fC1_y_16) * *_S3640 + make_float3 (fTmp0D_16) * *_S3642), v_z_37 + dot_0(_S3591, make_float3 (1.9843134880065918f * (pSH12_27 + z_53 * pSH12_z_14) + -1.00623059272766113f * pSH6_z_20) * *(coeffs_38 + int(19)) + make_float3 (fTmp0D_z_8 * x_59) * *_S3641 + make_float3 (fTmp0D_z_8 * y_52) * *_S3642 + make_float3 (fTmp1C_z_8 * fC1_29) * *_S3640 + make_float3 (fTmp1C_z_8 * fS1_29) * *_S3639 + make_float3 (-1.77013075351715088f * fC2_16) * *_S3638 + make_float3 (-1.77013075351715088f * fS2_16) * *_S3637));
                v_viewdir_24 = (v_dir_n_51 - make_float3 (dot_0(v_dir_n_51, dir_n_35)) * dir_n_35) * make_float3 (inorm_1);
                break;
            }
            Matrix<float, 3, 3>  _S3643 = makeMatrix<float, 3, 3> (0.0f);
            (&_S3583)->primal_0 = _S3585;
            (&_S3583)->differential_0 = _S3643;
            DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S3644;
            (&_S3644)->primal_0 = _S3585;
            (&_S3644)->differential_0 = _S3643;
            float3  _S3645 = make_float3 (0.0f);
            (&_S3584)->primal_0 = t_61;
            (&_S3584)->differential_0 = _S3645;
            DiffPair_vectorx3Cfloatx2C3x3E_0 _S3646;
            (&_S3646)->primal_0 = t_61;
            (&_S3646)->differential_0 = _S3645;
            s_bwd_prop_mul_0(&_S3644, &_S3646, v_viewdir_24);
            Matrix<float, 3, 3>  _S3647 = transpose_0(_S3644.differential_0);
            *v_mean_40 = *v_mean_40 + v_viewdir_24;
            *v_R_40 = *v_R_40 + _S3647;
            *v_t_40 = *v_t_40 + _S3646.differential_0;
            break;
        }
        break;
    }
    for(;;)
    {
        if(lobes_1 <= int(0))
        {
            break;
        }
        float inorm_2 = (F32_rsqrt((dot_0(_S3580, _S3580))));
        float3  dir_6 = _S3580 * make_float3 (inorm_2);
        int l_1 = int(0);
        float3  v_dir_0 = _S3582;
        for(;;)
        {
            if(l_1 < lobes_1)
            {
            }
            else
            {
                break;
            }
            float3  v_rgb_0;
            int j_3 = sb_base_1 + int(2) * l_1;
            float3  v_tpb_0 = _S3582;
            float3  _S3648 = *(row_1.coeffs_35 + j_3);
            int _S3649 = j_3 + int(1);
            float3  _S3650 = *(row_1.coeffs_35 + _S3649);
            for(;;)
            {
                float _S3651 = _S3650.x;
                float st_1 = (F32_sin((_S3651)));
                float ct_0 = (F32_cos((_S3651)));
                float _S3652 = _S3650.y;
                float sp_0 = (F32_sin((_S3652)));
                float cp_0 = (F32_cos((_S3652)));
                float3  axis_0 = make_float3 (st_1 * cp_0, st_1 * sp_0, ct_0);
                float _S3653 = (F32_min((dot_0(dir_6, axis_0)), (1.0f)));
                if(!(_S3653 > 0.0f))
                {
                    v_rgb_0 = _S3582;
                    break;
                }
                float n_0 = 4.0f * (F32_exp(((F32_min((_S3650.z), (80.0f))))));
                float log_d_0 = (F32_log((_S3653)));
                float nl_0 = n_0 * log_d_0;
                float w_0 = (F32_exp((nl_0)));
                float3  _S3654 = make_float3 (1.0f);
                float3  _S3655 = make_float3 (w_0) * v_colors_41 * (_S3654 / (_S3654 + exp_0(make_float3 (-6.93147182464599609f) * _S3648)));
                float bx_3 = 6.93147182464599609f * _S3648.x;
                float bx_4 = 6.93147182464599609f * _S3648.y;
                float bx_5 = 6.93147182464599609f * _S3648.z;
                float s_0 = dot_0(v_colors_41, make_float3 (((F32_max((bx_3), (0.0f))) + (F32_log((1.0f + (F32_exp((- (F32_abs((bx_3)))))))))) / 6.93147182464599609f, ((F32_max((bx_4), (0.0f))) + (F32_log((1.0f + (F32_exp((- (F32_abs((bx_4)))))))))) / 6.93147182464599609f, ((F32_max((bx_5), (0.0f))) + (F32_log((1.0f + (F32_exp((- (F32_abs((bx_5)))))))))) / 6.93147182464599609f));
                float log_ds_0;
                if(n_0 < 1.0f)
                {
                    log_ds_0 = (F32_max((log_d_0), (-6.90775537490844727f)));
                }
                else
                {
                    log_ds_0 = log_d_0;
                }
                float g_0 = s_0 * n_0 * (F32_exp(((n_0 - 1.0f) * log_ds_0)));
                float3  _S3656 = v_dir_0 + make_float3 (g_0) * axis_0;
                *&((&v_tpb_0)->x) = *&((&v_tpb_0)->x) + g_0 * dot_0(dir_6, make_float3 (ct_0 * cp_0, ct_0 * sp_0, - st_1));
                *&((&v_tpb_0)->y) = *&((&v_tpb_0)->y) + g_0 * (dir_6.y * st_1 * cp_0 - dir_6.x * st_1 * sp_0);
                bool _S3657;
                if(w_0 > 0.0f)
                {
                    _S3657 = nl_0 > -1.00000001504746622e+30f;
                }
                else
                {
                    _S3657 = false;
                }
                float _S3658;
                if(_S3657)
                {
                    _S3658 = s_0 * w_0 * nl_0;
                }
                else
                {
                    _S3658 = 0.0f;
                }
                *&((&v_tpb_0)->z) = *&((&v_tpb_0)->z) + _S3658;
                v_rgb_0 = _S3655;
                v_dir_0 = _S3656;
                break;
            }
            float3  * _S3659 = v_coeffs_40 + j_3;
            *_S3659 = *_S3659 + v_rgb_0;
            float3  * _S3660 = v_coeffs_40 + _S3649;
            *_S3660 = *_S3660 + v_tpb_0;
            l_1 = l_1 + int(1);
        }
        float3  _S3661 = (v_dir_0 - make_float3 (dot_0(v_dir_0, dir_6)) * dir_6) * make_float3 (inorm_2);
        DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S3662 = _S3583;
        DiffPair_vectorx3Cfloatx2C3x3E_0 _S3663 = _S3584;
        s_bwd_prop_mul_0(&_S3662, &_S3663, _S3661);
        Matrix<float, 3, 3>  _S3664 = transpose_0(_S3662.differential_0);
        *v_mean_40 = *v_mean_40 + _S3661;
        *v_R_40 = *v_R_40 + _S3664;
        *v_t_40 = *v_t_40 + _S3663.differential_0;
        break;
    }
    return;
}

inline __device__ void row_to_color_vjp_atomic(int degree_3, int lobes_2, int sb_base_2, float3  mean_62, Matrix<float, 3, 3>  R_62, float3  t_62, float3  coeff_dc_67, float3  * coeffs_39, float3  v_colors_42, float3  * v_coeff_dc_41, float3  * v_coeffs_41, float3  * v_mean_41, Matrix<float, 3, 3>  * v_R_41, float3  * v_t_41)
{
    bool _S3665;
    float3  _S3666;
    bool _S3667;
    float3  _S3668;
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S3669;
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S3670;
    ColorRowF32_0 row_2 = ColorRowF32_x24init_0(coeffs_39);
    for(;;)
    {
        for(;;)
        {
            float3  v_viewdir_26;
            Matrix<float, 3, 3>  _S3671 = transpose_0(R_62);
            float3  _S3672 = mean_62 + mul_0(_S3671, t_62);
            _S3666 = _S3672;
            for(;;)
            {
                float3  colors_98 = make_float3 (0.282094806432724f) * coeff_dc_67;
                bool _S3673 = degree_3 <= int(0);
                _S3667 = _S3673;
                if(_S3673)
                {
                    v_viewdir_26 = colors_98;
                    break;
                }
                float _S3674 = _S3672.x;
                float _S3675 = _S3672.y;
                float _S3676 = _S3672.z;
                float inv_norm_54 = (F32_rsqrt((_S3674 * _S3674 + _S3675 * _S3675 + _S3676 * _S3676)));
                float x_60 = _S3674 * inv_norm_54;
                float y_53 = _S3675 * inv_norm_54;
                float z_54 = _S3676 * inv_norm_54;
                float3  colors_99 = colors_98 + make_float3 (0.48860251903533936f) * (make_float3 (- y_53) * *(coeffs_39 + int(0)) + make_float3 (z_54) * *(coeffs_39 + int(1)) - make_float3 (x_60) * *(coeffs_39 + int(2)));
                if(degree_3 <= int(1))
                {
                    v_viewdir_26 = colors_99;
                    break;
                }
                float z2_30 = z_54 * z_54;
                float fTmp0B_43 = -1.09254848957061768f * z_54;
                float fC1_30 = x_60 * x_60 - y_53 * y_53;
                float fS1_30 = 2.0f * x_60 * y_53;
                float pSH6_39 = 0.94617468118667603f * z2_30 - 0.31539157032966614f;
                float3  colors_100 = colors_99 + (make_float3 (0.54627424478530884f * fS1_30) * *(coeffs_39 + int(3)) + make_float3 (fTmp0B_43 * y_53) * *(coeffs_39 + int(4)) + make_float3 (pSH6_39) * *(coeffs_39 + int(5)) + make_float3 (fTmp0B_43 * x_60) * *(coeffs_39 + int(6)) + make_float3 (0.54627424478530884f * fC1_30) * *(coeffs_39 + int(7)));
                if(degree_3 <= int(2))
                {
                    v_viewdir_26 = colors_100;
                    break;
                }
                float fTmp0C_30 = -2.28522896766662598f * z2_30 + 0.4570457935333252f;
                float fTmp1B_30 = 1.44530570507049561f * z_54;
                float fC2_17 = x_60 * fC1_30 - y_53 * fS1_30;
                float fS2_17 = x_60 * fS1_30 + y_53 * fC1_30;
                float pSH12_28 = z_54 * (1.86588168144226074f * z2_30 - 1.11952900886535645f);
                float3  colors_101 = colors_100 + (make_float3 (-0.59004360437393188f * fS2_17) * *(coeffs_39 + int(8)) + make_float3 (fTmp1B_30 * fS1_30) * *(coeffs_39 + int(9)) + make_float3 (fTmp0C_30 * y_53) * *(coeffs_39 + int(10)) + make_float3 (pSH12_28) * *(coeffs_39 + int(11)) + make_float3 (fTmp0C_30 * x_60) * *(coeffs_39 + int(12)) + make_float3 (fTmp1B_30 * fC1_30) * *(coeffs_39 + int(13)) + make_float3 (-0.59004360437393188f * fC2_17) * *(coeffs_39 + int(14)));
                if(degree_3 <= int(3))
                {
                    v_viewdir_26 = colors_101;
                    break;
                }
                float fTmp0D_17 = z_54 * (-4.68332576751708984f * z2_30 + 2.00713968276977539f);
                float fTmp1C_17 = 3.31161141395568848f * z2_30 - 0.47308734059333801f;
                float fTmp2B_17 = -1.77013075351715088f * z_54;
                v_viewdir_26 = colors_101 + (make_float3 (0.62583571672439575f * (x_60 * fS2_17 + y_53 * fC2_17)) * *(coeffs_39 + int(15)) + make_float3 (fTmp2B_17 * fS2_17) * *(coeffs_39 + int(16)) + make_float3 (fTmp1C_17 * fS1_30) * *(coeffs_39 + int(17)) + make_float3 (fTmp0D_17 * y_53) * *(coeffs_39 + int(18)) + make_float3 (1.9843134880065918f * z_54 * pSH12_28 - 1.00623059272766113f * pSH6_39) * *(coeffs_39 + int(19)) + make_float3 (fTmp0D_17 * x_60) * *(coeffs_39 + int(20)) + make_float3 (fTmp1C_17 * fC1_30) * *(coeffs_39 + int(21)) + make_float3 (fTmp2B_17 * fC2_17) * *(coeffs_39 + int(22)) + make_float3 (0.62583571672439575f * (x_60 * fC2_17 - y_53 * fS2_17)) * *(coeffs_39 + int(23)));
                break;
            }
            float3  _S3677 = v_colors_42 * make_float3 (float((v_viewdir_26.x) >= -0.5f), float((v_viewdir_26.y) >= -0.5f), float((v_viewdir_26.z) >= -0.5f));
            float3  v_viewdir_27 = make_float3 (0.0f);
            _S3668 = v_viewdir_27;
            for(;;)
            {
                *v_coeff_dc_41 = *v_coeff_dc_41 + make_float3 (0.282094806432724f) * _S3677;
                if(_S3667)
                {
                    v_viewdir_26 = v_viewdir_27;
                    break;
                }
                float _S3678 = _S3672.x;
                float _S3679 = _S3672.y;
                float _S3680 = _S3672.z;
                float inorm_3 = (F32_rsqrt((_S3678 * _S3678 + _S3679 * _S3679 + _S3680 * _S3680)));
                float x_61 = _S3678 * inorm_3;
                float y_54 = _S3679 * inorm_3;
                float z_55 = _S3680 * inorm_3;
                float3  temp_300 = make_float3 (-0.48860251903533936f * y_54) * _S3677;
                float _S3681 = dot_0(temp_300, temp_300);
                if((F32_isfinite((_S3681))))
                {
                    _S3665 = _S3681 != 0.0f;
                }
                else
                {
                    _S3665 = false;
                }
                if(_S3665)
                {
                    float3  * _S3682 = v_coeffs_41 + int(0);
                    float _S3683 = atomicAdd(&(_S3682->x), temp_300.x);
                    float _S3684 = atomicAdd(&(_S3682->y), temp_300.y);
                    float _S3685 = atomicAdd(&(_S3682->z), temp_300.z);
                }
                float3  temp_301 = make_float3 (0.48860251903533936f * z_55) * _S3677;
                float _S3686 = dot_0(temp_301, temp_301);
                if((F32_isfinite((_S3686))))
                {
                    _S3665 = _S3686 != 0.0f;
                }
                else
                {
                    _S3665 = false;
                }
                if(_S3665)
                {
                    float3  * _S3687 = v_coeffs_41 + int(1);
                    float _S3688 = atomicAdd(&(_S3687->x), temp_301.x);
                    float _S3689 = atomicAdd(&(_S3687->y), temp_301.y);
                    float _S3690 = atomicAdd(&(_S3687->z), temp_301.z);
                }
                float3  temp_302 = make_float3 (-0.48860251903533936f * x_61) * _S3677;
                float _S3691 = dot_0(temp_302, temp_302);
                if((F32_isfinite((_S3691))))
                {
                    _S3665 = _S3691 != 0.0f;
                }
                else
                {
                    _S3665 = false;
                }
                if(_S3665)
                {
                    float3  * _S3692 = v_coeffs_41 + int(2);
                    float _S3693 = atomicAdd(&(_S3692->x), temp_302.x);
                    float _S3694 = atomicAdd(&(_S3692->y), temp_302.y);
                    float _S3695 = atomicAdd(&(_S3692->z), temp_302.z);
                }
                float _S3696 = -0.48860251903533936f * dot_0(*(coeffs_39 + int(2)), _S3677);
                float _S3697 = -0.48860251903533936f * dot_0(*(coeffs_39 + int(0)), _S3677);
                float _S3698 = 0.48860251903533936f * dot_0(*(coeffs_39 + int(1)), _S3677);
                if(degree_3 <= int(1))
                {
                    float3  dir_n_36 = make_float3 (x_61, y_54, z_55);
                    float3  v_dir_n_52 = make_float3 (_S3696, _S3697, _S3698);
                    v_viewdir_26 = (v_dir_n_52 - make_float3 (dot_0(v_dir_n_52, dir_n_36)) * dir_n_36) * make_float3 (inorm_3);
                    break;
                }
                float z2_31 = z_55 * z_55;
                float fTmp0B_44 = -1.09254848957061768f * z_55;
                float fC1_31 = x_61 * x_61 - y_54 * y_54;
                float _S3699 = 2.0f * x_61;
                float fS1_31 = _S3699 * y_54;
                float pSH6_40 = 0.94617468118667603f * z2_31 - 0.31539157032966614f;
                float pSH7_34 = fTmp0B_44 * x_61;
                float pSH5_34 = fTmp0B_44 * y_54;
                float pSH8_34 = 0.54627424478530884f * fC1_31;
                float pSH4_34 = 0.54627424478530884f * fS1_31;
                float3  temp_303 = make_float3 (pSH4_34) * _S3677;
                float _S3700 = dot_0(temp_303, temp_303);
                if((F32_isfinite((_S3700))))
                {
                    _S3665 = _S3700 != 0.0f;
                }
                else
                {
                    _S3665 = false;
                }
                if(_S3665)
                {
                    float3  * _S3701 = v_coeffs_41 + int(3);
                    float _S3702 = atomicAdd(&(_S3701->x), temp_303.x);
                    float _S3703 = atomicAdd(&(_S3701->y), temp_303.y);
                    float _S3704 = atomicAdd(&(_S3701->z), temp_303.z);
                }
                float3  temp_304 = make_float3 (pSH5_34) * _S3677;
                float _S3705 = dot_0(temp_304, temp_304);
                if((F32_isfinite((_S3705))))
                {
                    _S3665 = _S3705 != 0.0f;
                }
                else
                {
                    _S3665 = false;
                }
                if(_S3665)
                {
                    float3  * _S3706 = v_coeffs_41 + int(4);
                    float _S3707 = atomicAdd(&(_S3706->x), temp_304.x);
                    float _S3708 = atomicAdd(&(_S3706->y), temp_304.y);
                    float _S3709 = atomicAdd(&(_S3706->z), temp_304.z);
                }
                float3  temp_305 = make_float3 (pSH6_40) * _S3677;
                float _S3710 = dot_0(temp_305, temp_305);
                if((F32_isfinite((_S3710))))
                {
                    _S3665 = _S3710 != 0.0f;
                }
                else
                {
                    _S3665 = false;
                }
                if(_S3665)
                {
                    float3  * _S3711 = v_coeffs_41 + int(5);
                    float _S3712 = atomicAdd(&(_S3711->x), temp_305.x);
                    float _S3713 = atomicAdd(&(_S3711->y), temp_305.y);
                    float _S3714 = atomicAdd(&(_S3711->z), temp_305.z);
                }
                float3  temp_306 = make_float3 (pSH7_34) * _S3677;
                float _S3715 = dot_0(temp_306, temp_306);
                if((F32_isfinite((_S3715))))
                {
                    _S3665 = _S3715 != 0.0f;
                }
                else
                {
                    _S3665 = false;
                }
                if(_S3665)
                {
                    float3  * _S3716 = v_coeffs_41 + int(6);
                    float _S3717 = atomicAdd(&(_S3716->x), temp_306.x);
                    float _S3718 = atomicAdd(&(_S3716->y), temp_306.y);
                    float _S3719 = atomicAdd(&(_S3716->z), temp_306.z);
                }
                float3  temp_307 = make_float3 (pSH8_34) * _S3677;
                float _S3720 = dot_0(temp_307, temp_307);
                if((F32_isfinite((_S3720))))
                {
                    _S3665 = _S3720 != 0.0f;
                }
                else
                {
                    _S3665 = false;
                }
                if(_S3665)
                {
                    float3  * _S3721 = v_coeffs_41 + int(7);
                    float _S3722 = atomicAdd(&(_S3721->x), temp_307.x);
                    float _S3723 = atomicAdd(&(_S3721->y), temp_307.y);
                    float _S3724 = atomicAdd(&(_S3721->z), temp_307.z);
                }
                float fC1_y_17 = -2.0f * y_54;
                float fS1_x_17 = 2.0f * y_54;
                float pSH6_z_21 = 1.89234936237335205f * z_55;
                float pSH8_x_25 = 0.54627424478530884f * _S3699;
                float3  * _S3725 = coeffs_39 + int(3);
                float3  * _S3726 = coeffs_39 + int(7);
                float3  * _S3727 = coeffs_39 + int(6);
                float v_x_50 = _S3696 + dot_0(_S3677, make_float3 (0.54627424478530884f * fS1_x_17) * *_S3725 + make_float3 (pSH8_x_25) * *_S3726 + make_float3 (fTmp0B_44) * *_S3727);
                float3  * _S3728 = coeffs_39 + int(4);
                float v_y_50 = _S3697 + dot_0(_S3677, make_float3 (pSH8_x_25) * *_S3725 + make_float3 (0.54627424478530884f * fC1_y_17) * *_S3726 + make_float3 (fTmp0B_44) * *_S3728);
                float v_z_38 = _S3698 + dot_0(_S3677, make_float3 (pSH6_z_21) * *(coeffs_39 + int(5)) + make_float3 (-1.09254848957061768f * x_61) * *_S3727 + make_float3 (-1.09254848957061768f * y_54) * *_S3728);
                if(degree_3 <= int(2))
                {
                    float3  dir_n_37 = make_float3 (x_61, y_54, z_55);
                    float3  v_dir_n_53 = make_float3 (v_x_50, v_y_50, v_z_38);
                    v_viewdir_26 = (v_dir_n_53 - make_float3 (dot_0(v_dir_n_53, dir_n_37)) * dir_n_37) * make_float3 (inorm_3);
                    break;
                }
                float fTmp0C_31 = -2.28522896766662598f * z2_31 + 0.4570457935333252f;
                float fTmp1B_31 = 1.44530570507049561f * z_55;
                float fC2_18 = x_61 * fC1_31 - y_54 * fS1_31;
                float fS2_18 = x_61 * fS1_31 + y_54 * fC1_31;
                float pSH12_29 = z_55 * (1.86588168144226074f * z2_31 - 1.11952900886535645f);
                float pSH13_23 = fTmp0C_31 * x_61;
                float pSH11_23 = fTmp0C_31 * y_54;
                float pSH14_23 = fTmp1B_31 * fC1_31;
                float pSH10_23 = fTmp1B_31 * fS1_31;
                float pSH15_23 = -0.59004360437393188f * fC2_18;
                float pSH9_23 = -0.59004360437393188f * fS2_18;
                float3  temp_308 = make_float3 (pSH9_23) * _S3677;
                float _S3729 = dot_0(temp_308, temp_308);
                if((F32_isfinite((_S3729))))
                {
                    _S3665 = _S3729 != 0.0f;
                }
                else
                {
                    _S3665 = false;
                }
                if(_S3665)
                {
                    float3  * _S3730 = v_coeffs_41 + int(8);
                    float _S3731 = atomicAdd(&(_S3730->x), temp_308.x);
                    float _S3732 = atomicAdd(&(_S3730->y), temp_308.y);
                    float _S3733 = atomicAdd(&(_S3730->z), temp_308.z);
                }
                float3  temp_309 = make_float3 (pSH10_23) * _S3677;
                float _S3734 = dot_0(temp_309, temp_309);
                if((F32_isfinite((_S3734))))
                {
                    _S3665 = _S3734 != 0.0f;
                }
                else
                {
                    _S3665 = false;
                }
                if(_S3665)
                {
                    float3  * _S3735 = v_coeffs_41 + int(9);
                    float _S3736 = atomicAdd(&(_S3735->x), temp_309.x);
                    float _S3737 = atomicAdd(&(_S3735->y), temp_309.y);
                    float _S3738 = atomicAdd(&(_S3735->z), temp_309.z);
                }
                float3  temp_310 = make_float3 (pSH11_23) * _S3677;
                float _S3739 = dot_0(temp_310, temp_310);
                if((F32_isfinite((_S3739))))
                {
                    _S3665 = _S3739 != 0.0f;
                }
                else
                {
                    _S3665 = false;
                }
                if(_S3665)
                {
                    float3  * _S3740 = v_coeffs_41 + int(10);
                    float _S3741 = atomicAdd(&(_S3740->x), temp_310.x);
                    float _S3742 = atomicAdd(&(_S3740->y), temp_310.y);
                    float _S3743 = atomicAdd(&(_S3740->z), temp_310.z);
                }
                float3  temp_311 = make_float3 (pSH12_29) * _S3677;
                float _S3744 = dot_0(temp_311, temp_311);
                if((F32_isfinite((_S3744))))
                {
                    _S3665 = _S3744 != 0.0f;
                }
                else
                {
                    _S3665 = false;
                }
                if(_S3665)
                {
                    float3  * _S3745 = v_coeffs_41 + int(11);
                    float _S3746 = atomicAdd(&(_S3745->x), temp_311.x);
                    float _S3747 = atomicAdd(&(_S3745->y), temp_311.y);
                    float _S3748 = atomicAdd(&(_S3745->z), temp_311.z);
                }
                float3  temp_312 = make_float3 (pSH13_23) * _S3677;
                float _S3749 = dot_0(temp_312, temp_312);
                if((F32_isfinite((_S3749))))
                {
                    _S3665 = _S3749 != 0.0f;
                }
                else
                {
                    _S3665 = false;
                }
                if(_S3665)
                {
                    float3  * _S3750 = v_coeffs_41 + int(12);
                    float _S3751 = atomicAdd(&(_S3750->x), temp_312.x);
                    float _S3752 = atomicAdd(&(_S3750->y), temp_312.y);
                    float _S3753 = atomicAdd(&(_S3750->z), temp_312.z);
                }
                float3  temp_313 = make_float3 (pSH14_23) * _S3677;
                float _S3754 = dot_0(temp_313, temp_313);
                if((F32_isfinite((_S3754))))
                {
                    _S3665 = _S3754 != 0.0f;
                }
                else
                {
                    _S3665 = false;
                }
                if(_S3665)
                {
                    float3  * _S3755 = v_coeffs_41 + int(13);
                    float _S3756 = atomicAdd(&(_S3755->x), temp_313.x);
                    float _S3757 = atomicAdd(&(_S3755->y), temp_313.y);
                    float _S3758 = atomicAdd(&(_S3755->z), temp_313.z);
                }
                float3  temp_314 = make_float3 (pSH15_23) * _S3677;
                float _S3759 = dot_0(temp_314, temp_314);
                if((F32_isfinite((_S3759))))
                {
                    _S3665 = _S3759 != 0.0f;
                }
                else
                {
                    _S3665 = false;
                }
                if(_S3665)
                {
                    float3  * _S3760 = v_coeffs_41 + int(14);
                    float _S3761 = atomicAdd(&(_S3760->x), temp_314.x);
                    float _S3762 = atomicAdd(&(_S3760->y), temp_314.y);
                    float _S3763 = atomicAdd(&(_S3760->z), temp_314.z);
                }
                float fTmp0C_z_17 = -4.57045793533325195f * z_55;
                float _S3764 = x_61 * _S3699;
                float fC2_x_9 = fC1_31 + _S3764 - y_54 * fS1_x_17;
                float _S3765 = y_54 * _S3699;
                float fC2_y_9 = x_61 * fC1_y_17 - fS1_31 - _S3765;
                float fS2_x_9 = fS1_31 + x_61 * fS1_x_17 + _S3765;
                float fS2_y_9 = _S3764 + fC1_31 + y_54 * fC1_y_17;
                float pSH12_z_15 = 5.59764480590820312f * z2_31 - 1.11952900886535645f;
                float pSH14_x_17 = fTmp1B_31 * _S3699;
                float3  * _S3766 = coeffs_39 + int(8);
                float3  * _S3767 = coeffs_39 + int(14);
                float3  * _S3768 = coeffs_39 + int(9);
                float3  * _S3769 = coeffs_39 + int(13);
                float3  * _S3770 = coeffs_39 + int(12);
                float v_x_51 = v_x_50 + dot_0(_S3677, make_float3 (-0.59004360437393188f * fS2_x_9) * *_S3766 + make_float3 (-0.59004360437393188f * fC2_x_9) * *_S3767 + make_float3 (fTmp1B_31 * fS1_x_17) * *_S3768 + make_float3 (pSH14_x_17) * *_S3769 + make_float3 (fTmp0C_31) * *_S3770);
                float3  * _S3771 = coeffs_39 + int(10);
                float v_y_51 = v_y_50 + dot_0(_S3677, make_float3 (-0.59004360437393188f * fS2_y_9) * *_S3766 + make_float3 (-0.59004360437393188f * fC2_y_9) * *_S3767 + make_float3 (pSH14_x_17) * *_S3768 + make_float3 (fTmp1B_31 * fC1_y_17) * *_S3769 + make_float3 (fTmp0C_31) * *_S3771);
                float v_z_39 = v_z_38 + dot_0(_S3677, make_float3 (pSH12_z_15) * *(coeffs_39 + int(11)) + make_float3 (fTmp0C_z_17 * x_61) * *_S3770 + make_float3 (fTmp0C_z_17 * y_54) * *_S3771 + make_float3 (1.44530570507049561f * fC1_31) * *_S3769 + make_float3 (1.44530570507049561f * fS1_31) * *_S3768);
                if(degree_3 <= int(3))
                {
                    float3  dir_n_38 = make_float3 (x_61, y_54, z_55);
                    float3  v_dir_n_54 = make_float3 (v_x_51, v_y_51, v_z_39);
                    v_viewdir_26 = (v_dir_n_54 - make_float3 (dot_0(v_dir_n_54, dir_n_38)) * dir_n_38) * make_float3 (inorm_3);
                    break;
                }
                float fTmp0D_18 = z_55 * (-4.68332576751708984f * z2_31 + 2.00713968276977539f);
                float fTmp1C_18 = 3.31161141395568848f * z2_31 - 0.47308734059333801f;
                float fTmp2B_18 = -1.77013075351715088f * z_55;
                float pSH20_18 = 1.9843134880065918f * z_55 * pSH12_29 + -1.00623059272766113f * pSH6_40;
                float pSH21_12 = fTmp0D_18 * x_61;
                float pSH19_12 = fTmp0D_18 * y_54;
                float pSH22_12 = fTmp1C_18 * fC1_31;
                float pSH18_12 = fTmp1C_18 * fS1_31;
                float pSH23_12 = fTmp2B_18 * fC2_18;
                float pSH17_12 = fTmp2B_18 * fS2_18;
                float pSH24_12 = 0.62583571672439575f * (x_61 * fC2_18 - y_54 * fS2_18);
                float pSH16_12 = 0.62583571672439575f * (x_61 * fS2_18 + y_54 * fC2_18);
                float3  temp_315 = make_float3 (pSH16_12) * _S3677;
                float _S3772 = dot_0(temp_315, temp_315);
                if((F32_isfinite((_S3772))))
                {
                    _S3665 = _S3772 != 0.0f;
                }
                else
                {
                    _S3665 = false;
                }
                if(_S3665)
                {
                    float3  * _S3773 = v_coeffs_41 + int(15);
                    float _S3774 = atomicAdd(&(_S3773->x), temp_315.x);
                    float _S3775 = atomicAdd(&(_S3773->y), temp_315.y);
                    float _S3776 = atomicAdd(&(_S3773->z), temp_315.z);
                }
                float3  temp_316 = make_float3 (pSH17_12) * _S3677;
                float _S3777 = dot_0(temp_316, temp_316);
                if((F32_isfinite((_S3777))))
                {
                    _S3665 = _S3777 != 0.0f;
                }
                else
                {
                    _S3665 = false;
                }
                if(_S3665)
                {
                    float3  * _S3778 = v_coeffs_41 + int(16);
                    float _S3779 = atomicAdd(&(_S3778->x), temp_316.x);
                    float _S3780 = atomicAdd(&(_S3778->y), temp_316.y);
                    float _S3781 = atomicAdd(&(_S3778->z), temp_316.z);
                }
                float3  temp_317 = make_float3 (pSH18_12) * _S3677;
                float _S3782 = dot_0(temp_317, temp_317);
                if((F32_isfinite((_S3782))))
                {
                    _S3665 = _S3782 != 0.0f;
                }
                else
                {
                    _S3665 = false;
                }
                if(_S3665)
                {
                    float3  * _S3783 = v_coeffs_41 + int(17);
                    float _S3784 = atomicAdd(&(_S3783->x), temp_317.x);
                    float _S3785 = atomicAdd(&(_S3783->y), temp_317.y);
                    float _S3786 = atomicAdd(&(_S3783->z), temp_317.z);
                }
                float3  temp_318 = make_float3 (pSH19_12) * _S3677;
                float _S3787 = dot_0(temp_318, temp_318);
                if((F32_isfinite((_S3787))))
                {
                    _S3665 = _S3787 != 0.0f;
                }
                else
                {
                    _S3665 = false;
                }
                if(_S3665)
                {
                    float3  * _S3788 = v_coeffs_41 + int(18);
                    float _S3789 = atomicAdd(&(_S3788->x), temp_318.x);
                    float _S3790 = atomicAdd(&(_S3788->y), temp_318.y);
                    float _S3791 = atomicAdd(&(_S3788->z), temp_318.z);
                }
                float3  temp_319 = make_float3 (pSH20_18) * _S3677;
                float _S3792 = dot_0(temp_319, temp_319);
                if((F32_isfinite((_S3792))))
                {
                    _S3665 = _S3792 != 0.0f;
                }
                else
                {
                    _S3665 = false;
                }
                if(_S3665)
                {
                    float3  * _S3793 = v_coeffs_41 + int(19);
                    float _S3794 = atomicAdd(&(_S3793->x), temp_319.x);
                    float _S3795 = atomicAdd(&(_S3793->y), temp_319.y);
                    float _S3796 = atomicAdd(&(_S3793->z), temp_319.z);
                }
                float3  temp_320 = make_float3 (pSH21_12) * _S3677;
                float _S3797 = dot_0(temp_320, temp_320);
                if((F32_isfinite((_S3797))))
                {
                    _S3665 = _S3797 != 0.0f;
                }
                else
                {
                    _S3665 = false;
                }
                if(_S3665)
                {
                    float3  * _S3798 = v_coeffs_41 + int(20);
                    float _S3799 = atomicAdd(&(_S3798->x), temp_320.x);
                    float _S3800 = atomicAdd(&(_S3798->y), temp_320.y);
                    float _S3801 = atomicAdd(&(_S3798->z), temp_320.z);
                }
                float3  temp_321 = make_float3 (pSH22_12) * _S3677;
                float _S3802 = dot_0(temp_321, temp_321);
                if((F32_isfinite((_S3802))))
                {
                    _S3665 = _S3802 != 0.0f;
                }
                else
                {
                    _S3665 = false;
                }
                if(_S3665)
                {
                    float3  * _S3803 = v_coeffs_41 + int(21);
                    float _S3804 = atomicAdd(&(_S3803->x), temp_321.x);
                    float _S3805 = atomicAdd(&(_S3803->y), temp_321.y);
                    float _S3806 = atomicAdd(&(_S3803->z), temp_321.z);
                }
                float3  temp_322 = make_float3 (pSH23_12) * _S3677;
                float _S3807 = dot_0(temp_322, temp_322);
                if((F32_isfinite((_S3807))))
                {
                    _S3665 = _S3807 != 0.0f;
                }
                else
                {
                    _S3665 = false;
                }
                if(_S3665)
                {
                    float3  * _S3808 = v_coeffs_41 + int(22);
                    float _S3809 = atomicAdd(&(_S3808->x), temp_322.x);
                    float _S3810 = atomicAdd(&(_S3808->y), temp_322.y);
                    float _S3811 = atomicAdd(&(_S3808->z), temp_322.z);
                }
                float3  temp_323 = make_float3 (pSH24_12) * _S3677;
                float _S3812 = dot_0(temp_323, temp_323);
                if((F32_isfinite((_S3812))))
                {
                    _S3665 = _S3812 != 0.0f;
                }
                else
                {
                    _S3665 = false;
                }
                if(_S3665)
                {
                    float3  * _S3813 = v_coeffs_41 + int(23);
                    float _S3814 = atomicAdd(&(_S3813->x), temp_323.x);
                    float _S3815 = atomicAdd(&(_S3813->y), temp_323.y);
                    float _S3816 = atomicAdd(&(_S3813->z), temp_323.z);
                }
                float fTmp0D_z_9 = -14.04997730255126953f * z2_31 + 2.00713968276977539f;
                float fTmp1C_z_9 = 6.62322282791137695f * z_55;
                float pSH22_x_9 = fTmp1C_18 * _S3699;
                float3  * _S3817 = coeffs_39 + int(15);
                float3  * _S3818 = coeffs_39 + int(23);
                float3  * _S3819 = coeffs_39 + int(16);
                float3  * _S3820 = coeffs_39 + int(22);
                float3  * _S3821 = coeffs_39 + int(17);
                float3  * _S3822 = coeffs_39 + int(21);
                float3  * _S3823 = coeffs_39 + int(20);
                float3  * _S3824 = coeffs_39 + int(18);
                float3  dir_n_39 = make_float3 (x_61, y_54, z_55);
                float3  v_dir_n_55 = make_float3 (v_x_51 + dot_0(_S3677, make_float3 (0.62583571672439575f * (fS2_18 + y_54 * fC2_x_9 + x_61 * fS2_x_9)) * *_S3817 + make_float3 (0.62583571672439575f * (fC2_18 + x_61 * fC2_x_9 - y_54 * fS2_x_9)) * *_S3818 + make_float3 (fTmp2B_18 * fS2_x_9) * *_S3819 + make_float3 (fTmp2B_18 * fC2_x_9) * *_S3820 + make_float3 (fTmp1C_18 * fS1_x_17) * *_S3821 + make_float3 (pSH22_x_9) * *_S3822 + make_float3 (fTmp0D_18) * *_S3823), v_y_51 + dot_0(_S3677, make_float3 (0.62583571672439575f * (x_61 * fS2_y_9 + fC2_18 + y_54 * fC2_y_9)) * *_S3817 + make_float3 (0.62583571672439575f * (x_61 * fC2_y_9 - fS2_18 - y_54 * fS2_y_9)) * *_S3818 + make_float3 (fTmp2B_18 * fS2_y_9) * *_S3819 + make_float3 (fTmp2B_18 * fC2_y_9) * *_S3820 + make_float3 (pSH22_x_9) * *_S3821 + make_float3 (fTmp1C_18 * fC1_y_17) * *_S3822 + make_float3 (fTmp0D_18) * *_S3824), v_z_39 + dot_0(_S3677, make_float3 (1.9843134880065918f * (pSH12_29 + z_55 * pSH12_z_15) + -1.00623059272766113f * pSH6_z_21) * *(coeffs_39 + int(19)) + make_float3 (fTmp0D_z_9 * x_61) * *_S3823 + make_float3 (fTmp0D_z_9 * y_54) * *_S3824 + make_float3 (fTmp1C_z_9 * fC1_31) * *_S3822 + make_float3 (fTmp1C_z_9 * fS1_31) * *_S3821 + make_float3 (-1.77013075351715088f * fC2_18) * *_S3820 + make_float3 (-1.77013075351715088f * fS2_18) * *_S3819));
                v_viewdir_26 = (v_dir_n_55 - make_float3 (dot_0(v_dir_n_55, dir_n_39)) * dir_n_39) * make_float3 (inorm_3);
                break;
            }
            Matrix<float, 3, 3>  _S3825 = makeMatrix<float, 3, 3> (0.0f);
            (&_S3669)->primal_0 = _S3671;
            (&_S3669)->differential_0 = _S3825;
            DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S3826;
            (&_S3826)->primal_0 = _S3671;
            (&_S3826)->differential_0 = _S3825;
            float3  _S3827 = make_float3 (0.0f);
            (&_S3670)->primal_0 = t_62;
            (&_S3670)->differential_0 = _S3827;
            DiffPair_vectorx3Cfloatx2C3x3E_0 _S3828;
            (&_S3828)->primal_0 = t_62;
            (&_S3828)->differential_0 = _S3827;
            s_bwd_prop_mul_0(&_S3826, &_S3828, v_viewdir_26);
            Matrix<float, 3, 3>  _S3829 = transpose_0(_S3826.differential_0);
            *v_mean_41 = *v_mean_41 + v_viewdir_26;
            *v_R_41 = *v_R_41 + _S3829;
            *v_t_41 = *v_t_41 + _S3828.differential_0;
            break;
        }
        break;
    }
    for(;;)
    {
        if(lobes_2 <= int(0))
        {
            break;
        }
        float inorm_4 = (F32_rsqrt((dot_0(_S3666, _S3666))));
        float3  dir_7 = _S3666 * make_float3 (inorm_4);
        int l_2 = int(0);
        float3  v_dir_1 = _S3668;
        for(;;)
        {
            if(l_2 < lobes_2)
            {
            }
            else
            {
                break;
            }
            float3  v_rgb_1;
            int j_4 = sb_base_2 + int(2) * l_2;
            float3  v_tpb_1 = _S3668;
            float3  _S3830 = *(row_2.coeffs_35 + j_4);
            int _S3831 = j_4 + int(1);
            float3  _S3832 = *(row_2.coeffs_35 + _S3831);
            for(;;)
            {
                float _S3833 = _S3832.x;
                float st_2 = (F32_sin((_S3833)));
                float ct_1 = (F32_cos((_S3833)));
                float _S3834 = _S3832.y;
                float sp_1 = (F32_sin((_S3834)));
                float cp_1 = (F32_cos((_S3834)));
                float3  axis_1 = make_float3 (st_2 * cp_1, st_2 * sp_1, ct_1);
                float _S3835 = (F32_min((dot_0(dir_7, axis_1)), (1.0f)));
                if(!(_S3835 > 0.0f))
                {
                    v_rgb_1 = _S3668;
                    break;
                }
                float n_1 = 4.0f * (F32_exp(((F32_min((_S3832.z), (80.0f))))));
                float log_d_1 = (F32_log((_S3835)));
                float nl_1 = n_1 * log_d_1;
                float w_1 = (F32_exp((nl_1)));
                float3  _S3836 = make_float3 (1.0f);
                float3  _S3837 = make_float3 (w_1) * v_colors_42 * (_S3836 / (_S3836 + exp_0(make_float3 (-6.93147182464599609f) * _S3830)));
                float bx_6 = 6.93147182464599609f * _S3830.x;
                float bx_7 = 6.93147182464599609f * _S3830.y;
                float bx_8 = 6.93147182464599609f * _S3830.z;
                float s_1 = dot_0(v_colors_42, make_float3 (((F32_max((bx_6), (0.0f))) + (F32_log((1.0f + (F32_exp((- (F32_abs((bx_6)))))))))) / 6.93147182464599609f, ((F32_max((bx_7), (0.0f))) + (F32_log((1.0f + (F32_exp((- (F32_abs((bx_7)))))))))) / 6.93147182464599609f, ((F32_max((bx_8), (0.0f))) + (F32_log((1.0f + (F32_exp((- (F32_abs((bx_8)))))))))) / 6.93147182464599609f));
                float log_ds_1;
                if(n_1 < 1.0f)
                {
                    log_ds_1 = (F32_max((log_d_1), (-6.90775537490844727f)));
                }
                else
                {
                    log_ds_1 = log_d_1;
                }
                float g_1 = s_1 * n_1 * (F32_exp(((n_1 - 1.0f) * log_ds_1)));
                float3  _S3838 = v_dir_1 + make_float3 (g_1) * axis_1;
                *&((&v_tpb_1)->x) = *&((&v_tpb_1)->x) + g_1 * dot_0(dir_7, make_float3 (ct_1 * cp_1, ct_1 * sp_1, - st_2));
                *&((&v_tpb_1)->y) = *&((&v_tpb_1)->y) + g_1 * (dir_7.y * st_2 * cp_1 - dir_7.x * st_2 * sp_1);
                if(w_1 > 0.0f)
                {
                    _S3665 = nl_1 > -1.00000001504746622e+30f;
                }
                else
                {
                    _S3665 = false;
                }
                float _S3839;
                if(_S3665)
                {
                    _S3839 = s_1 * w_1 * nl_1;
                }
                else
                {
                    _S3839 = 0.0f;
                }
                *&((&v_tpb_1)->z) = *&((&v_tpb_1)->z) + _S3839;
                v_rgb_1 = _S3837;
                v_dir_1 = _S3838;
                break;
            }
            float _S3840 = dot_0(v_rgb_1, v_rgb_1);
            if((F32_isfinite((_S3840))))
            {
                _S3665 = _S3840 != 0.0f;
            }
            else
            {
                _S3665 = false;
            }
            if(_S3665)
            {
                float3  * _S3841 = v_coeffs_41 + j_4;
                float _S3842 = atomicAdd(&(_S3841->x), v_rgb_1.x);
                float _S3843 = atomicAdd(&(_S3841->y), v_rgb_1.y);
                float _S3844 = atomicAdd(&(_S3841->z), v_rgb_1.z);
            }
            float3  _S3845 = v_tpb_1;
            float _S3846 = dot_0(v_tpb_1, v_tpb_1);
            bool _S3847;
            if((F32_isfinite((_S3846))))
            {
                _S3847 = _S3846 != 0.0f;
            }
            else
            {
                _S3847 = false;
            }
            if(_S3847)
            {
                float3  * _S3848 = v_coeffs_41 + _S3831;
                float _S3849 = atomicAdd(&(_S3848->x), _S3845.x);
                float _S3850 = atomicAdd(&(_S3848->y), _S3845.y);
                float _S3851 = atomicAdd(&(_S3848->z), _S3845.z);
            }
            l_2 = l_2 + int(1);
        }
        float3  _S3852 = (v_dir_1 - make_float3 (dot_0(v_dir_1, dir_7)) * dir_7) * make_float3 (inorm_4);
        DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S3853 = _S3669;
        DiffPair_vectorx3Cfloatx2C3x3E_0 _S3854 = _S3670;
        s_bwd_prop_mul_0(&_S3853, &_S3854, _S3852);
        Matrix<float, 3, 3>  _S3855 = transpose_0(_S3853.differential_0);
        *v_mean_41 = *v_mean_41 + _S3852;
        *v_R_41 = *v_R_41 + _S3855;
        *v_t_41 = *v_t_41 + _S3854.differential_0;
        break;
    }
    return;
}

struct ColorRowQ8_0
{
    uchar * packed_32;
    float2  * bounds_32;
    longlong base_32;
    longlong bounds_stride_32;
    longlong pair_pitch_32;
};

inline __device__ ColorRowQ8_0 ColorRowQ8_x24init_0(uchar * packed_33, float2  * bounds_33, longlong base_33, longlong bounds_stride_33, longlong pair_pitch_33)
{
    ColorRowQ8_0 _S3856;
    (&_S3856)->packed_32 = packed_33;
    (&_S3856)->bounds_32 = bounds_33;
    (&_S3856)->base_32 = base_33;
    (&_S3856)->bounds_stride_32 = bounds_stride_33;
    (&_S3856)->pair_pitch_32 = pair_pitch_33;
    return _S3856;
}

inline __device__ float3  row_to_color_q8(int degree_4, int lobes_3, int sb_base_3, float3  mean_63, Matrix<float, 3, 3>  R_63, float3  t_63, float3  coeff_dc_68, uchar * packed_34, float2  * bounds_34, longlong base_34, longlong bounds_stride_34, longlong pair_pitch_34)
{
    float3  c_3;
    float3  _S3857;
    float3  _S3858;
    float3  _S3859;
    ColorRowQ8_0 row_3 = ColorRowQ8_x24init_0(packed_34, bounds_34, base_34, bounds_stride_34, pair_pitch_34);
    for(;;)
    {
        float3  _S3860 = mean_63 + mul_0(transpose_0(R_63), t_63);
        _S3857 = _S3860;
        for(;;)
        {
            float3  colors_102 = make_float3 (0.282094806432724f) * coeff_dc_68;
            if(degree_4 <= int(0))
            {
                c_3 = colors_102;
                break;
            }
            float _S3861 = _S3860.x;
            float _S3862 = _S3860.y;
            float _S3863 = _S3860.z;
            float inv_norm_55 = (F32_rsqrt((_S3861 * _S3861 + _S3862 * _S3862 + _S3863 * _S3863)));
            float x_62 = _S3861 * inv_norm_55;
            float y_55 = _S3862 * inv_norm_55;
            float z_56 = _S3863 * inv_norm_55;
            float _S3864 = - y_55;
            float3  _S3865 = _sh_load_q8_0(packed_34, bounds_34, base_34, int(0), bounds_stride_34, pair_pitch_34);
            float3  _S3866 = make_float3 (_S3864) * _S3865;
            float3  _S3867 = _sh_load_q8_0(packed_34, bounds_34, base_34, int(1), bounds_stride_34, pair_pitch_34);
            float3  _S3868 = _S3866 + make_float3 (z_56) * _S3867;
            float3  _S3869 = _sh_load_q8_0(packed_34, bounds_34, base_34, int(2), bounds_stride_34, pair_pitch_34);
            float3  colors_103 = colors_102 + make_float3 (0.48860251903533936f) * (_S3868 - make_float3 (x_62) * _S3869);
            if(degree_4 <= int(1))
            {
                c_3 = colors_103;
                break;
            }
            float z2_32 = z_56 * z_56;
            float fTmp0B_45 = -1.09254848957061768f * z_56;
            float fC1_32 = x_62 * x_62 - y_55 * y_55;
            float fS1_32 = 2.0f * x_62 * y_55;
            float pSH6_41 = 0.94617468118667603f * z2_32 - 0.31539157032966614f;
            float pSH7_35 = fTmp0B_45 * x_62;
            float pSH5_35 = fTmp0B_45 * y_55;
            float pSH8_35 = 0.54627424478530884f * fC1_32;
            float pSH4_35 = 0.54627424478530884f * fS1_32;
            float3  _S3870 = _sh_load_q8_0(packed_34, bounds_34, base_34, int(3), bounds_stride_34, pair_pitch_34);
            float3  _S3871 = make_float3 (pSH4_35) * _S3870;
            float3  _S3872 = _sh_load_q8_0(packed_34, bounds_34, base_34, int(4), bounds_stride_34, pair_pitch_34);
            float3  _S3873 = _S3871 + make_float3 (pSH5_35) * _S3872;
            float3  _S3874 = _sh_load_q8_0(packed_34, bounds_34, base_34, int(5), bounds_stride_34, pair_pitch_34);
            float3  _S3875 = _S3873 + make_float3 (pSH6_41) * _S3874;
            float3  _S3876 = _sh_load_q8_0(packed_34, bounds_34, base_34, int(6), bounds_stride_34, pair_pitch_34);
            float3  _S3877 = _S3875 + make_float3 (pSH7_35) * _S3876;
            float3  _S3878 = _sh_load_q8_0(packed_34, bounds_34, base_34, int(7), bounds_stride_34, pair_pitch_34);
            float3  colors_104 = colors_103 + (_S3877 + make_float3 (pSH8_35) * _S3878);
            if(degree_4 <= int(2))
            {
                c_3 = colors_104;
                break;
            }
            float fTmp0C_32 = -2.28522896766662598f * z2_32 + 0.4570457935333252f;
            float fTmp1B_32 = 1.44530570507049561f * z_56;
            float fC2_19 = x_62 * fC1_32 - y_55 * fS1_32;
            float fS2_19 = x_62 * fS1_32 + y_55 * fC1_32;
            float pSH12_30 = z_56 * (1.86588168144226074f * z2_32 - 1.11952900886535645f);
            float pSH13_24 = fTmp0C_32 * x_62;
            float pSH11_24 = fTmp0C_32 * y_55;
            float pSH14_24 = fTmp1B_32 * fC1_32;
            float pSH10_24 = fTmp1B_32 * fS1_32;
            float pSH15_24 = -0.59004360437393188f * fC2_19;
            float pSH9_24 = -0.59004360437393188f * fS2_19;
            float3  _S3879 = _sh_load_q8_0(packed_34, bounds_34, base_34, int(8), bounds_stride_34, pair_pitch_34);
            float3  _S3880 = make_float3 (pSH9_24) * _S3879;
            float3  _S3881 = _sh_load_q8_0(packed_34, bounds_34, base_34, int(9), bounds_stride_34, pair_pitch_34);
            float3  _S3882 = _S3880 + make_float3 (pSH10_24) * _S3881;
            float3  _S3883 = _sh_load_q8_0(packed_34, bounds_34, base_34, int(10), bounds_stride_34, pair_pitch_34);
            float3  _S3884 = _S3882 + make_float3 (pSH11_24) * _S3883;
            float3  _S3885 = _sh_load_q8_0(packed_34, bounds_34, base_34, int(11), bounds_stride_34, pair_pitch_34);
            float3  _S3886 = _S3884 + make_float3 (pSH12_30) * _S3885;
            float3  _S3887 = _sh_load_q8_0(packed_34, bounds_34, base_34, int(12), bounds_stride_34, pair_pitch_34);
            float3  _S3888 = _S3886 + make_float3 (pSH13_24) * _S3887;
            float3  _S3889 = _sh_load_q8_0(packed_34, bounds_34, base_34, int(13), bounds_stride_34, pair_pitch_34);
            float3  _S3890 = _S3888 + make_float3 (pSH14_24) * _S3889;
            float3  _S3891 = _sh_load_q8_0(packed_34, bounds_34, base_34, int(14), bounds_stride_34, pair_pitch_34);
            float3  colors_105 = colors_104 + (_S3890 + make_float3 (pSH15_24) * _S3891);
            if(degree_4 <= int(3))
            {
                c_3 = colors_105;
                break;
            }
            float fTmp0D_19 = z_56 * (-4.68332576751708984f * z2_32 + 2.00713968276977539f);
            float fTmp1C_19 = 3.31161141395568848f * z2_32 - 0.47308734059333801f;
            float fTmp2B_19 = -1.77013075351715088f * z_56;
            float pSH20_19 = 1.9843134880065918f * z_56 * pSH12_30 - 1.00623059272766113f * pSH6_41;
            float pSH21_13 = fTmp0D_19 * x_62;
            float pSH19_13 = fTmp0D_19 * y_55;
            float pSH22_13 = fTmp1C_19 * fC1_32;
            float pSH18_13 = fTmp1C_19 * fS1_32;
            float pSH23_13 = fTmp2B_19 * fC2_19;
            float pSH17_13 = fTmp2B_19 * fS2_19;
            float pSH24_13 = 0.62583571672439575f * (x_62 * fC2_19 - y_55 * fS2_19);
            float pSH16_13 = 0.62583571672439575f * (x_62 * fS2_19 + y_55 * fC2_19);
            float3  _S3892 = _sh_load_q8_0(packed_34, bounds_34, base_34, int(15), bounds_stride_34, pair_pitch_34);
            float3  _S3893 = make_float3 (pSH16_13) * _S3892;
            float3  _S3894 = _sh_load_q8_0(packed_34, bounds_34, base_34, int(16), bounds_stride_34, pair_pitch_34);
            float3  _S3895 = _S3893 + make_float3 (pSH17_13) * _S3894;
            float3  _S3896 = _sh_load_q8_0(packed_34, bounds_34, base_34, int(17), bounds_stride_34, pair_pitch_34);
            float3  _S3897 = _S3895 + make_float3 (pSH18_13) * _S3896;
            float3  _S3898 = _sh_load_q8_0(packed_34, bounds_34, base_34, int(18), bounds_stride_34, pair_pitch_34);
            float3  _S3899 = _S3897 + make_float3 (pSH19_13) * _S3898;
            float3  _S3900 = _sh_load_q8_0(packed_34, bounds_34, base_34, int(19), bounds_stride_34, pair_pitch_34);
            float3  _S3901 = _S3899 + make_float3 (pSH20_19) * _S3900;
            float3  _S3902 = _sh_load_q8_0(packed_34, bounds_34, base_34, int(20), bounds_stride_34, pair_pitch_34);
            float3  _S3903 = _S3901 + make_float3 (pSH21_13) * _S3902;
            float3  _S3904 = _sh_load_q8_0(packed_34, bounds_34, base_34, int(21), bounds_stride_34, pair_pitch_34);
            float3  _S3905 = _S3903 + make_float3 (pSH22_13) * _S3904;
            float3  _S3906 = _sh_load_q8_0(packed_34, bounds_34, base_34, int(22), bounds_stride_34, pair_pitch_34);
            float3  _S3907 = _S3905 + make_float3 (pSH23_13) * _S3906;
            float3  _S3908 = _sh_load_q8_0(packed_34, bounds_34, base_34, int(23), bounds_stride_34, pair_pitch_34);
            c_3 = colors_105 + (_S3907 + make_float3 (pSH24_13) * _S3908);
            break;
        }
        float3  _S3909 = c_3 + make_float3 (0.5f);
        float3  _S3910 = make_float3 (0.0f);
        _S3858 = _S3910;
        _S3859 = max_0(_S3909, _S3910);
        break;
    }
    for(;;)
    {
        if(lobes_3 <= int(0))
        {
            c_3 = _S3858;
            break;
        }
        float3  _S3911 = normalize_0(_S3857);
        int l_3 = int(0);
        c_3 = _S3858;
        for(;;)
        {
            if(l_3 < lobes_3)
            {
            }
            else
            {
                break;
            }
            float3  _S3912;
            int _S3913 = sb_base_3 + int(2) * l_3;
            float3  _S3914 = _sh_load_q8_0(row_3.packed_32, row_3.bounds_32, row_3.base_32, _S3913, row_3.bounds_stride_32, row_3.pair_pitch_32);
            float3  _S3915 = _sh_load_q8_0(row_3.packed_32, row_3.bounds_32, row_3.base_32, _S3913 + int(1), row_3.bounds_stride_32, row_3.pair_pitch_32);
            for(;;)
            {
                float _S3916 = _S3915.x;
                float _S3917 = _S3915.y;
                float st_3 = (F32_sin((_S3916)));
                float _S3918 = (F32_min((dot_0(_S3911, make_float3 (st_3 * (F32_cos((_S3917))), st_3 * (F32_sin((_S3917))), (F32_cos((_S3916)))))), (1.0f)));
                if(!(_S3918 > 0.0f))
                {
                    _S3912 = _S3858;
                    break;
                }
                float bx_9 = 6.93147182464599609f * _S3914.x;
                float bx_10 = 6.93147182464599609f * _S3914.y;
                float bx_11 = 6.93147182464599609f * _S3914.z;
                _S3912 = make_float3 ((F32_pow((_S3918), (4.0f * (F32_exp(((F32_min((_S3915.z), (80.0f)))))))))) * make_float3 (((F32_max((bx_9), (0.0f))) + (F32_log((1.0f + (F32_exp((- (F32_abs((bx_9)))))))))) / 6.93147182464599609f, ((F32_max((bx_10), (0.0f))) + (F32_log((1.0f + (F32_exp((- (F32_abs((bx_10)))))))))) / 6.93147182464599609f, ((F32_max((bx_11), (0.0f))) + (F32_log((1.0f + (F32_exp((- (F32_abs((bx_11)))))))))) / 6.93147182464599609f);
                break;
            }
            float3  c_4 = c_3 + _S3912;
            l_3 = l_3 + int(1);
            c_3 = c_4;
        }
        break;
    }
    return _S3859 + c_3;
}

inline __device__ void row_to_color_q8_vjp_inplace(int degree_5, int lobes_4, int sb_base_4, float3  mean_64, Matrix<float, 3, 3>  R_64, float3  t_64, float3  coeff_dc_69, uchar * packed_35, float2  * bounds_35, longlong base_35, longlong bounds_stride_35, longlong pair_pitch_35, float3  v_colors_43, float3  * v_coeff_dc_42, float3  * v_coeffs_42, float3  * v_mean_42, Matrix<float, 3, 3>  * v_R_42, float3  * v_t_42)
{
    float3  _S3919;
    bool _S3920;
    float3  _S3921;
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S3922;
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S3923;
    ColorRowQ8_0 row_4 = ColorRowQ8_x24init_0(packed_35, bounds_35, base_35, bounds_stride_35, pair_pitch_35);
    for(;;)
    {
        for(;;)
        {
            float3  v_viewdir_28;
            Matrix<float, 3, 3>  _S3924 = transpose_0(R_64);
            float3  _S3925 = mean_64 + mul_0(_S3924, t_64);
            _S3919 = _S3925;
            for(;;)
            {
                float3  colors_106 = make_float3 (0.282094806432724f) * coeff_dc_69;
                bool _S3926 = degree_5 <= int(0);
                _S3920 = _S3926;
                if(_S3926)
                {
                    v_viewdir_28 = colors_106;
                    break;
                }
                float _S3927 = _S3925.x;
                float _S3928 = _S3925.y;
                float _S3929 = _S3925.z;
                float inv_norm_56 = (F32_rsqrt((_S3927 * _S3927 + _S3928 * _S3928 + _S3929 * _S3929)));
                float x_63 = _S3927 * inv_norm_56;
                float y_56 = _S3928 * inv_norm_56;
                float z_57 = _S3929 * inv_norm_56;
                float _S3930 = - y_56;
                float3  _S3931 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(0), bounds_stride_35, pair_pitch_35);
                float3  _S3932 = make_float3 (_S3930) * _S3931;
                float3  _S3933 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(1), bounds_stride_35, pair_pitch_35);
                float3  _S3934 = _S3932 + make_float3 (z_57) * _S3933;
                float3  _S3935 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(2), bounds_stride_35, pair_pitch_35);
                float3  colors_107 = colors_106 + make_float3 (0.48860251903533936f) * (_S3934 - make_float3 (x_63) * _S3935);
                if(degree_5 <= int(1))
                {
                    v_viewdir_28 = colors_107;
                    break;
                }
                float z2_33 = z_57 * z_57;
                float fTmp0B_46 = -1.09254848957061768f * z_57;
                float fC1_33 = x_63 * x_63 - y_56 * y_56;
                float fS1_33 = 2.0f * x_63 * y_56;
                float pSH6_42 = 0.94617468118667603f * z2_33 - 0.31539157032966614f;
                float pSH7_36 = fTmp0B_46 * x_63;
                float pSH5_36 = fTmp0B_46 * y_56;
                float pSH8_36 = 0.54627424478530884f * fC1_33;
                float pSH4_36 = 0.54627424478530884f * fS1_33;
                float3  _S3936 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(3), bounds_stride_35, pair_pitch_35);
                float3  _S3937 = make_float3 (pSH4_36) * _S3936;
                float3  _S3938 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(4), bounds_stride_35, pair_pitch_35);
                float3  _S3939 = _S3937 + make_float3 (pSH5_36) * _S3938;
                float3  _S3940 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(5), bounds_stride_35, pair_pitch_35);
                float3  _S3941 = _S3939 + make_float3 (pSH6_42) * _S3940;
                float3  _S3942 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(6), bounds_stride_35, pair_pitch_35);
                float3  _S3943 = _S3941 + make_float3 (pSH7_36) * _S3942;
                float3  _S3944 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(7), bounds_stride_35, pair_pitch_35);
                float3  colors_108 = colors_107 + (_S3943 + make_float3 (pSH8_36) * _S3944);
                if(degree_5 <= int(2))
                {
                    v_viewdir_28 = colors_108;
                    break;
                }
                float fTmp0C_33 = -2.28522896766662598f * z2_33 + 0.4570457935333252f;
                float fTmp1B_33 = 1.44530570507049561f * z_57;
                float fC2_20 = x_63 * fC1_33 - y_56 * fS1_33;
                float fS2_20 = x_63 * fS1_33 + y_56 * fC1_33;
                float pSH12_31 = z_57 * (1.86588168144226074f * z2_33 - 1.11952900886535645f);
                float pSH13_25 = fTmp0C_33 * x_63;
                float pSH11_25 = fTmp0C_33 * y_56;
                float pSH14_25 = fTmp1B_33 * fC1_33;
                float pSH10_25 = fTmp1B_33 * fS1_33;
                float pSH15_25 = -0.59004360437393188f * fC2_20;
                float pSH9_25 = -0.59004360437393188f * fS2_20;
                float3  _S3945 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(8), bounds_stride_35, pair_pitch_35);
                float3  _S3946 = make_float3 (pSH9_25) * _S3945;
                float3  _S3947 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(9), bounds_stride_35, pair_pitch_35);
                float3  _S3948 = _S3946 + make_float3 (pSH10_25) * _S3947;
                float3  _S3949 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(10), bounds_stride_35, pair_pitch_35);
                float3  _S3950 = _S3948 + make_float3 (pSH11_25) * _S3949;
                float3  _S3951 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(11), bounds_stride_35, pair_pitch_35);
                float3  _S3952 = _S3950 + make_float3 (pSH12_31) * _S3951;
                float3  _S3953 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(12), bounds_stride_35, pair_pitch_35);
                float3  _S3954 = _S3952 + make_float3 (pSH13_25) * _S3953;
                float3  _S3955 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(13), bounds_stride_35, pair_pitch_35);
                float3  _S3956 = _S3954 + make_float3 (pSH14_25) * _S3955;
                float3  _S3957 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(14), bounds_stride_35, pair_pitch_35);
                float3  colors_109 = colors_108 + (_S3956 + make_float3 (pSH15_25) * _S3957);
                if(degree_5 <= int(3))
                {
                    v_viewdir_28 = colors_109;
                    break;
                }
                float fTmp0D_20 = z_57 * (-4.68332576751708984f * z2_33 + 2.00713968276977539f);
                float fTmp1C_20 = 3.31161141395568848f * z2_33 - 0.47308734059333801f;
                float fTmp2B_20 = -1.77013075351715088f * z_57;
                float pSH20_20 = 1.9843134880065918f * z_57 * pSH12_31 - 1.00623059272766113f * pSH6_42;
                float pSH21_14 = fTmp0D_20 * x_63;
                float pSH19_14 = fTmp0D_20 * y_56;
                float pSH22_14 = fTmp1C_20 * fC1_33;
                float pSH18_14 = fTmp1C_20 * fS1_33;
                float pSH23_14 = fTmp2B_20 * fC2_20;
                float pSH17_14 = fTmp2B_20 * fS2_20;
                float pSH24_14 = 0.62583571672439575f * (x_63 * fC2_20 - y_56 * fS2_20);
                float pSH16_14 = 0.62583571672439575f * (x_63 * fS2_20 + y_56 * fC2_20);
                float3  _S3958 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(15), bounds_stride_35, pair_pitch_35);
                float3  _S3959 = make_float3 (pSH16_14) * _S3958;
                float3  _S3960 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(16), bounds_stride_35, pair_pitch_35);
                float3  _S3961 = _S3959 + make_float3 (pSH17_14) * _S3960;
                float3  _S3962 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(17), bounds_stride_35, pair_pitch_35);
                float3  _S3963 = _S3961 + make_float3 (pSH18_14) * _S3962;
                float3  _S3964 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(18), bounds_stride_35, pair_pitch_35);
                float3  _S3965 = _S3963 + make_float3 (pSH19_14) * _S3964;
                float3  _S3966 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(19), bounds_stride_35, pair_pitch_35);
                float3  _S3967 = _S3965 + make_float3 (pSH20_20) * _S3966;
                float3  _S3968 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(20), bounds_stride_35, pair_pitch_35);
                float3  _S3969 = _S3967 + make_float3 (pSH21_14) * _S3968;
                float3  _S3970 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(21), bounds_stride_35, pair_pitch_35);
                float3  _S3971 = _S3969 + make_float3 (pSH22_14) * _S3970;
                float3  _S3972 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(22), bounds_stride_35, pair_pitch_35);
                float3  _S3973 = _S3971 + make_float3 (pSH23_14) * _S3972;
                float3  _S3974 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(23), bounds_stride_35, pair_pitch_35);
                v_viewdir_28 = colors_109 + (_S3973 + make_float3 (pSH24_14) * _S3974);
                break;
            }
            float3  _S3975 = v_colors_43 * make_float3 (float((v_viewdir_28.x) >= -0.5f), float((v_viewdir_28.y) >= -0.5f), float((v_viewdir_28.z) >= -0.5f));
            float3  v_viewdir_29 = make_float3 (0.0f);
            _S3921 = v_viewdir_29;
            for(;;)
            {
                *v_coeff_dc_42 = *v_coeff_dc_42 + make_float3 (0.282094806432724f) * _S3975;
                if(_S3920)
                {
                    v_viewdir_28 = v_viewdir_29;
                    break;
                }
                float _S3976 = _S3925.x;
                float _S3977 = _S3925.y;
                float _S3978 = _S3925.z;
                float inorm_5 = (F32_rsqrt((_S3976 * _S3976 + _S3977 * _S3977 + _S3978 * _S3978)));
                float x_64 = _S3976 * inorm_5;
                float y_57 = _S3977 * inorm_5;
                float z_58 = _S3978 * inorm_5;
                float3  * _S3979 = v_coeffs_42 + int(0);
                *_S3979 = *_S3979 + make_float3 (-0.48860251903533936f * y_57) * _S3975;
                float3  * _S3980 = v_coeffs_42 + int(1);
                *_S3980 = *_S3980 + make_float3 (0.48860251903533936f * z_58) * _S3975;
                float3  * _S3981 = v_coeffs_42 + int(2);
                *_S3981 = *_S3981 + make_float3 (-0.48860251903533936f * x_64) * _S3975;
                float3  _S3982 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(2), bounds_stride_35, pair_pitch_35);
                float _S3983 = -0.48860251903533936f * dot_0(_S3982, _S3975);
                float3  _S3984 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(0), bounds_stride_35, pair_pitch_35);
                float _S3985 = -0.48860251903533936f * dot_0(_S3984, _S3975);
                float3  _S3986 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(1), bounds_stride_35, pair_pitch_35);
                float _S3987 = 0.48860251903533936f * dot_0(_S3986, _S3975);
                if(degree_5 <= int(1))
                {
                    float3  dir_n_40 = make_float3 (x_64, y_57, z_58);
                    float3  v_dir_n_56 = make_float3 (_S3983, _S3985, _S3987);
                    v_viewdir_28 = (v_dir_n_56 - make_float3 (dot_0(v_dir_n_56, dir_n_40)) * dir_n_40) * make_float3 (inorm_5);
                    break;
                }
                float z2_34 = z_58 * z_58;
                float fTmp0B_47 = -1.09254848957061768f * z_58;
                float fC1_34 = x_64 * x_64 - y_57 * y_57;
                float _S3988 = 2.0f * x_64;
                float fS1_34 = _S3988 * y_57;
                float pSH6_43 = 0.94617468118667603f * z2_34 - 0.31539157032966614f;
                float pSH7_37 = fTmp0B_47 * x_64;
                float pSH5_37 = fTmp0B_47 * y_57;
                float pSH8_37 = 0.54627424478530884f * fC1_34;
                float pSH4_37 = 0.54627424478530884f * fS1_34;
                float3  * _S3989 = v_coeffs_42 + int(3);
                *_S3989 = *_S3989 + make_float3 (pSH4_37) * _S3975;
                float3  * _S3990 = v_coeffs_42 + int(4);
                *_S3990 = *_S3990 + make_float3 (pSH5_37) * _S3975;
                float3  * _S3991 = v_coeffs_42 + int(5);
                *_S3991 = *_S3991 + make_float3 (pSH6_43) * _S3975;
                float3  * _S3992 = v_coeffs_42 + int(6);
                *_S3992 = *_S3992 + make_float3 (pSH7_37) * _S3975;
                float3  * _S3993 = v_coeffs_42 + int(7);
                *_S3993 = *_S3993 + make_float3 (pSH8_37) * _S3975;
                float fC1_y_18 = -2.0f * y_57;
                float fS1_x_18 = 2.0f * y_57;
                float pSH6_z_22 = 1.89234936237335205f * z_58;
                float pSH7_z_18 = -1.09254848957061768f * x_64;
                float pSH5_z_18 = -1.09254848957061768f * y_57;
                float pSH8_x_26 = 0.54627424478530884f * _S3988;
                float pSH8_y_18 = 0.54627424478530884f * fC1_y_18;
                float pSH4_x_18 = 0.54627424478530884f * fS1_x_18;
                float3  _S3994 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(3), bounds_stride_35, pair_pitch_35);
                float3  _S3995 = make_float3 (pSH4_x_18) * _S3994;
                float3  _S3996 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(7), bounds_stride_35, pair_pitch_35);
                float3  _S3997 = _S3995 + make_float3 (pSH8_x_26) * _S3996;
                float3  _S3998 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(6), bounds_stride_35, pair_pitch_35);
                float v_x_52 = _S3983 + dot_0(_S3975, _S3997 + make_float3 (fTmp0B_47) * _S3998);
                float3  _S3999 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(3), bounds_stride_35, pair_pitch_35);
                float3  _S4000 = make_float3 (pSH8_x_26) * _S3999;
                float3  _S4001 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(7), bounds_stride_35, pair_pitch_35);
                float3  _S4002 = _S4000 + make_float3 (pSH8_y_18) * _S4001;
                float3  _S4003 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(4), bounds_stride_35, pair_pitch_35);
                float v_y_52 = _S3985 + dot_0(_S3975, _S4002 + make_float3 (fTmp0B_47) * _S4003);
                float3  _S4004 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(5), bounds_stride_35, pair_pitch_35);
                float3  _S4005 = make_float3 (pSH6_z_22) * _S4004;
                float3  _S4006 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(6), bounds_stride_35, pair_pitch_35);
                float3  _S4007 = _S4005 + make_float3 (pSH7_z_18) * _S4006;
                float3  _S4008 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(4), bounds_stride_35, pair_pitch_35);
                float v_z_40 = _S3987 + dot_0(_S3975, _S4007 + make_float3 (pSH5_z_18) * _S4008);
                if(degree_5 <= int(2))
                {
                    float3  dir_n_41 = make_float3 (x_64, y_57, z_58);
                    float3  v_dir_n_57 = make_float3 (v_x_52, v_y_52, v_z_40);
                    v_viewdir_28 = (v_dir_n_57 - make_float3 (dot_0(v_dir_n_57, dir_n_41)) * dir_n_41) * make_float3 (inorm_5);
                    break;
                }
                float fTmp0C_34 = -2.28522896766662598f * z2_34 + 0.4570457935333252f;
                float fTmp1B_34 = 1.44530570507049561f * z_58;
                float fC2_21 = x_64 * fC1_34 - y_57 * fS1_34;
                float fS2_21 = x_64 * fS1_34 + y_57 * fC1_34;
                float pSH12_32 = z_58 * (1.86588168144226074f * z2_34 - 1.11952900886535645f);
                float pSH13_26 = fTmp0C_34 * x_64;
                float pSH11_26 = fTmp0C_34 * y_57;
                float pSH14_26 = fTmp1B_34 * fC1_34;
                float pSH10_26 = fTmp1B_34 * fS1_34;
                float pSH15_26 = -0.59004360437393188f * fC2_21;
                float pSH9_26 = -0.59004360437393188f * fS2_21;
                float3  * _S4009 = v_coeffs_42 + int(8);
                *_S4009 = *_S4009 + make_float3 (pSH9_26) * _S3975;
                float3  * _S4010 = v_coeffs_42 + int(9);
                *_S4010 = *_S4010 + make_float3 (pSH10_26) * _S3975;
                float3  * _S4011 = v_coeffs_42 + int(10);
                *_S4011 = *_S4011 + make_float3 (pSH11_26) * _S3975;
                float3  * _S4012 = v_coeffs_42 + int(11);
                *_S4012 = *_S4012 + make_float3 (pSH12_32) * _S3975;
                float3  * _S4013 = v_coeffs_42 + int(12);
                *_S4013 = *_S4013 + make_float3 (pSH13_26) * _S3975;
                float3  * _S4014 = v_coeffs_42 + int(13);
                *_S4014 = *_S4014 + make_float3 (pSH14_26) * _S3975;
                float3  * _S4015 = v_coeffs_42 + int(14);
                *_S4015 = *_S4015 + make_float3 (pSH15_26) * _S3975;
                float fTmp0C_z_18 = -4.57045793533325195f * z_58;
                float _S4016 = x_64 * _S3988;
                float fC2_x_10 = fC1_34 + _S4016 - y_57 * fS1_x_18;
                float _S4017 = y_57 * _S3988;
                float fC2_y_10 = x_64 * fC1_y_18 - fS1_34 - _S4017;
                float fS2_x_10 = fS1_34 + x_64 * fS1_x_18 + _S4017;
                float fS2_y_10 = _S4016 + fC1_34 + y_57 * fC1_y_18;
                float pSH12_z_16 = 5.59764480590820312f * z2_34 - 1.11952900886535645f;
                float pSH13_z_12 = fTmp0C_z_18 * x_64;
                float pSH11_z_12 = fTmp0C_z_18 * y_57;
                float pSH14_x_18 = fTmp1B_34 * _S3988;
                float pSH14_y_12 = fTmp1B_34 * fC1_y_18;
                float pSH14_z_12 = 1.44530570507049561f * fC1_34;
                float pSH10_x_12 = fTmp1B_34 * fS1_x_18;
                float pSH10_z_12 = 1.44530570507049561f * fS1_34;
                float pSH15_x_12 = -0.59004360437393188f * fC2_x_10;
                float pSH15_y_12 = -0.59004360437393188f * fC2_y_10;
                float pSH9_x_12 = -0.59004360437393188f * fS2_x_10;
                float pSH9_y_12 = -0.59004360437393188f * fS2_y_10;
                float3  _S4018 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(8), bounds_stride_35, pair_pitch_35);
                float3  _S4019 = make_float3 (pSH9_x_12) * _S4018;
                float3  _S4020 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(14), bounds_stride_35, pair_pitch_35);
                float3  _S4021 = _S4019 + make_float3 (pSH15_x_12) * _S4020;
                float3  _S4022 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(9), bounds_stride_35, pair_pitch_35);
                float3  _S4023 = _S4021 + make_float3 (pSH10_x_12) * _S4022;
                float3  _S4024 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(13), bounds_stride_35, pair_pitch_35);
                float3  _S4025 = _S4023 + make_float3 (pSH14_x_18) * _S4024;
                float3  _S4026 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(12), bounds_stride_35, pair_pitch_35);
                float v_x_53 = v_x_52 + dot_0(_S3975, _S4025 + make_float3 (fTmp0C_34) * _S4026);
                float3  _S4027 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(8), bounds_stride_35, pair_pitch_35);
                float3  _S4028 = make_float3 (pSH9_y_12) * _S4027;
                float3  _S4029 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(14), bounds_stride_35, pair_pitch_35);
                float3  _S4030 = _S4028 + make_float3 (pSH15_y_12) * _S4029;
                float3  _S4031 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(9), bounds_stride_35, pair_pitch_35);
                float3  _S4032 = _S4030 + make_float3 (pSH14_x_18) * _S4031;
                float3  _S4033 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(13), bounds_stride_35, pair_pitch_35);
                float3  _S4034 = _S4032 + make_float3 (pSH14_y_12) * _S4033;
                float3  _S4035 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(10), bounds_stride_35, pair_pitch_35);
                float v_y_53 = v_y_52 + dot_0(_S3975, _S4034 + make_float3 (fTmp0C_34) * _S4035);
                float3  _S4036 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(11), bounds_stride_35, pair_pitch_35);
                float3  _S4037 = make_float3 (pSH12_z_16) * _S4036;
                float3  _S4038 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(12), bounds_stride_35, pair_pitch_35);
                float3  _S4039 = _S4037 + make_float3 (pSH13_z_12) * _S4038;
                float3  _S4040 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(10), bounds_stride_35, pair_pitch_35);
                float3  _S4041 = _S4039 + make_float3 (pSH11_z_12) * _S4040;
                float3  _S4042 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(13), bounds_stride_35, pair_pitch_35);
                float3  _S4043 = _S4041 + make_float3 (pSH14_z_12) * _S4042;
                float3  _S4044 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(9), bounds_stride_35, pair_pitch_35);
                float v_z_41 = v_z_40 + dot_0(_S3975, _S4043 + make_float3 (pSH10_z_12) * _S4044);
                if(degree_5 <= int(3))
                {
                    float3  dir_n_42 = make_float3 (x_64, y_57, z_58);
                    float3  v_dir_n_58 = make_float3 (v_x_53, v_y_53, v_z_41);
                    v_viewdir_28 = (v_dir_n_58 - make_float3 (dot_0(v_dir_n_58, dir_n_42)) * dir_n_42) * make_float3 (inorm_5);
                    break;
                }
                float fTmp0D_21 = z_58 * (-4.68332576751708984f * z2_34 + 2.00713968276977539f);
                float fTmp1C_21 = 3.31161141395568848f * z2_34 - 0.47308734059333801f;
                float fTmp2B_21 = -1.77013075351715088f * z_58;
                float pSH20_21 = 1.9843134880065918f * z_58 * pSH12_32 + -1.00623059272766113f * pSH6_43;
                float pSH21_15 = fTmp0D_21 * x_64;
                float pSH19_15 = fTmp0D_21 * y_57;
                float pSH22_15 = fTmp1C_21 * fC1_34;
                float pSH18_15 = fTmp1C_21 * fS1_34;
                float pSH23_15 = fTmp2B_21 * fC2_21;
                float pSH17_15 = fTmp2B_21 * fS2_21;
                float pSH24_15 = 0.62583571672439575f * (x_64 * fC2_21 - y_57 * fS2_21);
                float pSH16_15 = 0.62583571672439575f * (x_64 * fS2_21 + y_57 * fC2_21);
                float3  * _S4045 = v_coeffs_42 + int(15);
                *_S4045 = *_S4045 + make_float3 (pSH16_15) * _S3975;
                float3  * _S4046 = v_coeffs_42 + int(16);
                *_S4046 = *_S4046 + make_float3 (pSH17_15) * _S3975;
                float3  * _S4047 = v_coeffs_42 + int(17);
                *_S4047 = *_S4047 + make_float3 (pSH18_15) * _S3975;
                float3  * _S4048 = v_coeffs_42 + int(18);
                *_S4048 = *_S4048 + make_float3 (pSH19_15) * _S3975;
                float3  * _S4049 = v_coeffs_42 + int(19);
                *_S4049 = *_S4049 + make_float3 (pSH20_21) * _S3975;
                float3  * _S4050 = v_coeffs_42 + int(20);
                *_S4050 = *_S4050 + make_float3 (pSH21_15) * _S3975;
                float3  * _S4051 = v_coeffs_42 + int(21);
                *_S4051 = *_S4051 + make_float3 (pSH22_15) * _S3975;
                float3  * _S4052 = v_coeffs_42 + int(22);
                *_S4052 = *_S4052 + make_float3 (pSH23_15) * _S3975;
                float3  * _S4053 = v_coeffs_42 + int(23);
                *_S4053 = *_S4053 + make_float3 (pSH24_15) * _S3975;
                float fTmp0D_z_10 = -14.04997730255126953f * z2_34 + 2.00713968276977539f;
                float fTmp1C_z_10 = 6.62322282791137695f * z_58;
                float pSH20_z_6 = 1.9843134880065918f * (pSH12_32 + z_58 * pSH12_z_16) + -1.00623059272766113f * pSH6_z_22;
                float pSH21_z_6 = fTmp0D_z_10 * x_64;
                float pSH19_z_6 = fTmp0D_z_10 * y_57;
                float pSH22_x_10 = fTmp1C_21 * _S3988;
                float pSH22_y_6 = fTmp1C_21 * fC1_y_18;
                float pSH22_z_6 = fTmp1C_z_10 * fC1_34;
                float pSH18_x_6 = fTmp1C_21 * fS1_x_18;
                float pSH18_z_6 = fTmp1C_z_10 * fS1_34;
                float pSH23_x_6 = fTmp2B_21 * fC2_x_10;
                float pSH23_y_6 = fTmp2B_21 * fC2_y_10;
                float pSH23_z_6 = -1.77013075351715088f * fC2_21;
                float pSH17_x_6 = fTmp2B_21 * fS2_x_10;
                float pSH17_y_6 = fTmp2B_21 * fS2_y_10;
                float pSH17_z_6 = -1.77013075351715088f * fS2_21;
                float pSH24_x_6 = 0.62583571672439575f * (fC2_21 + x_64 * fC2_x_10 - y_57 * fS2_x_10);
                float pSH24_y_6 = 0.62583571672439575f * (x_64 * fC2_y_10 - fS2_21 - y_57 * fS2_y_10);
                float pSH16_x_6 = 0.62583571672439575f * (fS2_21 + y_57 * fC2_x_10 + x_64 * fS2_x_10);
                float pSH16_y_6 = 0.62583571672439575f * (x_64 * fS2_y_10 + fC2_21 + y_57 * fC2_y_10);
                float3  _S4054 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(15), bounds_stride_35, pair_pitch_35);
                float3  _S4055 = make_float3 (pSH16_x_6) * _S4054;
                float3  _S4056 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(23), bounds_stride_35, pair_pitch_35);
                float3  _S4057 = _S4055 + make_float3 (pSH24_x_6) * _S4056;
                float3  _S4058 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(16), bounds_stride_35, pair_pitch_35);
                float3  _S4059 = _S4057 + make_float3 (pSH17_x_6) * _S4058;
                float3  _S4060 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(22), bounds_stride_35, pair_pitch_35);
                float3  _S4061 = _S4059 + make_float3 (pSH23_x_6) * _S4060;
                float3  _S4062 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(17), bounds_stride_35, pair_pitch_35);
                float3  _S4063 = _S4061 + make_float3 (pSH18_x_6) * _S4062;
                float3  _S4064 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(21), bounds_stride_35, pair_pitch_35);
                float3  _S4065 = _S4063 + make_float3 (pSH22_x_10) * _S4064;
                float3  _S4066 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(20), bounds_stride_35, pair_pitch_35);
                float v_x_54 = v_x_53 + dot_0(_S3975, _S4065 + make_float3 (fTmp0D_21) * _S4066);
                float3  _S4067 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(15), bounds_stride_35, pair_pitch_35);
                float3  _S4068 = make_float3 (pSH16_y_6) * _S4067;
                float3  _S4069 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(23), bounds_stride_35, pair_pitch_35);
                float3  _S4070 = _S4068 + make_float3 (pSH24_y_6) * _S4069;
                float3  _S4071 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(16), bounds_stride_35, pair_pitch_35);
                float3  _S4072 = _S4070 + make_float3 (pSH17_y_6) * _S4071;
                float3  _S4073 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(22), bounds_stride_35, pair_pitch_35);
                float3  _S4074 = _S4072 + make_float3 (pSH23_y_6) * _S4073;
                float3  _S4075 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(17), bounds_stride_35, pair_pitch_35);
                float3  _S4076 = _S4074 + make_float3 (pSH22_x_10) * _S4075;
                float3  _S4077 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(21), bounds_stride_35, pair_pitch_35);
                float3  _S4078 = _S4076 + make_float3 (pSH22_y_6) * _S4077;
                float3  _S4079 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(18), bounds_stride_35, pair_pitch_35);
                float v_y_54 = v_y_53 + dot_0(_S3975, _S4078 + make_float3 (fTmp0D_21) * _S4079);
                float3  _S4080 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(19), bounds_stride_35, pair_pitch_35);
                float3  _S4081 = make_float3 (pSH20_z_6) * _S4080;
                float3  _S4082 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(20), bounds_stride_35, pair_pitch_35);
                float3  _S4083 = _S4081 + make_float3 (pSH21_z_6) * _S4082;
                float3  _S4084 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(18), bounds_stride_35, pair_pitch_35);
                float3  _S4085 = _S4083 + make_float3 (pSH19_z_6) * _S4084;
                float3  _S4086 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(21), bounds_stride_35, pair_pitch_35);
                float3  _S4087 = _S4085 + make_float3 (pSH22_z_6) * _S4086;
                float3  _S4088 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(17), bounds_stride_35, pair_pitch_35);
                float3  _S4089 = _S4087 + make_float3 (pSH18_z_6) * _S4088;
                float3  _S4090 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(22), bounds_stride_35, pair_pitch_35);
                float3  _S4091 = _S4089 + make_float3 (pSH23_z_6) * _S4090;
                float3  _S4092 = _sh_load_q8_0(packed_35, bounds_35, base_35, int(16), bounds_stride_35, pair_pitch_35);
                float3  dir_n_43 = make_float3 (x_64, y_57, z_58);
                float3  v_dir_n_59 = make_float3 (v_x_54, v_y_54, v_z_41 + dot_0(_S3975, _S4091 + make_float3 (pSH17_z_6) * _S4092));
                v_viewdir_28 = (v_dir_n_59 - make_float3 (dot_0(v_dir_n_59, dir_n_43)) * dir_n_43) * make_float3 (inorm_5);
                break;
            }
            Matrix<float, 3, 3>  _S4093 = makeMatrix<float, 3, 3> (0.0f);
            (&_S3922)->primal_0 = _S3924;
            (&_S3922)->differential_0 = _S4093;
            DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S4094;
            (&_S4094)->primal_0 = _S3924;
            (&_S4094)->differential_0 = _S4093;
            float3  _S4095 = make_float3 (0.0f);
            (&_S3923)->primal_0 = t_64;
            (&_S3923)->differential_0 = _S4095;
            DiffPair_vectorx3Cfloatx2C3x3E_0 _S4096;
            (&_S4096)->primal_0 = t_64;
            (&_S4096)->differential_0 = _S4095;
            s_bwd_prop_mul_0(&_S4094, &_S4096, v_viewdir_28);
            Matrix<float, 3, 3>  _S4097 = transpose_0(_S4094.differential_0);
            *v_mean_42 = *v_mean_42 + v_viewdir_28;
            *v_R_42 = *v_R_42 + _S4097;
            *v_t_42 = *v_t_42 + _S4096.differential_0;
            break;
        }
        break;
    }
    for(;;)
    {
        if(lobes_4 <= int(0))
        {
            break;
        }
        float inorm_6 = (F32_rsqrt((dot_0(_S3919, _S3919))));
        float3  dir_8 = _S3919 * make_float3 (inorm_6);
        int l_4 = int(0);
        float3  v_dir_2 = _S3921;
        for(;;)
        {
            if(l_4 < lobes_4)
            {
            }
            else
            {
                break;
            }
            float3  v_rgb_2;
            int j_5 = sb_base_4 + int(2) * l_4;
            float3  v_tpb_2 = _S3921;
            float3  _S4098 = _sh_load_q8_0(row_4.packed_32, row_4.bounds_32, row_4.base_32, j_5, row_4.bounds_stride_32, row_4.pair_pitch_32);
            int _S4099 = j_5 + int(1);
            float3  _S4100 = _sh_load_q8_0(row_4.packed_32, row_4.bounds_32, row_4.base_32, _S4099, row_4.bounds_stride_32, row_4.pair_pitch_32);
            for(;;)
            {
                float _S4101 = _S4100.x;
                float st_4 = (F32_sin((_S4101)));
                float ct_2 = (F32_cos((_S4101)));
                float _S4102 = _S4100.y;
                float sp_2 = (F32_sin((_S4102)));
                float cp_2 = (F32_cos((_S4102)));
                float3  axis_2 = make_float3 (st_4 * cp_2, st_4 * sp_2, ct_2);
                float _S4103 = (F32_min((dot_0(dir_8, axis_2)), (1.0f)));
                if(!(_S4103 > 0.0f))
                {
                    v_rgb_2 = _S3921;
                    break;
                }
                float n_2 = 4.0f * (F32_exp(((F32_min((_S4100.z), (80.0f))))));
                float log_d_2 = (F32_log((_S4103)));
                float nl_2 = n_2 * log_d_2;
                float w_2 = (F32_exp((nl_2)));
                float3  _S4104 = make_float3 (1.0f);
                float3  _S4105 = make_float3 (w_2) * v_colors_43 * (_S4104 / (_S4104 + exp_0(make_float3 (-6.93147182464599609f) * _S4098)));
                float bx_12 = 6.93147182464599609f * _S4098.x;
                float bx_13 = 6.93147182464599609f * _S4098.y;
                float bx_14 = 6.93147182464599609f * _S4098.z;
                float s_2 = dot_0(v_colors_43, make_float3 (((F32_max((bx_12), (0.0f))) + (F32_log((1.0f + (F32_exp((- (F32_abs((bx_12)))))))))) / 6.93147182464599609f, ((F32_max((bx_13), (0.0f))) + (F32_log((1.0f + (F32_exp((- (F32_abs((bx_13)))))))))) / 6.93147182464599609f, ((F32_max((bx_14), (0.0f))) + (F32_log((1.0f + (F32_exp((- (F32_abs((bx_14)))))))))) / 6.93147182464599609f));
                float log_ds_2;
                if(n_2 < 1.0f)
                {
                    log_ds_2 = (F32_max((log_d_2), (-6.90775537490844727f)));
                }
                else
                {
                    log_ds_2 = log_d_2;
                }
                float g_2 = s_2 * n_2 * (F32_exp(((n_2 - 1.0f) * log_ds_2)));
                float3  _S4106 = v_dir_2 + make_float3 (g_2) * axis_2;
                *&((&v_tpb_2)->x) = *&((&v_tpb_2)->x) + g_2 * dot_0(dir_8, make_float3 (ct_2 * cp_2, ct_2 * sp_2, - st_4));
                *&((&v_tpb_2)->y) = *&((&v_tpb_2)->y) + g_2 * (dir_8.y * st_4 * cp_2 - dir_8.x * st_4 * sp_2);
                bool _S4107;
                if(w_2 > 0.0f)
                {
                    _S4107 = nl_2 > -1.00000001504746622e+30f;
                }
                else
                {
                    _S4107 = false;
                }
                float _S4108;
                if(_S4107)
                {
                    _S4108 = s_2 * w_2 * nl_2;
                }
                else
                {
                    _S4108 = 0.0f;
                }
                *&((&v_tpb_2)->z) = *&((&v_tpb_2)->z) + _S4108;
                v_rgb_2 = _S4105;
                v_dir_2 = _S4106;
                break;
            }
            float3  * _S4109 = v_coeffs_42 + j_5;
            *_S4109 = *_S4109 + v_rgb_2;
            float3  * _S4110 = v_coeffs_42 + _S4099;
            *_S4110 = *_S4110 + v_tpb_2;
            l_4 = l_4 + int(1);
        }
        float3  _S4111 = (v_dir_2 - make_float3 (dot_0(v_dir_2, dir_8)) * dir_8) * make_float3 (inorm_6);
        DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S4112 = _S3922;
        DiffPair_vectorx3Cfloatx2C3x3E_0 _S4113 = _S3923;
        s_bwd_prop_mul_0(&_S4112, &_S4113, _S4111);
        Matrix<float, 3, 3>  _S4114 = transpose_0(_S4112.differential_0);
        *v_mean_42 = *v_mean_42 + _S4111;
        *v_R_42 = *v_R_42 + _S4114;
        *v_t_42 = *v_t_42 + _S4113.differential_0;
        break;
    }
    return;
}

inline __device__ void row_to_color_q8_vjp_atomic(int degree_6, int lobes_5, int sb_base_5, float3  mean_65, Matrix<float, 3, 3>  R_65, float3  t_65, float3  coeff_dc_70, uchar * packed_36, float2  * bounds_36, longlong base_36, longlong bounds_stride_36, longlong pair_pitch_36, float3  v_colors_44, float3  * v_coeff_dc_43, float3  * v_coeffs_43, float3  * v_mean_43, Matrix<float, 3, 3>  * v_R_43, float3  * v_t_43)
{
    bool _S4115;
    float3  _S4116;
    bool _S4117;
    float3  _S4118;
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S4119;
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S4120;
    ColorRowQ8_0 row_5 = ColorRowQ8_x24init_0(packed_36, bounds_36, base_36, bounds_stride_36, pair_pitch_36);
    for(;;)
    {
        for(;;)
        {
            float3  v_viewdir_30;
            Matrix<float, 3, 3>  _S4121 = transpose_0(R_65);
            float3  _S4122 = mean_65 + mul_0(_S4121, t_65);
            _S4116 = _S4122;
            for(;;)
            {
                float3  colors_110 = make_float3 (0.282094806432724f) * coeff_dc_70;
                bool _S4123 = degree_6 <= int(0);
                _S4117 = _S4123;
                if(_S4123)
                {
                    v_viewdir_30 = colors_110;
                    break;
                }
                float _S4124 = _S4122.x;
                float _S4125 = _S4122.y;
                float _S4126 = _S4122.z;
                float inv_norm_57 = (F32_rsqrt((_S4124 * _S4124 + _S4125 * _S4125 + _S4126 * _S4126)));
                float x_65 = _S4124 * inv_norm_57;
                float y_58 = _S4125 * inv_norm_57;
                float z_59 = _S4126 * inv_norm_57;
                float _S4127 = - y_58;
                float3  _S4128 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(0), bounds_stride_36, pair_pitch_36);
                float3  _S4129 = make_float3 (_S4127) * _S4128;
                float3  _S4130 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(1), bounds_stride_36, pair_pitch_36);
                float3  _S4131 = _S4129 + make_float3 (z_59) * _S4130;
                float3  _S4132 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(2), bounds_stride_36, pair_pitch_36);
                float3  colors_111 = colors_110 + make_float3 (0.48860251903533936f) * (_S4131 - make_float3 (x_65) * _S4132);
                if(degree_6 <= int(1))
                {
                    v_viewdir_30 = colors_111;
                    break;
                }
                float z2_35 = z_59 * z_59;
                float fTmp0B_48 = -1.09254848957061768f * z_59;
                float fC1_35 = x_65 * x_65 - y_58 * y_58;
                float fS1_35 = 2.0f * x_65 * y_58;
                float pSH6_44 = 0.94617468118667603f * z2_35 - 0.31539157032966614f;
                float pSH7_38 = fTmp0B_48 * x_65;
                float pSH5_38 = fTmp0B_48 * y_58;
                float pSH8_38 = 0.54627424478530884f * fC1_35;
                float pSH4_38 = 0.54627424478530884f * fS1_35;
                float3  _S4133 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(3), bounds_stride_36, pair_pitch_36);
                float3  _S4134 = make_float3 (pSH4_38) * _S4133;
                float3  _S4135 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(4), bounds_stride_36, pair_pitch_36);
                float3  _S4136 = _S4134 + make_float3 (pSH5_38) * _S4135;
                float3  _S4137 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(5), bounds_stride_36, pair_pitch_36);
                float3  _S4138 = _S4136 + make_float3 (pSH6_44) * _S4137;
                float3  _S4139 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(6), bounds_stride_36, pair_pitch_36);
                float3  _S4140 = _S4138 + make_float3 (pSH7_38) * _S4139;
                float3  _S4141 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(7), bounds_stride_36, pair_pitch_36);
                float3  colors_112 = colors_111 + (_S4140 + make_float3 (pSH8_38) * _S4141);
                if(degree_6 <= int(2))
                {
                    v_viewdir_30 = colors_112;
                    break;
                }
                float fTmp0C_35 = -2.28522896766662598f * z2_35 + 0.4570457935333252f;
                float fTmp1B_35 = 1.44530570507049561f * z_59;
                float fC2_22 = x_65 * fC1_35 - y_58 * fS1_35;
                float fS2_22 = x_65 * fS1_35 + y_58 * fC1_35;
                float pSH12_33 = z_59 * (1.86588168144226074f * z2_35 - 1.11952900886535645f);
                float pSH13_27 = fTmp0C_35 * x_65;
                float pSH11_27 = fTmp0C_35 * y_58;
                float pSH14_27 = fTmp1B_35 * fC1_35;
                float pSH10_27 = fTmp1B_35 * fS1_35;
                float pSH15_27 = -0.59004360437393188f * fC2_22;
                float pSH9_27 = -0.59004360437393188f * fS2_22;
                float3  _S4142 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(8), bounds_stride_36, pair_pitch_36);
                float3  _S4143 = make_float3 (pSH9_27) * _S4142;
                float3  _S4144 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(9), bounds_stride_36, pair_pitch_36);
                float3  _S4145 = _S4143 + make_float3 (pSH10_27) * _S4144;
                float3  _S4146 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(10), bounds_stride_36, pair_pitch_36);
                float3  _S4147 = _S4145 + make_float3 (pSH11_27) * _S4146;
                float3  _S4148 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(11), bounds_stride_36, pair_pitch_36);
                float3  _S4149 = _S4147 + make_float3 (pSH12_33) * _S4148;
                float3  _S4150 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(12), bounds_stride_36, pair_pitch_36);
                float3  _S4151 = _S4149 + make_float3 (pSH13_27) * _S4150;
                float3  _S4152 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(13), bounds_stride_36, pair_pitch_36);
                float3  _S4153 = _S4151 + make_float3 (pSH14_27) * _S4152;
                float3  _S4154 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(14), bounds_stride_36, pair_pitch_36);
                float3  colors_113 = colors_112 + (_S4153 + make_float3 (pSH15_27) * _S4154);
                if(degree_6 <= int(3))
                {
                    v_viewdir_30 = colors_113;
                    break;
                }
                float fTmp0D_22 = z_59 * (-4.68332576751708984f * z2_35 + 2.00713968276977539f);
                float fTmp1C_22 = 3.31161141395568848f * z2_35 - 0.47308734059333801f;
                float fTmp2B_22 = -1.77013075351715088f * z_59;
                float pSH20_22 = 1.9843134880065918f * z_59 * pSH12_33 - 1.00623059272766113f * pSH6_44;
                float pSH21_16 = fTmp0D_22 * x_65;
                float pSH19_16 = fTmp0D_22 * y_58;
                float pSH22_16 = fTmp1C_22 * fC1_35;
                float pSH18_16 = fTmp1C_22 * fS1_35;
                float pSH23_16 = fTmp2B_22 * fC2_22;
                float pSH17_16 = fTmp2B_22 * fS2_22;
                float pSH24_16 = 0.62583571672439575f * (x_65 * fC2_22 - y_58 * fS2_22);
                float pSH16_16 = 0.62583571672439575f * (x_65 * fS2_22 + y_58 * fC2_22);
                float3  _S4155 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(15), bounds_stride_36, pair_pitch_36);
                float3  _S4156 = make_float3 (pSH16_16) * _S4155;
                float3  _S4157 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(16), bounds_stride_36, pair_pitch_36);
                float3  _S4158 = _S4156 + make_float3 (pSH17_16) * _S4157;
                float3  _S4159 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(17), bounds_stride_36, pair_pitch_36);
                float3  _S4160 = _S4158 + make_float3 (pSH18_16) * _S4159;
                float3  _S4161 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(18), bounds_stride_36, pair_pitch_36);
                float3  _S4162 = _S4160 + make_float3 (pSH19_16) * _S4161;
                float3  _S4163 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(19), bounds_stride_36, pair_pitch_36);
                float3  _S4164 = _S4162 + make_float3 (pSH20_22) * _S4163;
                float3  _S4165 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(20), bounds_stride_36, pair_pitch_36);
                float3  _S4166 = _S4164 + make_float3 (pSH21_16) * _S4165;
                float3  _S4167 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(21), bounds_stride_36, pair_pitch_36);
                float3  _S4168 = _S4166 + make_float3 (pSH22_16) * _S4167;
                float3  _S4169 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(22), bounds_stride_36, pair_pitch_36);
                float3  _S4170 = _S4168 + make_float3 (pSH23_16) * _S4169;
                float3  _S4171 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(23), bounds_stride_36, pair_pitch_36);
                v_viewdir_30 = colors_113 + (_S4170 + make_float3 (pSH24_16) * _S4171);
                break;
            }
            float3  _S4172 = v_colors_44 * make_float3 (float((v_viewdir_30.x) >= -0.5f), float((v_viewdir_30.y) >= -0.5f), float((v_viewdir_30.z) >= -0.5f));
            float3  v_viewdir_31 = make_float3 (0.0f);
            _S4118 = v_viewdir_31;
            for(;;)
            {
                *v_coeff_dc_43 = *v_coeff_dc_43 + make_float3 (0.282094806432724f) * _S4172;
                if(_S4117)
                {
                    v_viewdir_30 = v_viewdir_31;
                    break;
                }
                float _S4173 = _S4122.x;
                float _S4174 = _S4122.y;
                float _S4175 = _S4122.z;
                float inorm_7 = (F32_rsqrt((_S4173 * _S4173 + _S4174 * _S4174 + _S4175 * _S4175)));
                float x_66 = _S4173 * inorm_7;
                float y_59 = _S4174 * inorm_7;
                float z_60 = _S4175 * inorm_7;
                float3  temp_324 = make_float3 (-0.48860251903533936f * y_59) * _S4172;
                float _S4176 = dot_0(temp_324, temp_324);
                if((F32_isfinite((_S4176))))
                {
                    _S4115 = _S4176 != 0.0f;
                }
                else
                {
                    _S4115 = false;
                }
                if(_S4115)
                {
                    float3  * _S4177 = v_coeffs_43 + int(0);
                    float _S4178 = atomicAdd(&(_S4177->x), temp_324.x);
                    float _S4179 = atomicAdd(&(_S4177->y), temp_324.y);
                    float _S4180 = atomicAdd(&(_S4177->z), temp_324.z);
                }
                float3  temp_325 = make_float3 (0.48860251903533936f * z_60) * _S4172;
                float _S4181 = dot_0(temp_325, temp_325);
                if((F32_isfinite((_S4181))))
                {
                    _S4115 = _S4181 != 0.0f;
                }
                else
                {
                    _S4115 = false;
                }
                if(_S4115)
                {
                    float3  * _S4182 = v_coeffs_43 + int(1);
                    float _S4183 = atomicAdd(&(_S4182->x), temp_325.x);
                    float _S4184 = atomicAdd(&(_S4182->y), temp_325.y);
                    float _S4185 = atomicAdd(&(_S4182->z), temp_325.z);
                }
                float3  temp_326 = make_float3 (-0.48860251903533936f * x_66) * _S4172;
                float _S4186 = dot_0(temp_326, temp_326);
                if((F32_isfinite((_S4186))))
                {
                    _S4115 = _S4186 != 0.0f;
                }
                else
                {
                    _S4115 = false;
                }
                if(_S4115)
                {
                    float3  * _S4187 = v_coeffs_43 + int(2);
                    float _S4188 = atomicAdd(&(_S4187->x), temp_326.x);
                    float _S4189 = atomicAdd(&(_S4187->y), temp_326.y);
                    float _S4190 = atomicAdd(&(_S4187->z), temp_326.z);
                }
                float3  _S4191 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(2), bounds_stride_36, pair_pitch_36);
                float _S4192 = -0.48860251903533936f * dot_0(_S4191, _S4172);
                float3  _S4193 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(0), bounds_stride_36, pair_pitch_36);
                float _S4194 = -0.48860251903533936f * dot_0(_S4193, _S4172);
                float3  _S4195 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(1), bounds_stride_36, pair_pitch_36);
                float _S4196 = 0.48860251903533936f * dot_0(_S4195, _S4172);
                if(degree_6 <= int(1))
                {
                    float3  dir_n_44 = make_float3 (x_66, y_59, z_60);
                    float3  v_dir_n_60 = make_float3 (_S4192, _S4194, _S4196);
                    v_viewdir_30 = (v_dir_n_60 - make_float3 (dot_0(v_dir_n_60, dir_n_44)) * dir_n_44) * make_float3 (inorm_7);
                    break;
                }
                float z2_36 = z_60 * z_60;
                float fTmp0B_49 = -1.09254848957061768f * z_60;
                float fC1_36 = x_66 * x_66 - y_59 * y_59;
                float _S4197 = 2.0f * x_66;
                float fS1_36 = _S4197 * y_59;
                float pSH6_45 = 0.94617468118667603f * z2_36 - 0.31539157032966614f;
                float pSH7_39 = fTmp0B_49 * x_66;
                float pSH5_39 = fTmp0B_49 * y_59;
                float pSH8_39 = 0.54627424478530884f * fC1_36;
                float pSH4_39 = 0.54627424478530884f * fS1_36;
                float3  temp_327 = make_float3 (pSH4_39) * _S4172;
                float _S4198 = dot_0(temp_327, temp_327);
                if((F32_isfinite((_S4198))))
                {
                    _S4115 = _S4198 != 0.0f;
                }
                else
                {
                    _S4115 = false;
                }
                if(_S4115)
                {
                    float3  * _S4199 = v_coeffs_43 + int(3);
                    float _S4200 = atomicAdd(&(_S4199->x), temp_327.x);
                    float _S4201 = atomicAdd(&(_S4199->y), temp_327.y);
                    float _S4202 = atomicAdd(&(_S4199->z), temp_327.z);
                }
                float3  temp_328 = make_float3 (pSH5_39) * _S4172;
                float _S4203 = dot_0(temp_328, temp_328);
                if((F32_isfinite((_S4203))))
                {
                    _S4115 = _S4203 != 0.0f;
                }
                else
                {
                    _S4115 = false;
                }
                if(_S4115)
                {
                    float3  * _S4204 = v_coeffs_43 + int(4);
                    float _S4205 = atomicAdd(&(_S4204->x), temp_328.x);
                    float _S4206 = atomicAdd(&(_S4204->y), temp_328.y);
                    float _S4207 = atomicAdd(&(_S4204->z), temp_328.z);
                }
                float3  temp_329 = make_float3 (pSH6_45) * _S4172;
                float _S4208 = dot_0(temp_329, temp_329);
                if((F32_isfinite((_S4208))))
                {
                    _S4115 = _S4208 != 0.0f;
                }
                else
                {
                    _S4115 = false;
                }
                if(_S4115)
                {
                    float3  * _S4209 = v_coeffs_43 + int(5);
                    float _S4210 = atomicAdd(&(_S4209->x), temp_329.x);
                    float _S4211 = atomicAdd(&(_S4209->y), temp_329.y);
                    float _S4212 = atomicAdd(&(_S4209->z), temp_329.z);
                }
                float3  temp_330 = make_float3 (pSH7_39) * _S4172;
                float _S4213 = dot_0(temp_330, temp_330);
                if((F32_isfinite((_S4213))))
                {
                    _S4115 = _S4213 != 0.0f;
                }
                else
                {
                    _S4115 = false;
                }
                if(_S4115)
                {
                    float3  * _S4214 = v_coeffs_43 + int(6);
                    float _S4215 = atomicAdd(&(_S4214->x), temp_330.x);
                    float _S4216 = atomicAdd(&(_S4214->y), temp_330.y);
                    float _S4217 = atomicAdd(&(_S4214->z), temp_330.z);
                }
                float3  temp_331 = make_float3 (pSH8_39) * _S4172;
                float _S4218 = dot_0(temp_331, temp_331);
                if((F32_isfinite((_S4218))))
                {
                    _S4115 = _S4218 != 0.0f;
                }
                else
                {
                    _S4115 = false;
                }
                if(_S4115)
                {
                    float3  * _S4219 = v_coeffs_43 + int(7);
                    float _S4220 = atomicAdd(&(_S4219->x), temp_331.x);
                    float _S4221 = atomicAdd(&(_S4219->y), temp_331.y);
                    float _S4222 = atomicAdd(&(_S4219->z), temp_331.z);
                }
                float fC1_y_19 = -2.0f * y_59;
                float fS1_x_19 = 2.0f * y_59;
                float pSH6_z_23 = 1.89234936237335205f * z_60;
                float pSH7_z_19 = -1.09254848957061768f * x_66;
                float pSH5_z_19 = -1.09254848957061768f * y_59;
                float pSH8_x_27 = 0.54627424478530884f * _S4197;
                float pSH8_y_19 = 0.54627424478530884f * fC1_y_19;
                float pSH4_x_19 = 0.54627424478530884f * fS1_x_19;
                float3  _S4223 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(3), bounds_stride_36, pair_pitch_36);
                float3  _S4224 = make_float3 (pSH4_x_19) * _S4223;
                float3  _S4225 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(7), bounds_stride_36, pair_pitch_36);
                float3  _S4226 = _S4224 + make_float3 (pSH8_x_27) * _S4225;
                float3  _S4227 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(6), bounds_stride_36, pair_pitch_36);
                float v_x_55 = _S4192 + dot_0(_S4172, _S4226 + make_float3 (fTmp0B_49) * _S4227);
                float3  _S4228 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(3), bounds_stride_36, pair_pitch_36);
                float3  _S4229 = make_float3 (pSH8_x_27) * _S4228;
                float3  _S4230 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(7), bounds_stride_36, pair_pitch_36);
                float3  _S4231 = _S4229 + make_float3 (pSH8_y_19) * _S4230;
                float3  _S4232 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(4), bounds_stride_36, pair_pitch_36);
                float v_y_55 = _S4194 + dot_0(_S4172, _S4231 + make_float3 (fTmp0B_49) * _S4232);
                float3  _S4233 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(5), bounds_stride_36, pair_pitch_36);
                float3  _S4234 = make_float3 (pSH6_z_23) * _S4233;
                float3  _S4235 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(6), bounds_stride_36, pair_pitch_36);
                float3  _S4236 = _S4234 + make_float3 (pSH7_z_19) * _S4235;
                float3  _S4237 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(4), bounds_stride_36, pair_pitch_36);
                float v_z_42 = _S4196 + dot_0(_S4172, _S4236 + make_float3 (pSH5_z_19) * _S4237);
                if(degree_6 <= int(2))
                {
                    float3  dir_n_45 = make_float3 (x_66, y_59, z_60);
                    float3  v_dir_n_61 = make_float3 (v_x_55, v_y_55, v_z_42);
                    v_viewdir_30 = (v_dir_n_61 - make_float3 (dot_0(v_dir_n_61, dir_n_45)) * dir_n_45) * make_float3 (inorm_7);
                    break;
                }
                float fTmp0C_36 = -2.28522896766662598f * z2_36 + 0.4570457935333252f;
                float fTmp1B_36 = 1.44530570507049561f * z_60;
                float fC2_23 = x_66 * fC1_36 - y_59 * fS1_36;
                float fS2_23 = x_66 * fS1_36 + y_59 * fC1_36;
                float pSH12_34 = z_60 * (1.86588168144226074f * z2_36 - 1.11952900886535645f);
                float pSH13_28 = fTmp0C_36 * x_66;
                float pSH11_28 = fTmp0C_36 * y_59;
                float pSH14_28 = fTmp1B_36 * fC1_36;
                float pSH10_28 = fTmp1B_36 * fS1_36;
                float pSH15_28 = -0.59004360437393188f * fC2_23;
                float pSH9_28 = -0.59004360437393188f * fS2_23;
                float3  temp_332 = make_float3 (pSH9_28) * _S4172;
                float _S4238 = dot_0(temp_332, temp_332);
                if((F32_isfinite((_S4238))))
                {
                    _S4115 = _S4238 != 0.0f;
                }
                else
                {
                    _S4115 = false;
                }
                if(_S4115)
                {
                    float3  * _S4239 = v_coeffs_43 + int(8);
                    float _S4240 = atomicAdd(&(_S4239->x), temp_332.x);
                    float _S4241 = atomicAdd(&(_S4239->y), temp_332.y);
                    float _S4242 = atomicAdd(&(_S4239->z), temp_332.z);
                }
                float3  temp_333 = make_float3 (pSH10_28) * _S4172;
                float _S4243 = dot_0(temp_333, temp_333);
                if((F32_isfinite((_S4243))))
                {
                    _S4115 = _S4243 != 0.0f;
                }
                else
                {
                    _S4115 = false;
                }
                if(_S4115)
                {
                    float3  * _S4244 = v_coeffs_43 + int(9);
                    float _S4245 = atomicAdd(&(_S4244->x), temp_333.x);
                    float _S4246 = atomicAdd(&(_S4244->y), temp_333.y);
                    float _S4247 = atomicAdd(&(_S4244->z), temp_333.z);
                }
                float3  temp_334 = make_float3 (pSH11_28) * _S4172;
                float _S4248 = dot_0(temp_334, temp_334);
                if((F32_isfinite((_S4248))))
                {
                    _S4115 = _S4248 != 0.0f;
                }
                else
                {
                    _S4115 = false;
                }
                if(_S4115)
                {
                    float3  * _S4249 = v_coeffs_43 + int(10);
                    float _S4250 = atomicAdd(&(_S4249->x), temp_334.x);
                    float _S4251 = atomicAdd(&(_S4249->y), temp_334.y);
                    float _S4252 = atomicAdd(&(_S4249->z), temp_334.z);
                }
                float3  temp_335 = make_float3 (pSH12_34) * _S4172;
                float _S4253 = dot_0(temp_335, temp_335);
                if((F32_isfinite((_S4253))))
                {
                    _S4115 = _S4253 != 0.0f;
                }
                else
                {
                    _S4115 = false;
                }
                if(_S4115)
                {
                    float3  * _S4254 = v_coeffs_43 + int(11);
                    float _S4255 = atomicAdd(&(_S4254->x), temp_335.x);
                    float _S4256 = atomicAdd(&(_S4254->y), temp_335.y);
                    float _S4257 = atomicAdd(&(_S4254->z), temp_335.z);
                }
                float3  temp_336 = make_float3 (pSH13_28) * _S4172;
                float _S4258 = dot_0(temp_336, temp_336);
                if((F32_isfinite((_S4258))))
                {
                    _S4115 = _S4258 != 0.0f;
                }
                else
                {
                    _S4115 = false;
                }
                if(_S4115)
                {
                    float3  * _S4259 = v_coeffs_43 + int(12);
                    float _S4260 = atomicAdd(&(_S4259->x), temp_336.x);
                    float _S4261 = atomicAdd(&(_S4259->y), temp_336.y);
                    float _S4262 = atomicAdd(&(_S4259->z), temp_336.z);
                }
                float3  temp_337 = make_float3 (pSH14_28) * _S4172;
                float _S4263 = dot_0(temp_337, temp_337);
                if((F32_isfinite((_S4263))))
                {
                    _S4115 = _S4263 != 0.0f;
                }
                else
                {
                    _S4115 = false;
                }
                if(_S4115)
                {
                    float3  * _S4264 = v_coeffs_43 + int(13);
                    float _S4265 = atomicAdd(&(_S4264->x), temp_337.x);
                    float _S4266 = atomicAdd(&(_S4264->y), temp_337.y);
                    float _S4267 = atomicAdd(&(_S4264->z), temp_337.z);
                }
                float3  temp_338 = make_float3 (pSH15_28) * _S4172;
                float _S4268 = dot_0(temp_338, temp_338);
                if((F32_isfinite((_S4268))))
                {
                    _S4115 = _S4268 != 0.0f;
                }
                else
                {
                    _S4115 = false;
                }
                if(_S4115)
                {
                    float3  * _S4269 = v_coeffs_43 + int(14);
                    float _S4270 = atomicAdd(&(_S4269->x), temp_338.x);
                    float _S4271 = atomicAdd(&(_S4269->y), temp_338.y);
                    float _S4272 = atomicAdd(&(_S4269->z), temp_338.z);
                }
                float fTmp0C_z_19 = -4.57045793533325195f * z_60;
                float _S4273 = x_66 * _S4197;
                float fC2_x_11 = fC1_36 + _S4273 - y_59 * fS1_x_19;
                float _S4274 = y_59 * _S4197;
                float fC2_y_11 = x_66 * fC1_y_19 - fS1_36 - _S4274;
                float fS2_x_11 = fS1_36 + x_66 * fS1_x_19 + _S4274;
                float fS2_y_11 = _S4273 + fC1_36 + y_59 * fC1_y_19;
                float pSH12_z_17 = 5.59764480590820312f * z2_36 - 1.11952900886535645f;
                float pSH13_z_13 = fTmp0C_z_19 * x_66;
                float pSH11_z_13 = fTmp0C_z_19 * y_59;
                float pSH14_x_19 = fTmp1B_36 * _S4197;
                float pSH14_y_13 = fTmp1B_36 * fC1_y_19;
                float pSH14_z_13 = 1.44530570507049561f * fC1_36;
                float pSH10_x_13 = fTmp1B_36 * fS1_x_19;
                float pSH10_z_13 = 1.44530570507049561f * fS1_36;
                float pSH15_x_13 = -0.59004360437393188f * fC2_x_11;
                float pSH15_y_13 = -0.59004360437393188f * fC2_y_11;
                float pSH9_x_13 = -0.59004360437393188f * fS2_x_11;
                float pSH9_y_13 = -0.59004360437393188f * fS2_y_11;
                float3  _S4275 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(8), bounds_stride_36, pair_pitch_36);
                float3  _S4276 = make_float3 (pSH9_x_13) * _S4275;
                float3  _S4277 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(14), bounds_stride_36, pair_pitch_36);
                float3  _S4278 = _S4276 + make_float3 (pSH15_x_13) * _S4277;
                float3  _S4279 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(9), bounds_stride_36, pair_pitch_36);
                float3  _S4280 = _S4278 + make_float3 (pSH10_x_13) * _S4279;
                float3  _S4281 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(13), bounds_stride_36, pair_pitch_36);
                float3  _S4282 = _S4280 + make_float3 (pSH14_x_19) * _S4281;
                float3  _S4283 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(12), bounds_stride_36, pair_pitch_36);
                float v_x_56 = v_x_55 + dot_0(_S4172, _S4282 + make_float3 (fTmp0C_36) * _S4283);
                float3  _S4284 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(8), bounds_stride_36, pair_pitch_36);
                float3  _S4285 = make_float3 (pSH9_y_13) * _S4284;
                float3  _S4286 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(14), bounds_stride_36, pair_pitch_36);
                float3  _S4287 = _S4285 + make_float3 (pSH15_y_13) * _S4286;
                float3  _S4288 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(9), bounds_stride_36, pair_pitch_36);
                float3  _S4289 = _S4287 + make_float3 (pSH14_x_19) * _S4288;
                float3  _S4290 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(13), bounds_stride_36, pair_pitch_36);
                float3  _S4291 = _S4289 + make_float3 (pSH14_y_13) * _S4290;
                float3  _S4292 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(10), bounds_stride_36, pair_pitch_36);
                float v_y_56 = v_y_55 + dot_0(_S4172, _S4291 + make_float3 (fTmp0C_36) * _S4292);
                float3  _S4293 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(11), bounds_stride_36, pair_pitch_36);
                float3  _S4294 = make_float3 (pSH12_z_17) * _S4293;
                float3  _S4295 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(12), bounds_stride_36, pair_pitch_36);
                float3  _S4296 = _S4294 + make_float3 (pSH13_z_13) * _S4295;
                float3  _S4297 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(10), bounds_stride_36, pair_pitch_36);
                float3  _S4298 = _S4296 + make_float3 (pSH11_z_13) * _S4297;
                float3  _S4299 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(13), bounds_stride_36, pair_pitch_36);
                float3  _S4300 = _S4298 + make_float3 (pSH14_z_13) * _S4299;
                float3  _S4301 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(9), bounds_stride_36, pair_pitch_36);
                float v_z_43 = v_z_42 + dot_0(_S4172, _S4300 + make_float3 (pSH10_z_13) * _S4301);
                if(degree_6 <= int(3))
                {
                    float3  dir_n_46 = make_float3 (x_66, y_59, z_60);
                    float3  v_dir_n_62 = make_float3 (v_x_56, v_y_56, v_z_43);
                    v_viewdir_30 = (v_dir_n_62 - make_float3 (dot_0(v_dir_n_62, dir_n_46)) * dir_n_46) * make_float3 (inorm_7);
                    break;
                }
                float fTmp0D_23 = z_60 * (-4.68332576751708984f * z2_36 + 2.00713968276977539f);
                float fTmp1C_23 = 3.31161141395568848f * z2_36 - 0.47308734059333801f;
                float fTmp2B_23 = -1.77013075351715088f * z_60;
                float pSH20_23 = 1.9843134880065918f * z_60 * pSH12_34 + -1.00623059272766113f * pSH6_45;
                float pSH21_17 = fTmp0D_23 * x_66;
                float pSH19_17 = fTmp0D_23 * y_59;
                float pSH22_17 = fTmp1C_23 * fC1_36;
                float pSH18_17 = fTmp1C_23 * fS1_36;
                float pSH23_17 = fTmp2B_23 * fC2_23;
                float pSH17_17 = fTmp2B_23 * fS2_23;
                float pSH24_17 = 0.62583571672439575f * (x_66 * fC2_23 - y_59 * fS2_23);
                float pSH16_17 = 0.62583571672439575f * (x_66 * fS2_23 + y_59 * fC2_23);
                float3  temp_339 = make_float3 (pSH16_17) * _S4172;
                float _S4302 = dot_0(temp_339, temp_339);
                if((F32_isfinite((_S4302))))
                {
                    _S4115 = _S4302 != 0.0f;
                }
                else
                {
                    _S4115 = false;
                }
                if(_S4115)
                {
                    float3  * _S4303 = v_coeffs_43 + int(15);
                    float _S4304 = atomicAdd(&(_S4303->x), temp_339.x);
                    float _S4305 = atomicAdd(&(_S4303->y), temp_339.y);
                    float _S4306 = atomicAdd(&(_S4303->z), temp_339.z);
                }
                float3  temp_340 = make_float3 (pSH17_17) * _S4172;
                float _S4307 = dot_0(temp_340, temp_340);
                if((F32_isfinite((_S4307))))
                {
                    _S4115 = _S4307 != 0.0f;
                }
                else
                {
                    _S4115 = false;
                }
                if(_S4115)
                {
                    float3  * _S4308 = v_coeffs_43 + int(16);
                    float _S4309 = atomicAdd(&(_S4308->x), temp_340.x);
                    float _S4310 = atomicAdd(&(_S4308->y), temp_340.y);
                    float _S4311 = atomicAdd(&(_S4308->z), temp_340.z);
                }
                float3  temp_341 = make_float3 (pSH18_17) * _S4172;
                float _S4312 = dot_0(temp_341, temp_341);
                if((F32_isfinite((_S4312))))
                {
                    _S4115 = _S4312 != 0.0f;
                }
                else
                {
                    _S4115 = false;
                }
                if(_S4115)
                {
                    float3  * _S4313 = v_coeffs_43 + int(17);
                    float _S4314 = atomicAdd(&(_S4313->x), temp_341.x);
                    float _S4315 = atomicAdd(&(_S4313->y), temp_341.y);
                    float _S4316 = atomicAdd(&(_S4313->z), temp_341.z);
                }
                float3  temp_342 = make_float3 (pSH19_17) * _S4172;
                float _S4317 = dot_0(temp_342, temp_342);
                if((F32_isfinite((_S4317))))
                {
                    _S4115 = _S4317 != 0.0f;
                }
                else
                {
                    _S4115 = false;
                }
                if(_S4115)
                {
                    float3  * _S4318 = v_coeffs_43 + int(18);
                    float _S4319 = atomicAdd(&(_S4318->x), temp_342.x);
                    float _S4320 = atomicAdd(&(_S4318->y), temp_342.y);
                    float _S4321 = atomicAdd(&(_S4318->z), temp_342.z);
                }
                float3  temp_343 = make_float3 (pSH20_23) * _S4172;
                float _S4322 = dot_0(temp_343, temp_343);
                if((F32_isfinite((_S4322))))
                {
                    _S4115 = _S4322 != 0.0f;
                }
                else
                {
                    _S4115 = false;
                }
                if(_S4115)
                {
                    float3  * _S4323 = v_coeffs_43 + int(19);
                    float _S4324 = atomicAdd(&(_S4323->x), temp_343.x);
                    float _S4325 = atomicAdd(&(_S4323->y), temp_343.y);
                    float _S4326 = atomicAdd(&(_S4323->z), temp_343.z);
                }
                float3  temp_344 = make_float3 (pSH21_17) * _S4172;
                float _S4327 = dot_0(temp_344, temp_344);
                if((F32_isfinite((_S4327))))
                {
                    _S4115 = _S4327 != 0.0f;
                }
                else
                {
                    _S4115 = false;
                }
                if(_S4115)
                {
                    float3  * _S4328 = v_coeffs_43 + int(20);
                    float _S4329 = atomicAdd(&(_S4328->x), temp_344.x);
                    float _S4330 = atomicAdd(&(_S4328->y), temp_344.y);
                    float _S4331 = atomicAdd(&(_S4328->z), temp_344.z);
                }
                float3  temp_345 = make_float3 (pSH22_17) * _S4172;
                float _S4332 = dot_0(temp_345, temp_345);
                if((F32_isfinite((_S4332))))
                {
                    _S4115 = _S4332 != 0.0f;
                }
                else
                {
                    _S4115 = false;
                }
                if(_S4115)
                {
                    float3  * _S4333 = v_coeffs_43 + int(21);
                    float _S4334 = atomicAdd(&(_S4333->x), temp_345.x);
                    float _S4335 = atomicAdd(&(_S4333->y), temp_345.y);
                    float _S4336 = atomicAdd(&(_S4333->z), temp_345.z);
                }
                float3  temp_346 = make_float3 (pSH23_17) * _S4172;
                float _S4337 = dot_0(temp_346, temp_346);
                if((F32_isfinite((_S4337))))
                {
                    _S4115 = _S4337 != 0.0f;
                }
                else
                {
                    _S4115 = false;
                }
                if(_S4115)
                {
                    float3  * _S4338 = v_coeffs_43 + int(22);
                    float _S4339 = atomicAdd(&(_S4338->x), temp_346.x);
                    float _S4340 = atomicAdd(&(_S4338->y), temp_346.y);
                    float _S4341 = atomicAdd(&(_S4338->z), temp_346.z);
                }
                float3  temp_347 = make_float3 (pSH24_17) * _S4172;
                float _S4342 = dot_0(temp_347, temp_347);
                if((F32_isfinite((_S4342))))
                {
                    _S4115 = _S4342 != 0.0f;
                }
                else
                {
                    _S4115 = false;
                }
                if(_S4115)
                {
                    float3  * _S4343 = v_coeffs_43 + int(23);
                    float _S4344 = atomicAdd(&(_S4343->x), temp_347.x);
                    float _S4345 = atomicAdd(&(_S4343->y), temp_347.y);
                    float _S4346 = atomicAdd(&(_S4343->z), temp_347.z);
                }
                float fTmp0D_z_11 = -14.04997730255126953f * z2_36 + 2.00713968276977539f;
                float fTmp1C_z_11 = 6.62322282791137695f * z_60;
                float pSH20_z_7 = 1.9843134880065918f * (pSH12_34 + z_60 * pSH12_z_17) + -1.00623059272766113f * pSH6_z_23;
                float pSH21_z_7 = fTmp0D_z_11 * x_66;
                float pSH19_z_7 = fTmp0D_z_11 * y_59;
                float pSH22_x_11 = fTmp1C_23 * _S4197;
                float pSH22_y_7 = fTmp1C_23 * fC1_y_19;
                float pSH22_z_7 = fTmp1C_z_11 * fC1_36;
                float pSH18_x_7 = fTmp1C_23 * fS1_x_19;
                float pSH18_z_7 = fTmp1C_z_11 * fS1_36;
                float pSH23_x_7 = fTmp2B_23 * fC2_x_11;
                float pSH23_y_7 = fTmp2B_23 * fC2_y_11;
                float pSH23_z_7 = -1.77013075351715088f * fC2_23;
                float pSH17_x_7 = fTmp2B_23 * fS2_x_11;
                float pSH17_y_7 = fTmp2B_23 * fS2_y_11;
                float pSH17_z_7 = -1.77013075351715088f * fS2_23;
                float pSH24_x_7 = 0.62583571672439575f * (fC2_23 + x_66 * fC2_x_11 - y_59 * fS2_x_11);
                float pSH24_y_7 = 0.62583571672439575f * (x_66 * fC2_y_11 - fS2_23 - y_59 * fS2_y_11);
                float pSH16_x_7 = 0.62583571672439575f * (fS2_23 + y_59 * fC2_x_11 + x_66 * fS2_x_11);
                float pSH16_y_7 = 0.62583571672439575f * (x_66 * fS2_y_11 + fC2_23 + y_59 * fC2_y_11);
                float3  _S4347 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(15), bounds_stride_36, pair_pitch_36);
                float3  _S4348 = make_float3 (pSH16_x_7) * _S4347;
                float3  _S4349 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(23), bounds_stride_36, pair_pitch_36);
                float3  _S4350 = _S4348 + make_float3 (pSH24_x_7) * _S4349;
                float3  _S4351 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(16), bounds_stride_36, pair_pitch_36);
                float3  _S4352 = _S4350 + make_float3 (pSH17_x_7) * _S4351;
                float3  _S4353 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(22), bounds_stride_36, pair_pitch_36);
                float3  _S4354 = _S4352 + make_float3 (pSH23_x_7) * _S4353;
                float3  _S4355 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(17), bounds_stride_36, pair_pitch_36);
                float3  _S4356 = _S4354 + make_float3 (pSH18_x_7) * _S4355;
                float3  _S4357 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(21), bounds_stride_36, pair_pitch_36);
                float3  _S4358 = _S4356 + make_float3 (pSH22_x_11) * _S4357;
                float3  _S4359 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(20), bounds_stride_36, pair_pitch_36);
                float v_x_57 = v_x_56 + dot_0(_S4172, _S4358 + make_float3 (fTmp0D_23) * _S4359);
                float3  _S4360 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(15), bounds_stride_36, pair_pitch_36);
                float3  _S4361 = make_float3 (pSH16_y_7) * _S4360;
                float3  _S4362 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(23), bounds_stride_36, pair_pitch_36);
                float3  _S4363 = _S4361 + make_float3 (pSH24_y_7) * _S4362;
                float3  _S4364 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(16), bounds_stride_36, pair_pitch_36);
                float3  _S4365 = _S4363 + make_float3 (pSH17_y_7) * _S4364;
                float3  _S4366 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(22), bounds_stride_36, pair_pitch_36);
                float3  _S4367 = _S4365 + make_float3 (pSH23_y_7) * _S4366;
                float3  _S4368 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(17), bounds_stride_36, pair_pitch_36);
                float3  _S4369 = _S4367 + make_float3 (pSH22_x_11) * _S4368;
                float3  _S4370 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(21), bounds_stride_36, pair_pitch_36);
                float3  _S4371 = _S4369 + make_float3 (pSH22_y_7) * _S4370;
                float3  _S4372 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(18), bounds_stride_36, pair_pitch_36);
                float v_y_57 = v_y_56 + dot_0(_S4172, _S4371 + make_float3 (fTmp0D_23) * _S4372);
                float3  _S4373 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(19), bounds_stride_36, pair_pitch_36);
                float3  _S4374 = make_float3 (pSH20_z_7) * _S4373;
                float3  _S4375 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(20), bounds_stride_36, pair_pitch_36);
                float3  _S4376 = _S4374 + make_float3 (pSH21_z_7) * _S4375;
                float3  _S4377 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(18), bounds_stride_36, pair_pitch_36);
                float3  _S4378 = _S4376 + make_float3 (pSH19_z_7) * _S4377;
                float3  _S4379 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(21), bounds_stride_36, pair_pitch_36);
                float3  _S4380 = _S4378 + make_float3 (pSH22_z_7) * _S4379;
                float3  _S4381 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(17), bounds_stride_36, pair_pitch_36);
                float3  _S4382 = _S4380 + make_float3 (pSH18_z_7) * _S4381;
                float3  _S4383 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(22), bounds_stride_36, pair_pitch_36);
                float3  _S4384 = _S4382 + make_float3 (pSH23_z_7) * _S4383;
                float3  _S4385 = _sh_load_q8_0(packed_36, bounds_36, base_36, int(16), bounds_stride_36, pair_pitch_36);
                float3  dir_n_47 = make_float3 (x_66, y_59, z_60);
                float3  v_dir_n_63 = make_float3 (v_x_57, v_y_57, v_z_43 + dot_0(_S4172, _S4384 + make_float3 (pSH17_z_7) * _S4385));
                v_viewdir_30 = (v_dir_n_63 - make_float3 (dot_0(v_dir_n_63, dir_n_47)) * dir_n_47) * make_float3 (inorm_7);
                break;
            }
            Matrix<float, 3, 3>  _S4386 = makeMatrix<float, 3, 3> (0.0f);
            (&_S4119)->primal_0 = _S4121;
            (&_S4119)->differential_0 = _S4386;
            DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S4387;
            (&_S4387)->primal_0 = _S4121;
            (&_S4387)->differential_0 = _S4386;
            float3  _S4388 = make_float3 (0.0f);
            (&_S4120)->primal_0 = t_65;
            (&_S4120)->differential_0 = _S4388;
            DiffPair_vectorx3Cfloatx2C3x3E_0 _S4389;
            (&_S4389)->primal_0 = t_65;
            (&_S4389)->differential_0 = _S4388;
            s_bwd_prop_mul_0(&_S4387, &_S4389, v_viewdir_30);
            Matrix<float, 3, 3>  _S4390 = transpose_0(_S4387.differential_0);
            *v_mean_43 = *v_mean_43 + v_viewdir_30;
            *v_R_43 = *v_R_43 + _S4390;
            *v_t_43 = *v_t_43 + _S4389.differential_0;
            break;
        }
        break;
    }
    for(;;)
    {
        if(lobes_5 <= int(0))
        {
            break;
        }
        float inorm_8 = (F32_rsqrt((dot_0(_S4116, _S4116))));
        float3  dir_9 = _S4116 * make_float3 (inorm_8);
        int l_5 = int(0);
        float3  v_dir_3 = _S4118;
        for(;;)
        {
            if(l_5 < lobes_5)
            {
            }
            else
            {
                break;
            }
            float3  v_rgb_3;
            int j_6 = sb_base_5 + int(2) * l_5;
            float3  v_tpb_3 = _S4118;
            float3  _S4391 = _sh_load_q8_0(row_5.packed_32, row_5.bounds_32, row_5.base_32, j_6, row_5.bounds_stride_32, row_5.pair_pitch_32);
            int _S4392 = j_6 + int(1);
            float3  _S4393 = _sh_load_q8_0(row_5.packed_32, row_5.bounds_32, row_5.base_32, _S4392, row_5.bounds_stride_32, row_5.pair_pitch_32);
            for(;;)
            {
                float _S4394 = _S4393.x;
                float st_5 = (F32_sin((_S4394)));
                float ct_3 = (F32_cos((_S4394)));
                float _S4395 = _S4393.y;
                float sp_3 = (F32_sin((_S4395)));
                float cp_3 = (F32_cos((_S4395)));
                float3  axis_3 = make_float3 (st_5 * cp_3, st_5 * sp_3, ct_3);
                float _S4396 = (F32_min((dot_0(dir_9, axis_3)), (1.0f)));
                if(!(_S4396 > 0.0f))
                {
                    v_rgb_3 = _S4118;
                    break;
                }
                float n_3 = 4.0f * (F32_exp(((F32_min((_S4393.z), (80.0f))))));
                float log_d_3 = (F32_log((_S4396)));
                float nl_3 = n_3 * log_d_3;
                float w_3 = (F32_exp((nl_3)));
                float3  _S4397 = make_float3 (1.0f);
                float3  _S4398 = make_float3 (w_3) * v_colors_44 * (_S4397 / (_S4397 + exp_0(make_float3 (-6.93147182464599609f) * _S4391)));
                float bx_15 = 6.93147182464599609f * _S4391.x;
                float bx_16 = 6.93147182464599609f * _S4391.y;
                float bx_17 = 6.93147182464599609f * _S4391.z;
                float s_3 = dot_0(v_colors_44, make_float3 (((F32_max((bx_15), (0.0f))) + (F32_log((1.0f + (F32_exp((- (F32_abs((bx_15)))))))))) / 6.93147182464599609f, ((F32_max((bx_16), (0.0f))) + (F32_log((1.0f + (F32_exp((- (F32_abs((bx_16)))))))))) / 6.93147182464599609f, ((F32_max((bx_17), (0.0f))) + (F32_log((1.0f + (F32_exp((- (F32_abs((bx_17)))))))))) / 6.93147182464599609f));
                float log_ds_3;
                if(n_3 < 1.0f)
                {
                    log_ds_3 = (F32_max((log_d_3), (-6.90775537490844727f)));
                }
                else
                {
                    log_ds_3 = log_d_3;
                }
                float g_3 = s_3 * n_3 * (F32_exp(((n_3 - 1.0f) * log_ds_3)));
                float3  _S4399 = v_dir_3 + make_float3 (g_3) * axis_3;
                *&((&v_tpb_3)->x) = *&((&v_tpb_3)->x) + g_3 * dot_0(dir_9, make_float3 (ct_3 * cp_3, ct_3 * sp_3, - st_5));
                *&((&v_tpb_3)->y) = *&((&v_tpb_3)->y) + g_3 * (dir_9.y * st_5 * cp_3 - dir_9.x * st_5 * sp_3);
                if(w_3 > 0.0f)
                {
                    _S4115 = nl_3 > -1.00000001504746622e+30f;
                }
                else
                {
                    _S4115 = false;
                }
                float _S4400;
                if(_S4115)
                {
                    _S4400 = s_3 * w_3 * nl_3;
                }
                else
                {
                    _S4400 = 0.0f;
                }
                *&((&v_tpb_3)->z) = *&((&v_tpb_3)->z) + _S4400;
                v_rgb_3 = _S4398;
                v_dir_3 = _S4399;
                break;
            }
            float _S4401 = dot_0(v_rgb_3, v_rgb_3);
            if((F32_isfinite((_S4401))))
            {
                _S4115 = _S4401 != 0.0f;
            }
            else
            {
                _S4115 = false;
            }
            if(_S4115)
            {
                float3  * _S4402 = v_coeffs_43 + j_6;
                float _S4403 = atomicAdd(&(_S4402->x), v_rgb_3.x);
                float _S4404 = atomicAdd(&(_S4402->y), v_rgb_3.y);
                float _S4405 = atomicAdd(&(_S4402->z), v_rgb_3.z);
            }
            float3  _S4406 = v_tpb_3;
            float _S4407 = dot_0(v_tpb_3, v_tpb_3);
            bool _S4408;
            if((F32_isfinite((_S4407))))
            {
                _S4408 = _S4407 != 0.0f;
            }
            else
            {
                _S4408 = false;
            }
            if(_S4408)
            {
                float3  * _S4409 = v_coeffs_43 + _S4392;
                float _S4410 = atomicAdd(&(_S4409->x), _S4406.x);
                float _S4411 = atomicAdd(&(_S4409->y), _S4406.y);
                float _S4412 = atomicAdd(&(_S4409->z), _S4406.z);
            }
            l_5 = l_5 + int(1);
        }
        float3  _S4413 = (v_dir_3 - make_float3 (dot_0(v_dir_3, dir_9)) * dir_9) * make_float3 (inorm_8);
        DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S4414 = _S4119;
        DiffPair_vectorx3Cfloatx2C3x3E_0 _S4415 = _S4120;
        s_bwd_prop_mul_0(&_S4414, &_S4415, _S4413);
        Matrix<float, 3, 3>  _S4416 = transpose_0(_S4414.differential_0);
        *v_mean_43 = *v_mean_43 + _S4413;
        *v_R_43 = *v_R_43 + _S4416;
        *v_t_43 = *v_t_43 + _S4415.differential_0;
        break;
    }
    return;
}

struct ColorRowQ16_0
{
    ushort * packed_37;
    float2  * bounds_37;
    longlong base_37;
    longlong bounds_stride_37;
    longlong pair_pitch_37;
};

inline __device__ ColorRowQ16_0 ColorRowQ16_x24init_0(ushort * packed_38, float2  * bounds_38, longlong base_38, longlong bounds_stride_38, longlong pair_pitch_38)
{
    ColorRowQ16_0 _S4417;
    (&_S4417)->packed_37 = packed_38;
    (&_S4417)->bounds_37 = bounds_38;
    (&_S4417)->base_37 = base_38;
    (&_S4417)->bounds_stride_37 = bounds_stride_38;
    (&_S4417)->pair_pitch_37 = pair_pitch_38;
    return _S4417;
}

inline __device__ float3  row_to_color_q16(int degree_7, int lobes_6, int sb_base_6, float3  mean_66, Matrix<float, 3, 3>  R_66, float3  t_66, float3  coeff_dc_71, ushort * packed_39, float2  * bounds_39, longlong base_39, longlong bounds_stride_39, longlong pair_pitch_39)
{
    float3  c_5;
    float3  _S4418;
    float3  _S4419;
    float3  _S4420;
    ColorRowQ16_0 row_6 = ColorRowQ16_x24init_0(packed_39, bounds_39, base_39, bounds_stride_39, pair_pitch_39);
    for(;;)
    {
        float3  _S4421 = mean_66 + mul_0(transpose_0(R_66), t_66);
        _S4418 = _S4421;
        for(;;)
        {
            float3  colors_114 = make_float3 (0.282094806432724f) * coeff_dc_71;
            if(degree_7 <= int(0))
            {
                c_5 = colors_114;
                break;
            }
            float _S4422 = _S4421.x;
            float _S4423 = _S4421.y;
            float _S4424 = _S4421.z;
            float inv_norm_58 = (F32_rsqrt((_S4422 * _S4422 + _S4423 * _S4423 + _S4424 * _S4424)));
            float x_67 = _S4422 * inv_norm_58;
            float y_60 = _S4423 * inv_norm_58;
            float z_61 = _S4424 * inv_norm_58;
            float _S4425 = - y_60;
            float3  _S4426 = _sh_load_q16_0(packed_39, bounds_39, base_39, int(0), bounds_stride_39, pair_pitch_39);
            float3  _S4427 = make_float3 (_S4425) * _S4426;
            float3  _S4428 = _sh_load_q16_0(packed_39, bounds_39, base_39, int(1), bounds_stride_39, pair_pitch_39);
            float3  _S4429 = _S4427 + make_float3 (z_61) * _S4428;
            float3  _S4430 = _sh_load_q16_0(packed_39, bounds_39, base_39, int(2), bounds_stride_39, pair_pitch_39);
            float3  colors_115 = colors_114 + make_float3 (0.48860251903533936f) * (_S4429 - make_float3 (x_67) * _S4430);
            if(degree_7 <= int(1))
            {
                c_5 = colors_115;
                break;
            }
            float z2_37 = z_61 * z_61;
            float fTmp0B_50 = -1.09254848957061768f * z_61;
            float fC1_37 = x_67 * x_67 - y_60 * y_60;
            float fS1_37 = 2.0f * x_67 * y_60;
            float pSH6_46 = 0.94617468118667603f * z2_37 - 0.31539157032966614f;
            float pSH7_40 = fTmp0B_50 * x_67;
            float pSH5_40 = fTmp0B_50 * y_60;
            float pSH8_40 = 0.54627424478530884f * fC1_37;
            float pSH4_40 = 0.54627424478530884f * fS1_37;
            float3  _S4431 = _sh_load_q16_0(packed_39, bounds_39, base_39, int(3), bounds_stride_39, pair_pitch_39);
            float3  _S4432 = make_float3 (pSH4_40) * _S4431;
            float3  _S4433 = _sh_load_q16_0(packed_39, bounds_39, base_39, int(4), bounds_stride_39, pair_pitch_39);
            float3  _S4434 = _S4432 + make_float3 (pSH5_40) * _S4433;
            float3  _S4435 = _sh_load_q16_0(packed_39, bounds_39, base_39, int(5), bounds_stride_39, pair_pitch_39);
            float3  _S4436 = _S4434 + make_float3 (pSH6_46) * _S4435;
            float3  _S4437 = _sh_load_q16_0(packed_39, bounds_39, base_39, int(6), bounds_stride_39, pair_pitch_39);
            float3  _S4438 = _S4436 + make_float3 (pSH7_40) * _S4437;
            float3  _S4439 = _sh_load_q16_0(packed_39, bounds_39, base_39, int(7), bounds_stride_39, pair_pitch_39);
            float3  colors_116 = colors_115 + (_S4438 + make_float3 (pSH8_40) * _S4439);
            if(degree_7 <= int(2))
            {
                c_5 = colors_116;
                break;
            }
            float fTmp0C_37 = -2.28522896766662598f * z2_37 + 0.4570457935333252f;
            float fTmp1B_37 = 1.44530570507049561f * z_61;
            float fC2_24 = x_67 * fC1_37 - y_60 * fS1_37;
            float fS2_24 = x_67 * fS1_37 + y_60 * fC1_37;
            float pSH12_35 = z_61 * (1.86588168144226074f * z2_37 - 1.11952900886535645f);
            float pSH13_29 = fTmp0C_37 * x_67;
            float pSH11_29 = fTmp0C_37 * y_60;
            float pSH14_29 = fTmp1B_37 * fC1_37;
            float pSH10_29 = fTmp1B_37 * fS1_37;
            float pSH15_29 = -0.59004360437393188f * fC2_24;
            float pSH9_29 = -0.59004360437393188f * fS2_24;
            float3  _S4440 = _sh_load_q16_0(packed_39, bounds_39, base_39, int(8), bounds_stride_39, pair_pitch_39);
            float3  _S4441 = make_float3 (pSH9_29) * _S4440;
            float3  _S4442 = _sh_load_q16_0(packed_39, bounds_39, base_39, int(9), bounds_stride_39, pair_pitch_39);
            float3  _S4443 = _S4441 + make_float3 (pSH10_29) * _S4442;
            float3  _S4444 = _sh_load_q16_0(packed_39, bounds_39, base_39, int(10), bounds_stride_39, pair_pitch_39);
            float3  _S4445 = _S4443 + make_float3 (pSH11_29) * _S4444;
            float3  _S4446 = _sh_load_q16_0(packed_39, bounds_39, base_39, int(11), bounds_stride_39, pair_pitch_39);
            float3  _S4447 = _S4445 + make_float3 (pSH12_35) * _S4446;
            float3  _S4448 = _sh_load_q16_0(packed_39, bounds_39, base_39, int(12), bounds_stride_39, pair_pitch_39);
            float3  _S4449 = _S4447 + make_float3 (pSH13_29) * _S4448;
            float3  _S4450 = _sh_load_q16_0(packed_39, bounds_39, base_39, int(13), bounds_stride_39, pair_pitch_39);
            float3  _S4451 = _S4449 + make_float3 (pSH14_29) * _S4450;
            float3  _S4452 = _sh_load_q16_0(packed_39, bounds_39, base_39, int(14), bounds_stride_39, pair_pitch_39);
            float3  colors_117 = colors_116 + (_S4451 + make_float3 (pSH15_29) * _S4452);
            if(degree_7 <= int(3))
            {
                c_5 = colors_117;
                break;
            }
            float fTmp0D_24 = z_61 * (-4.68332576751708984f * z2_37 + 2.00713968276977539f);
            float fTmp1C_24 = 3.31161141395568848f * z2_37 - 0.47308734059333801f;
            float fTmp2B_24 = -1.77013075351715088f * z_61;
            float pSH20_24 = 1.9843134880065918f * z_61 * pSH12_35 - 1.00623059272766113f * pSH6_46;
            float pSH21_18 = fTmp0D_24 * x_67;
            float pSH19_18 = fTmp0D_24 * y_60;
            float pSH22_18 = fTmp1C_24 * fC1_37;
            float pSH18_18 = fTmp1C_24 * fS1_37;
            float pSH23_18 = fTmp2B_24 * fC2_24;
            float pSH17_18 = fTmp2B_24 * fS2_24;
            float pSH24_18 = 0.62583571672439575f * (x_67 * fC2_24 - y_60 * fS2_24);
            float pSH16_18 = 0.62583571672439575f * (x_67 * fS2_24 + y_60 * fC2_24);
            float3  _S4453 = _sh_load_q16_0(packed_39, bounds_39, base_39, int(15), bounds_stride_39, pair_pitch_39);
            float3  _S4454 = make_float3 (pSH16_18) * _S4453;
            float3  _S4455 = _sh_load_q16_0(packed_39, bounds_39, base_39, int(16), bounds_stride_39, pair_pitch_39);
            float3  _S4456 = _S4454 + make_float3 (pSH17_18) * _S4455;
            float3  _S4457 = _sh_load_q16_0(packed_39, bounds_39, base_39, int(17), bounds_stride_39, pair_pitch_39);
            float3  _S4458 = _S4456 + make_float3 (pSH18_18) * _S4457;
            float3  _S4459 = _sh_load_q16_0(packed_39, bounds_39, base_39, int(18), bounds_stride_39, pair_pitch_39);
            float3  _S4460 = _S4458 + make_float3 (pSH19_18) * _S4459;
            float3  _S4461 = _sh_load_q16_0(packed_39, bounds_39, base_39, int(19), bounds_stride_39, pair_pitch_39);
            float3  _S4462 = _S4460 + make_float3 (pSH20_24) * _S4461;
            float3  _S4463 = _sh_load_q16_0(packed_39, bounds_39, base_39, int(20), bounds_stride_39, pair_pitch_39);
            float3  _S4464 = _S4462 + make_float3 (pSH21_18) * _S4463;
            float3  _S4465 = _sh_load_q16_0(packed_39, bounds_39, base_39, int(21), bounds_stride_39, pair_pitch_39);
            float3  _S4466 = _S4464 + make_float3 (pSH22_18) * _S4465;
            float3  _S4467 = _sh_load_q16_0(packed_39, bounds_39, base_39, int(22), bounds_stride_39, pair_pitch_39);
            float3  _S4468 = _S4466 + make_float3 (pSH23_18) * _S4467;
            float3  _S4469 = _sh_load_q16_0(packed_39, bounds_39, base_39, int(23), bounds_stride_39, pair_pitch_39);
            c_5 = colors_117 + (_S4468 + make_float3 (pSH24_18) * _S4469);
            break;
        }
        float3  _S4470 = c_5 + make_float3 (0.5f);
        float3  _S4471 = make_float3 (0.0f);
        _S4419 = _S4471;
        _S4420 = max_0(_S4470, _S4471);
        break;
    }
    for(;;)
    {
        if(lobes_6 <= int(0))
        {
            c_5 = _S4419;
            break;
        }
        float3  _S4472 = normalize_0(_S4418);
        int l_6 = int(0);
        c_5 = _S4419;
        for(;;)
        {
            if(l_6 < lobes_6)
            {
            }
            else
            {
                break;
            }
            float3  _S4473;
            int _S4474 = sb_base_6 + int(2) * l_6;
            float3  _S4475 = _sh_load_q16_0(row_6.packed_37, row_6.bounds_37, row_6.base_37, _S4474, row_6.bounds_stride_37, row_6.pair_pitch_37);
            float3  _S4476 = _sh_load_q16_0(row_6.packed_37, row_6.bounds_37, row_6.base_37, _S4474 + int(1), row_6.bounds_stride_37, row_6.pair_pitch_37);
            for(;;)
            {
                float _S4477 = _S4476.x;
                float _S4478 = _S4476.y;
                float st_6 = (F32_sin((_S4477)));
                float _S4479 = (F32_min((dot_0(_S4472, make_float3 (st_6 * (F32_cos((_S4478))), st_6 * (F32_sin((_S4478))), (F32_cos((_S4477)))))), (1.0f)));
                if(!(_S4479 > 0.0f))
                {
                    _S4473 = _S4419;
                    break;
                }
                float bx_18 = 6.93147182464599609f * _S4475.x;
                float bx_19 = 6.93147182464599609f * _S4475.y;
                float bx_20 = 6.93147182464599609f * _S4475.z;
                _S4473 = make_float3 ((F32_pow((_S4479), (4.0f * (F32_exp(((F32_min((_S4476.z), (80.0f)))))))))) * make_float3 (((F32_max((bx_18), (0.0f))) + (F32_log((1.0f + (F32_exp((- (F32_abs((bx_18)))))))))) / 6.93147182464599609f, ((F32_max((bx_19), (0.0f))) + (F32_log((1.0f + (F32_exp((- (F32_abs((bx_19)))))))))) / 6.93147182464599609f, ((F32_max((bx_20), (0.0f))) + (F32_log((1.0f + (F32_exp((- (F32_abs((bx_20)))))))))) / 6.93147182464599609f);
                break;
            }
            float3  c_6 = c_5 + _S4473;
            l_6 = l_6 + int(1);
            c_5 = c_6;
        }
        break;
    }
    return _S4420 + c_5;
}

inline __device__ void row_to_color_q16_vjp_inplace(int degree_8, int lobes_7, int sb_base_7, float3  mean_67, Matrix<float, 3, 3>  R_67, float3  t_67, float3  coeff_dc_72, ushort * packed_40, float2  * bounds_40, longlong base_40, longlong bounds_stride_40, longlong pair_pitch_40, float3  v_colors_45, float3  * v_coeff_dc_44, float3  * v_coeffs_44, float3  * v_mean_44, Matrix<float, 3, 3>  * v_R_44, float3  * v_t_44)
{
    float3  _S4480;
    bool _S4481;
    float3  _S4482;
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S4483;
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S4484;
    ColorRowQ16_0 row_7 = ColorRowQ16_x24init_0(packed_40, bounds_40, base_40, bounds_stride_40, pair_pitch_40);
    for(;;)
    {
        for(;;)
        {
            float3  v_viewdir_32;
            Matrix<float, 3, 3>  _S4485 = transpose_0(R_67);
            float3  _S4486 = mean_67 + mul_0(_S4485, t_67);
            _S4480 = _S4486;
            for(;;)
            {
                float3  colors_118 = make_float3 (0.282094806432724f) * coeff_dc_72;
                bool _S4487 = degree_8 <= int(0);
                _S4481 = _S4487;
                if(_S4487)
                {
                    v_viewdir_32 = colors_118;
                    break;
                }
                float _S4488 = _S4486.x;
                float _S4489 = _S4486.y;
                float _S4490 = _S4486.z;
                float inv_norm_59 = (F32_rsqrt((_S4488 * _S4488 + _S4489 * _S4489 + _S4490 * _S4490)));
                float x_68 = _S4488 * inv_norm_59;
                float y_61 = _S4489 * inv_norm_59;
                float z_62 = _S4490 * inv_norm_59;
                float _S4491 = - y_61;
                float3  _S4492 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(0), bounds_stride_40, pair_pitch_40);
                float3  _S4493 = make_float3 (_S4491) * _S4492;
                float3  _S4494 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(1), bounds_stride_40, pair_pitch_40);
                float3  _S4495 = _S4493 + make_float3 (z_62) * _S4494;
                float3  _S4496 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(2), bounds_stride_40, pair_pitch_40);
                float3  colors_119 = colors_118 + make_float3 (0.48860251903533936f) * (_S4495 - make_float3 (x_68) * _S4496);
                if(degree_8 <= int(1))
                {
                    v_viewdir_32 = colors_119;
                    break;
                }
                float z2_38 = z_62 * z_62;
                float fTmp0B_51 = -1.09254848957061768f * z_62;
                float fC1_38 = x_68 * x_68 - y_61 * y_61;
                float fS1_38 = 2.0f * x_68 * y_61;
                float pSH6_47 = 0.94617468118667603f * z2_38 - 0.31539157032966614f;
                float pSH7_41 = fTmp0B_51 * x_68;
                float pSH5_41 = fTmp0B_51 * y_61;
                float pSH8_41 = 0.54627424478530884f * fC1_38;
                float pSH4_41 = 0.54627424478530884f * fS1_38;
                float3  _S4497 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(3), bounds_stride_40, pair_pitch_40);
                float3  _S4498 = make_float3 (pSH4_41) * _S4497;
                float3  _S4499 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(4), bounds_stride_40, pair_pitch_40);
                float3  _S4500 = _S4498 + make_float3 (pSH5_41) * _S4499;
                float3  _S4501 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(5), bounds_stride_40, pair_pitch_40);
                float3  _S4502 = _S4500 + make_float3 (pSH6_47) * _S4501;
                float3  _S4503 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(6), bounds_stride_40, pair_pitch_40);
                float3  _S4504 = _S4502 + make_float3 (pSH7_41) * _S4503;
                float3  _S4505 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(7), bounds_stride_40, pair_pitch_40);
                float3  colors_120 = colors_119 + (_S4504 + make_float3 (pSH8_41) * _S4505);
                if(degree_8 <= int(2))
                {
                    v_viewdir_32 = colors_120;
                    break;
                }
                float fTmp0C_38 = -2.28522896766662598f * z2_38 + 0.4570457935333252f;
                float fTmp1B_38 = 1.44530570507049561f * z_62;
                float fC2_25 = x_68 * fC1_38 - y_61 * fS1_38;
                float fS2_25 = x_68 * fS1_38 + y_61 * fC1_38;
                float pSH12_36 = z_62 * (1.86588168144226074f * z2_38 - 1.11952900886535645f);
                float pSH13_30 = fTmp0C_38 * x_68;
                float pSH11_30 = fTmp0C_38 * y_61;
                float pSH14_30 = fTmp1B_38 * fC1_38;
                float pSH10_30 = fTmp1B_38 * fS1_38;
                float pSH15_30 = -0.59004360437393188f * fC2_25;
                float pSH9_30 = -0.59004360437393188f * fS2_25;
                float3  _S4506 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(8), bounds_stride_40, pair_pitch_40);
                float3  _S4507 = make_float3 (pSH9_30) * _S4506;
                float3  _S4508 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(9), bounds_stride_40, pair_pitch_40);
                float3  _S4509 = _S4507 + make_float3 (pSH10_30) * _S4508;
                float3  _S4510 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(10), bounds_stride_40, pair_pitch_40);
                float3  _S4511 = _S4509 + make_float3 (pSH11_30) * _S4510;
                float3  _S4512 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(11), bounds_stride_40, pair_pitch_40);
                float3  _S4513 = _S4511 + make_float3 (pSH12_36) * _S4512;
                float3  _S4514 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(12), bounds_stride_40, pair_pitch_40);
                float3  _S4515 = _S4513 + make_float3 (pSH13_30) * _S4514;
                float3  _S4516 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(13), bounds_stride_40, pair_pitch_40);
                float3  _S4517 = _S4515 + make_float3 (pSH14_30) * _S4516;
                float3  _S4518 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(14), bounds_stride_40, pair_pitch_40);
                float3  colors_121 = colors_120 + (_S4517 + make_float3 (pSH15_30) * _S4518);
                if(degree_8 <= int(3))
                {
                    v_viewdir_32 = colors_121;
                    break;
                }
                float fTmp0D_25 = z_62 * (-4.68332576751708984f * z2_38 + 2.00713968276977539f);
                float fTmp1C_25 = 3.31161141395568848f * z2_38 - 0.47308734059333801f;
                float fTmp2B_25 = -1.77013075351715088f * z_62;
                float pSH20_25 = 1.9843134880065918f * z_62 * pSH12_36 - 1.00623059272766113f * pSH6_47;
                float pSH21_19 = fTmp0D_25 * x_68;
                float pSH19_19 = fTmp0D_25 * y_61;
                float pSH22_19 = fTmp1C_25 * fC1_38;
                float pSH18_19 = fTmp1C_25 * fS1_38;
                float pSH23_19 = fTmp2B_25 * fC2_25;
                float pSH17_19 = fTmp2B_25 * fS2_25;
                float pSH24_19 = 0.62583571672439575f * (x_68 * fC2_25 - y_61 * fS2_25);
                float pSH16_19 = 0.62583571672439575f * (x_68 * fS2_25 + y_61 * fC2_25);
                float3  _S4519 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(15), bounds_stride_40, pair_pitch_40);
                float3  _S4520 = make_float3 (pSH16_19) * _S4519;
                float3  _S4521 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(16), bounds_stride_40, pair_pitch_40);
                float3  _S4522 = _S4520 + make_float3 (pSH17_19) * _S4521;
                float3  _S4523 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(17), bounds_stride_40, pair_pitch_40);
                float3  _S4524 = _S4522 + make_float3 (pSH18_19) * _S4523;
                float3  _S4525 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(18), bounds_stride_40, pair_pitch_40);
                float3  _S4526 = _S4524 + make_float3 (pSH19_19) * _S4525;
                float3  _S4527 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(19), bounds_stride_40, pair_pitch_40);
                float3  _S4528 = _S4526 + make_float3 (pSH20_25) * _S4527;
                float3  _S4529 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(20), bounds_stride_40, pair_pitch_40);
                float3  _S4530 = _S4528 + make_float3 (pSH21_19) * _S4529;
                float3  _S4531 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(21), bounds_stride_40, pair_pitch_40);
                float3  _S4532 = _S4530 + make_float3 (pSH22_19) * _S4531;
                float3  _S4533 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(22), bounds_stride_40, pair_pitch_40);
                float3  _S4534 = _S4532 + make_float3 (pSH23_19) * _S4533;
                float3  _S4535 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(23), bounds_stride_40, pair_pitch_40);
                v_viewdir_32 = colors_121 + (_S4534 + make_float3 (pSH24_19) * _S4535);
                break;
            }
            float3  _S4536 = v_colors_45 * make_float3 (float((v_viewdir_32.x) >= -0.5f), float((v_viewdir_32.y) >= -0.5f), float((v_viewdir_32.z) >= -0.5f));
            float3  v_viewdir_33 = make_float3 (0.0f);
            _S4482 = v_viewdir_33;
            for(;;)
            {
                *v_coeff_dc_44 = *v_coeff_dc_44 + make_float3 (0.282094806432724f) * _S4536;
                if(_S4481)
                {
                    v_viewdir_32 = v_viewdir_33;
                    break;
                }
                float _S4537 = _S4486.x;
                float _S4538 = _S4486.y;
                float _S4539 = _S4486.z;
                float inorm_9 = (F32_rsqrt((_S4537 * _S4537 + _S4538 * _S4538 + _S4539 * _S4539)));
                float x_69 = _S4537 * inorm_9;
                float y_62 = _S4538 * inorm_9;
                float z_63 = _S4539 * inorm_9;
                float3  * _S4540 = v_coeffs_44 + int(0);
                *_S4540 = *_S4540 + make_float3 (-0.48860251903533936f * y_62) * _S4536;
                float3  * _S4541 = v_coeffs_44 + int(1);
                *_S4541 = *_S4541 + make_float3 (0.48860251903533936f * z_63) * _S4536;
                float3  * _S4542 = v_coeffs_44 + int(2);
                *_S4542 = *_S4542 + make_float3 (-0.48860251903533936f * x_69) * _S4536;
                float3  _S4543 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(2), bounds_stride_40, pair_pitch_40);
                float _S4544 = -0.48860251903533936f * dot_0(_S4543, _S4536);
                float3  _S4545 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(0), bounds_stride_40, pair_pitch_40);
                float _S4546 = -0.48860251903533936f * dot_0(_S4545, _S4536);
                float3  _S4547 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(1), bounds_stride_40, pair_pitch_40);
                float _S4548 = 0.48860251903533936f * dot_0(_S4547, _S4536);
                if(degree_8 <= int(1))
                {
                    float3  dir_n_48 = make_float3 (x_69, y_62, z_63);
                    float3  v_dir_n_64 = make_float3 (_S4544, _S4546, _S4548);
                    v_viewdir_32 = (v_dir_n_64 - make_float3 (dot_0(v_dir_n_64, dir_n_48)) * dir_n_48) * make_float3 (inorm_9);
                    break;
                }
                float z2_39 = z_63 * z_63;
                float fTmp0B_52 = -1.09254848957061768f * z_63;
                float fC1_39 = x_69 * x_69 - y_62 * y_62;
                float _S4549 = 2.0f * x_69;
                float fS1_39 = _S4549 * y_62;
                float pSH6_48 = 0.94617468118667603f * z2_39 - 0.31539157032966614f;
                float pSH7_42 = fTmp0B_52 * x_69;
                float pSH5_42 = fTmp0B_52 * y_62;
                float pSH8_42 = 0.54627424478530884f * fC1_39;
                float pSH4_42 = 0.54627424478530884f * fS1_39;
                float3  * _S4550 = v_coeffs_44 + int(3);
                *_S4550 = *_S4550 + make_float3 (pSH4_42) * _S4536;
                float3  * _S4551 = v_coeffs_44 + int(4);
                *_S4551 = *_S4551 + make_float3 (pSH5_42) * _S4536;
                float3  * _S4552 = v_coeffs_44 + int(5);
                *_S4552 = *_S4552 + make_float3 (pSH6_48) * _S4536;
                float3  * _S4553 = v_coeffs_44 + int(6);
                *_S4553 = *_S4553 + make_float3 (pSH7_42) * _S4536;
                float3  * _S4554 = v_coeffs_44 + int(7);
                *_S4554 = *_S4554 + make_float3 (pSH8_42) * _S4536;
                float fC1_y_20 = -2.0f * y_62;
                float fS1_x_20 = 2.0f * y_62;
                float pSH6_z_24 = 1.89234936237335205f * z_63;
                float pSH7_z_20 = -1.09254848957061768f * x_69;
                float pSH5_z_20 = -1.09254848957061768f * y_62;
                float pSH8_x_28 = 0.54627424478530884f * _S4549;
                float pSH8_y_20 = 0.54627424478530884f * fC1_y_20;
                float pSH4_x_20 = 0.54627424478530884f * fS1_x_20;
                float3  _S4555 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(3), bounds_stride_40, pair_pitch_40);
                float3  _S4556 = make_float3 (pSH4_x_20) * _S4555;
                float3  _S4557 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(7), bounds_stride_40, pair_pitch_40);
                float3  _S4558 = _S4556 + make_float3 (pSH8_x_28) * _S4557;
                float3  _S4559 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(6), bounds_stride_40, pair_pitch_40);
                float v_x_58 = _S4544 + dot_0(_S4536, _S4558 + make_float3 (fTmp0B_52) * _S4559);
                float3  _S4560 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(3), bounds_stride_40, pair_pitch_40);
                float3  _S4561 = make_float3 (pSH8_x_28) * _S4560;
                float3  _S4562 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(7), bounds_stride_40, pair_pitch_40);
                float3  _S4563 = _S4561 + make_float3 (pSH8_y_20) * _S4562;
                float3  _S4564 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(4), bounds_stride_40, pair_pitch_40);
                float v_y_58 = _S4546 + dot_0(_S4536, _S4563 + make_float3 (fTmp0B_52) * _S4564);
                float3  _S4565 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(5), bounds_stride_40, pair_pitch_40);
                float3  _S4566 = make_float3 (pSH6_z_24) * _S4565;
                float3  _S4567 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(6), bounds_stride_40, pair_pitch_40);
                float3  _S4568 = _S4566 + make_float3 (pSH7_z_20) * _S4567;
                float3  _S4569 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(4), bounds_stride_40, pair_pitch_40);
                float v_z_44 = _S4548 + dot_0(_S4536, _S4568 + make_float3 (pSH5_z_20) * _S4569);
                if(degree_8 <= int(2))
                {
                    float3  dir_n_49 = make_float3 (x_69, y_62, z_63);
                    float3  v_dir_n_65 = make_float3 (v_x_58, v_y_58, v_z_44);
                    v_viewdir_32 = (v_dir_n_65 - make_float3 (dot_0(v_dir_n_65, dir_n_49)) * dir_n_49) * make_float3 (inorm_9);
                    break;
                }
                float fTmp0C_39 = -2.28522896766662598f * z2_39 + 0.4570457935333252f;
                float fTmp1B_39 = 1.44530570507049561f * z_63;
                float fC2_26 = x_69 * fC1_39 - y_62 * fS1_39;
                float fS2_26 = x_69 * fS1_39 + y_62 * fC1_39;
                float pSH12_37 = z_63 * (1.86588168144226074f * z2_39 - 1.11952900886535645f);
                float pSH13_31 = fTmp0C_39 * x_69;
                float pSH11_31 = fTmp0C_39 * y_62;
                float pSH14_31 = fTmp1B_39 * fC1_39;
                float pSH10_31 = fTmp1B_39 * fS1_39;
                float pSH15_31 = -0.59004360437393188f * fC2_26;
                float pSH9_31 = -0.59004360437393188f * fS2_26;
                float3  * _S4570 = v_coeffs_44 + int(8);
                *_S4570 = *_S4570 + make_float3 (pSH9_31) * _S4536;
                float3  * _S4571 = v_coeffs_44 + int(9);
                *_S4571 = *_S4571 + make_float3 (pSH10_31) * _S4536;
                float3  * _S4572 = v_coeffs_44 + int(10);
                *_S4572 = *_S4572 + make_float3 (pSH11_31) * _S4536;
                float3  * _S4573 = v_coeffs_44 + int(11);
                *_S4573 = *_S4573 + make_float3 (pSH12_37) * _S4536;
                float3  * _S4574 = v_coeffs_44 + int(12);
                *_S4574 = *_S4574 + make_float3 (pSH13_31) * _S4536;
                float3  * _S4575 = v_coeffs_44 + int(13);
                *_S4575 = *_S4575 + make_float3 (pSH14_31) * _S4536;
                float3  * _S4576 = v_coeffs_44 + int(14);
                *_S4576 = *_S4576 + make_float3 (pSH15_31) * _S4536;
                float fTmp0C_z_20 = -4.57045793533325195f * z_63;
                float _S4577 = x_69 * _S4549;
                float fC2_x_12 = fC1_39 + _S4577 - y_62 * fS1_x_20;
                float _S4578 = y_62 * _S4549;
                float fC2_y_12 = x_69 * fC1_y_20 - fS1_39 - _S4578;
                float fS2_x_12 = fS1_39 + x_69 * fS1_x_20 + _S4578;
                float fS2_y_12 = _S4577 + fC1_39 + y_62 * fC1_y_20;
                float pSH12_z_18 = 5.59764480590820312f * z2_39 - 1.11952900886535645f;
                float pSH13_z_14 = fTmp0C_z_20 * x_69;
                float pSH11_z_14 = fTmp0C_z_20 * y_62;
                float pSH14_x_20 = fTmp1B_39 * _S4549;
                float pSH14_y_14 = fTmp1B_39 * fC1_y_20;
                float pSH14_z_14 = 1.44530570507049561f * fC1_39;
                float pSH10_x_14 = fTmp1B_39 * fS1_x_20;
                float pSH10_z_14 = 1.44530570507049561f * fS1_39;
                float pSH15_x_14 = -0.59004360437393188f * fC2_x_12;
                float pSH15_y_14 = -0.59004360437393188f * fC2_y_12;
                float pSH9_x_14 = -0.59004360437393188f * fS2_x_12;
                float pSH9_y_14 = -0.59004360437393188f * fS2_y_12;
                float3  _S4579 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(8), bounds_stride_40, pair_pitch_40);
                float3  _S4580 = make_float3 (pSH9_x_14) * _S4579;
                float3  _S4581 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(14), bounds_stride_40, pair_pitch_40);
                float3  _S4582 = _S4580 + make_float3 (pSH15_x_14) * _S4581;
                float3  _S4583 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(9), bounds_stride_40, pair_pitch_40);
                float3  _S4584 = _S4582 + make_float3 (pSH10_x_14) * _S4583;
                float3  _S4585 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(13), bounds_stride_40, pair_pitch_40);
                float3  _S4586 = _S4584 + make_float3 (pSH14_x_20) * _S4585;
                float3  _S4587 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(12), bounds_stride_40, pair_pitch_40);
                float v_x_59 = v_x_58 + dot_0(_S4536, _S4586 + make_float3 (fTmp0C_39) * _S4587);
                float3  _S4588 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(8), bounds_stride_40, pair_pitch_40);
                float3  _S4589 = make_float3 (pSH9_y_14) * _S4588;
                float3  _S4590 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(14), bounds_stride_40, pair_pitch_40);
                float3  _S4591 = _S4589 + make_float3 (pSH15_y_14) * _S4590;
                float3  _S4592 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(9), bounds_stride_40, pair_pitch_40);
                float3  _S4593 = _S4591 + make_float3 (pSH14_x_20) * _S4592;
                float3  _S4594 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(13), bounds_stride_40, pair_pitch_40);
                float3  _S4595 = _S4593 + make_float3 (pSH14_y_14) * _S4594;
                float3  _S4596 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(10), bounds_stride_40, pair_pitch_40);
                float v_y_59 = v_y_58 + dot_0(_S4536, _S4595 + make_float3 (fTmp0C_39) * _S4596);
                float3  _S4597 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(11), bounds_stride_40, pair_pitch_40);
                float3  _S4598 = make_float3 (pSH12_z_18) * _S4597;
                float3  _S4599 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(12), bounds_stride_40, pair_pitch_40);
                float3  _S4600 = _S4598 + make_float3 (pSH13_z_14) * _S4599;
                float3  _S4601 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(10), bounds_stride_40, pair_pitch_40);
                float3  _S4602 = _S4600 + make_float3 (pSH11_z_14) * _S4601;
                float3  _S4603 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(13), bounds_stride_40, pair_pitch_40);
                float3  _S4604 = _S4602 + make_float3 (pSH14_z_14) * _S4603;
                float3  _S4605 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(9), bounds_stride_40, pair_pitch_40);
                float v_z_45 = v_z_44 + dot_0(_S4536, _S4604 + make_float3 (pSH10_z_14) * _S4605);
                if(degree_8 <= int(3))
                {
                    float3  dir_n_50 = make_float3 (x_69, y_62, z_63);
                    float3  v_dir_n_66 = make_float3 (v_x_59, v_y_59, v_z_45);
                    v_viewdir_32 = (v_dir_n_66 - make_float3 (dot_0(v_dir_n_66, dir_n_50)) * dir_n_50) * make_float3 (inorm_9);
                    break;
                }
                float fTmp0D_26 = z_63 * (-4.68332576751708984f * z2_39 + 2.00713968276977539f);
                float fTmp1C_26 = 3.31161141395568848f * z2_39 - 0.47308734059333801f;
                float fTmp2B_26 = -1.77013075351715088f * z_63;
                float pSH20_26 = 1.9843134880065918f * z_63 * pSH12_37 + -1.00623059272766113f * pSH6_48;
                float pSH21_20 = fTmp0D_26 * x_69;
                float pSH19_20 = fTmp0D_26 * y_62;
                float pSH22_20 = fTmp1C_26 * fC1_39;
                float pSH18_20 = fTmp1C_26 * fS1_39;
                float pSH23_20 = fTmp2B_26 * fC2_26;
                float pSH17_20 = fTmp2B_26 * fS2_26;
                float pSH24_20 = 0.62583571672439575f * (x_69 * fC2_26 - y_62 * fS2_26);
                float pSH16_20 = 0.62583571672439575f * (x_69 * fS2_26 + y_62 * fC2_26);
                float3  * _S4606 = v_coeffs_44 + int(15);
                *_S4606 = *_S4606 + make_float3 (pSH16_20) * _S4536;
                float3  * _S4607 = v_coeffs_44 + int(16);
                *_S4607 = *_S4607 + make_float3 (pSH17_20) * _S4536;
                float3  * _S4608 = v_coeffs_44 + int(17);
                *_S4608 = *_S4608 + make_float3 (pSH18_20) * _S4536;
                float3  * _S4609 = v_coeffs_44 + int(18);
                *_S4609 = *_S4609 + make_float3 (pSH19_20) * _S4536;
                float3  * _S4610 = v_coeffs_44 + int(19);
                *_S4610 = *_S4610 + make_float3 (pSH20_26) * _S4536;
                float3  * _S4611 = v_coeffs_44 + int(20);
                *_S4611 = *_S4611 + make_float3 (pSH21_20) * _S4536;
                float3  * _S4612 = v_coeffs_44 + int(21);
                *_S4612 = *_S4612 + make_float3 (pSH22_20) * _S4536;
                float3  * _S4613 = v_coeffs_44 + int(22);
                *_S4613 = *_S4613 + make_float3 (pSH23_20) * _S4536;
                float3  * _S4614 = v_coeffs_44 + int(23);
                *_S4614 = *_S4614 + make_float3 (pSH24_20) * _S4536;
                float fTmp0D_z_12 = -14.04997730255126953f * z2_39 + 2.00713968276977539f;
                float fTmp1C_z_12 = 6.62322282791137695f * z_63;
                float pSH20_z_8 = 1.9843134880065918f * (pSH12_37 + z_63 * pSH12_z_18) + -1.00623059272766113f * pSH6_z_24;
                float pSH21_z_8 = fTmp0D_z_12 * x_69;
                float pSH19_z_8 = fTmp0D_z_12 * y_62;
                float pSH22_x_12 = fTmp1C_26 * _S4549;
                float pSH22_y_8 = fTmp1C_26 * fC1_y_20;
                float pSH22_z_8 = fTmp1C_z_12 * fC1_39;
                float pSH18_x_8 = fTmp1C_26 * fS1_x_20;
                float pSH18_z_8 = fTmp1C_z_12 * fS1_39;
                float pSH23_x_8 = fTmp2B_26 * fC2_x_12;
                float pSH23_y_8 = fTmp2B_26 * fC2_y_12;
                float pSH23_z_8 = -1.77013075351715088f * fC2_26;
                float pSH17_x_8 = fTmp2B_26 * fS2_x_12;
                float pSH17_y_8 = fTmp2B_26 * fS2_y_12;
                float pSH17_z_8 = -1.77013075351715088f * fS2_26;
                float pSH24_x_8 = 0.62583571672439575f * (fC2_26 + x_69 * fC2_x_12 - y_62 * fS2_x_12);
                float pSH24_y_8 = 0.62583571672439575f * (x_69 * fC2_y_12 - fS2_26 - y_62 * fS2_y_12);
                float pSH16_x_8 = 0.62583571672439575f * (fS2_26 + y_62 * fC2_x_12 + x_69 * fS2_x_12);
                float pSH16_y_8 = 0.62583571672439575f * (x_69 * fS2_y_12 + fC2_26 + y_62 * fC2_y_12);
                float3  _S4615 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(15), bounds_stride_40, pair_pitch_40);
                float3  _S4616 = make_float3 (pSH16_x_8) * _S4615;
                float3  _S4617 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(23), bounds_stride_40, pair_pitch_40);
                float3  _S4618 = _S4616 + make_float3 (pSH24_x_8) * _S4617;
                float3  _S4619 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(16), bounds_stride_40, pair_pitch_40);
                float3  _S4620 = _S4618 + make_float3 (pSH17_x_8) * _S4619;
                float3  _S4621 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(22), bounds_stride_40, pair_pitch_40);
                float3  _S4622 = _S4620 + make_float3 (pSH23_x_8) * _S4621;
                float3  _S4623 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(17), bounds_stride_40, pair_pitch_40);
                float3  _S4624 = _S4622 + make_float3 (pSH18_x_8) * _S4623;
                float3  _S4625 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(21), bounds_stride_40, pair_pitch_40);
                float3  _S4626 = _S4624 + make_float3 (pSH22_x_12) * _S4625;
                float3  _S4627 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(20), bounds_stride_40, pair_pitch_40);
                float v_x_60 = v_x_59 + dot_0(_S4536, _S4626 + make_float3 (fTmp0D_26) * _S4627);
                float3  _S4628 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(15), bounds_stride_40, pair_pitch_40);
                float3  _S4629 = make_float3 (pSH16_y_8) * _S4628;
                float3  _S4630 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(23), bounds_stride_40, pair_pitch_40);
                float3  _S4631 = _S4629 + make_float3 (pSH24_y_8) * _S4630;
                float3  _S4632 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(16), bounds_stride_40, pair_pitch_40);
                float3  _S4633 = _S4631 + make_float3 (pSH17_y_8) * _S4632;
                float3  _S4634 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(22), bounds_stride_40, pair_pitch_40);
                float3  _S4635 = _S4633 + make_float3 (pSH23_y_8) * _S4634;
                float3  _S4636 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(17), bounds_stride_40, pair_pitch_40);
                float3  _S4637 = _S4635 + make_float3 (pSH22_x_12) * _S4636;
                float3  _S4638 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(21), bounds_stride_40, pair_pitch_40);
                float3  _S4639 = _S4637 + make_float3 (pSH22_y_8) * _S4638;
                float3  _S4640 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(18), bounds_stride_40, pair_pitch_40);
                float v_y_60 = v_y_59 + dot_0(_S4536, _S4639 + make_float3 (fTmp0D_26) * _S4640);
                float3  _S4641 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(19), bounds_stride_40, pair_pitch_40);
                float3  _S4642 = make_float3 (pSH20_z_8) * _S4641;
                float3  _S4643 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(20), bounds_stride_40, pair_pitch_40);
                float3  _S4644 = _S4642 + make_float3 (pSH21_z_8) * _S4643;
                float3  _S4645 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(18), bounds_stride_40, pair_pitch_40);
                float3  _S4646 = _S4644 + make_float3 (pSH19_z_8) * _S4645;
                float3  _S4647 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(21), bounds_stride_40, pair_pitch_40);
                float3  _S4648 = _S4646 + make_float3 (pSH22_z_8) * _S4647;
                float3  _S4649 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(17), bounds_stride_40, pair_pitch_40);
                float3  _S4650 = _S4648 + make_float3 (pSH18_z_8) * _S4649;
                float3  _S4651 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(22), bounds_stride_40, pair_pitch_40);
                float3  _S4652 = _S4650 + make_float3 (pSH23_z_8) * _S4651;
                float3  _S4653 = _sh_load_q16_0(packed_40, bounds_40, base_40, int(16), bounds_stride_40, pair_pitch_40);
                float3  dir_n_51 = make_float3 (x_69, y_62, z_63);
                float3  v_dir_n_67 = make_float3 (v_x_60, v_y_60, v_z_45 + dot_0(_S4536, _S4652 + make_float3 (pSH17_z_8) * _S4653));
                v_viewdir_32 = (v_dir_n_67 - make_float3 (dot_0(v_dir_n_67, dir_n_51)) * dir_n_51) * make_float3 (inorm_9);
                break;
            }
            Matrix<float, 3, 3>  _S4654 = makeMatrix<float, 3, 3> (0.0f);
            (&_S4483)->primal_0 = _S4485;
            (&_S4483)->differential_0 = _S4654;
            DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S4655;
            (&_S4655)->primal_0 = _S4485;
            (&_S4655)->differential_0 = _S4654;
            float3  _S4656 = make_float3 (0.0f);
            (&_S4484)->primal_0 = t_67;
            (&_S4484)->differential_0 = _S4656;
            DiffPair_vectorx3Cfloatx2C3x3E_0 _S4657;
            (&_S4657)->primal_0 = t_67;
            (&_S4657)->differential_0 = _S4656;
            s_bwd_prop_mul_0(&_S4655, &_S4657, v_viewdir_32);
            Matrix<float, 3, 3>  _S4658 = transpose_0(_S4655.differential_0);
            *v_mean_44 = *v_mean_44 + v_viewdir_32;
            *v_R_44 = *v_R_44 + _S4658;
            *v_t_44 = *v_t_44 + _S4657.differential_0;
            break;
        }
        break;
    }
    for(;;)
    {
        if(lobes_7 <= int(0))
        {
            break;
        }
        float inorm_10 = (F32_rsqrt((dot_0(_S4480, _S4480))));
        float3  dir_10 = _S4480 * make_float3 (inorm_10);
        int l_7 = int(0);
        float3  v_dir_4 = _S4482;
        for(;;)
        {
            if(l_7 < lobes_7)
            {
            }
            else
            {
                break;
            }
            float3  v_rgb_4;
            int j_7 = sb_base_7 + int(2) * l_7;
            float3  v_tpb_4 = _S4482;
            float3  _S4659 = _sh_load_q16_0(row_7.packed_37, row_7.bounds_37, row_7.base_37, j_7, row_7.bounds_stride_37, row_7.pair_pitch_37);
            int _S4660 = j_7 + int(1);
            float3  _S4661 = _sh_load_q16_0(row_7.packed_37, row_7.bounds_37, row_7.base_37, _S4660, row_7.bounds_stride_37, row_7.pair_pitch_37);
            for(;;)
            {
                float _S4662 = _S4661.x;
                float st_7 = (F32_sin((_S4662)));
                float ct_4 = (F32_cos((_S4662)));
                float _S4663 = _S4661.y;
                float sp_4 = (F32_sin((_S4663)));
                float cp_4 = (F32_cos((_S4663)));
                float3  axis_4 = make_float3 (st_7 * cp_4, st_7 * sp_4, ct_4);
                float _S4664 = (F32_min((dot_0(dir_10, axis_4)), (1.0f)));
                if(!(_S4664 > 0.0f))
                {
                    v_rgb_4 = _S4482;
                    break;
                }
                float n_4 = 4.0f * (F32_exp(((F32_min((_S4661.z), (80.0f))))));
                float log_d_4 = (F32_log((_S4664)));
                float nl_4 = n_4 * log_d_4;
                float w_4 = (F32_exp((nl_4)));
                float3  _S4665 = make_float3 (1.0f);
                float3  _S4666 = make_float3 (w_4) * v_colors_45 * (_S4665 / (_S4665 + exp_0(make_float3 (-6.93147182464599609f) * _S4659)));
                float bx_21 = 6.93147182464599609f * _S4659.x;
                float bx_22 = 6.93147182464599609f * _S4659.y;
                float bx_23 = 6.93147182464599609f * _S4659.z;
                float s_4 = dot_0(v_colors_45, make_float3 (((F32_max((bx_21), (0.0f))) + (F32_log((1.0f + (F32_exp((- (F32_abs((bx_21)))))))))) / 6.93147182464599609f, ((F32_max((bx_22), (0.0f))) + (F32_log((1.0f + (F32_exp((- (F32_abs((bx_22)))))))))) / 6.93147182464599609f, ((F32_max((bx_23), (0.0f))) + (F32_log((1.0f + (F32_exp((- (F32_abs((bx_23)))))))))) / 6.93147182464599609f));
                float log_ds_4;
                if(n_4 < 1.0f)
                {
                    log_ds_4 = (F32_max((log_d_4), (-6.90775537490844727f)));
                }
                else
                {
                    log_ds_4 = log_d_4;
                }
                float g_4 = s_4 * n_4 * (F32_exp(((n_4 - 1.0f) * log_ds_4)));
                float3  _S4667 = v_dir_4 + make_float3 (g_4) * axis_4;
                *&((&v_tpb_4)->x) = *&((&v_tpb_4)->x) + g_4 * dot_0(dir_10, make_float3 (ct_4 * cp_4, ct_4 * sp_4, - st_7));
                *&((&v_tpb_4)->y) = *&((&v_tpb_4)->y) + g_4 * (dir_10.y * st_7 * cp_4 - dir_10.x * st_7 * sp_4);
                bool _S4668;
                if(w_4 > 0.0f)
                {
                    _S4668 = nl_4 > -1.00000001504746622e+30f;
                }
                else
                {
                    _S4668 = false;
                }
                float _S4669;
                if(_S4668)
                {
                    _S4669 = s_4 * w_4 * nl_4;
                }
                else
                {
                    _S4669 = 0.0f;
                }
                *&((&v_tpb_4)->z) = *&((&v_tpb_4)->z) + _S4669;
                v_rgb_4 = _S4666;
                v_dir_4 = _S4667;
                break;
            }
            float3  * _S4670 = v_coeffs_44 + j_7;
            *_S4670 = *_S4670 + v_rgb_4;
            float3  * _S4671 = v_coeffs_44 + _S4660;
            *_S4671 = *_S4671 + v_tpb_4;
            l_7 = l_7 + int(1);
        }
        float3  _S4672 = (v_dir_4 - make_float3 (dot_0(v_dir_4, dir_10)) * dir_10) * make_float3 (inorm_10);
        DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S4673 = _S4483;
        DiffPair_vectorx3Cfloatx2C3x3E_0 _S4674 = _S4484;
        s_bwd_prop_mul_0(&_S4673, &_S4674, _S4672);
        Matrix<float, 3, 3>  _S4675 = transpose_0(_S4673.differential_0);
        *v_mean_44 = *v_mean_44 + _S4672;
        *v_R_44 = *v_R_44 + _S4675;
        *v_t_44 = *v_t_44 + _S4674.differential_0;
        break;
    }
    return;
}

inline __device__ void row_to_color_q16_vjp_atomic(int degree_9, int lobes_8, int sb_base_8, float3  mean_68, Matrix<float, 3, 3>  R_68, float3  t_68, float3  coeff_dc_73, ushort * packed_41, float2  * bounds_41, longlong base_41, longlong bounds_stride_41, longlong pair_pitch_41, float3  v_colors_46, float3  * v_coeff_dc_45, float3  * v_coeffs_45, float3  * v_mean_45, Matrix<float, 3, 3>  * v_R_45, float3  * v_t_45)
{
    bool _S4676;
    float3  _S4677;
    bool _S4678;
    float3  _S4679;
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S4680;
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S4681;
    ColorRowQ16_0 row_8 = ColorRowQ16_x24init_0(packed_41, bounds_41, base_41, bounds_stride_41, pair_pitch_41);
    for(;;)
    {
        for(;;)
        {
            float3  v_viewdir_34;
            Matrix<float, 3, 3>  _S4682 = transpose_0(R_68);
            float3  _S4683 = mean_68 + mul_0(_S4682, t_68);
            _S4677 = _S4683;
            for(;;)
            {
                float3  colors_122 = make_float3 (0.282094806432724f) * coeff_dc_73;
                bool _S4684 = degree_9 <= int(0);
                _S4678 = _S4684;
                if(_S4684)
                {
                    v_viewdir_34 = colors_122;
                    break;
                }
                float _S4685 = _S4683.x;
                float _S4686 = _S4683.y;
                float _S4687 = _S4683.z;
                float inv_norm_60 = (F32_rsqrt((_S4685 * _S4685 + _S4686 * _S4686 + _S4687 * _S4687)));
                float x_70 = _S4685 * inv_norm_60;
                float y_63 = _S4686 * inv_norm_60;
                float z_64 = _S4687 * inv_norm_60;
                float _S4688 = - y_63;
                float3  _S4689 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(0), bounds_stride_41, pair_pitch_41);
                float3  _S4690 = make_float3 (_S4688) * _S4689;
                float3  _S4691 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(1), bounds_stride_41, pair_pitch_41);
                float3  _S4692 = _S4690 + make_float3 (z_64) * _S4691;
                float3  _S4693 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(2), bounds_stride_41, pair_pitch_41);
                float3  colors_123 = colors_122 + make_float3 (0.48860251903533936f) * (_S4692 - make_float3 (x_70) * _S4693);
                if(degree_9 <= int(1))
                {
                    v_viewdir_34 = colors_123;
                    break;
                }
                float z2_40 = z_64 * z_64;
                float fTmp0B_53 = -1.09254848957061768f * z_64;
                float fC1_40 = x_70 * x_70 - y_63 * y_63;
                float fS1_40 = 2.0f * x_70 * y_63;
                float pSH6_49 = 0.94617468118667603f * z2_40 - 0.31539157032966614f;
                float pSH7_43 = fTmp0B_53 * x_70;
                float pSH5_43 = fTmp0B_53 * y_63;
                float pSH8_43 = 0.54627424478530884f * fC1_40;
                float pSH4_43 = 0.54627424478530884f * fS1_40;
                float3  _S4694 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(3), bounds_stride_41, pair_pitch_41);
                float3  _S4695 = make_float3 (pSH4_43) * _S4694;
                float3  _S4696 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(4), bounds_stride_41, pair_pitch_41);
                float3  _S4697 = _S4695 + make_float3 (pSH5_43) * _S4696;
                float3  _S4698 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(5), bounds_stride_41, pair_pitch_41);
                float3  _S4699 = _S4697 + make_float3 (pSH6_49) * _S4698;
                float3  _S4700 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(6), bounds_stride_41, pair_pitch_41);
                float3  _S4701 = _S4699 + make_float3 (pSH7_43) * _S4700;
                float3  _S4702 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(7), bounds_stride_41, pair_pitch_41);
                float3  colors_124 = colors_123 + (_S4701 + make_float3 (pSH8_43) * _S4702);
                if(degree_9 <= int(2))
                {
                    v_viewdir_34 = colors_124;
                    break;
                }
                float fTmp0C_40 = -2.28522896766662598f * z2_40 + 0.4570457935333252f;
                float fTmp1B_40 = 1.44530570507049561f * z_64;
                float fC2_27 = x_70 * fC1_40 - y_63 * fS1_40;
                float fS2_27 = x_70 * fS1_40 + y_63 * fC1_40;
                float pSH12_38 = z_64 * (1.86588168144226074f * z2_40 - 1.11952900886535645f);
                float pSH13_32 = fTmp0C_40 * x_70;
                float pSH11_32 = fTmp0C_40 * y_63;
                float pSH14_32 = fTmp1B_40 * fC1_40;
                float pSH10_32 = fTmp1B_40 * fS1_40;
                float pSH15_32 = -0.59004360437393188f * fC2_27;
                float pSH9_32 = -0.59004360437393188f * fS2_27;
                float3  _S4703 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(8), bounds_stride_41, pair_pitch_41);
                float3  _S4704 = make_float3 (pSH9_32) * _S4703;
                float3  _S4705 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(9), bounds_stride_41, pair_pitch_41);
                float3  _S4706 = _S4704 + make_float3 (pSH10_32) * _S4705;
                float3  _S4707 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(10), bounds_stride_41, pair_pitch_41);
                float3  _S4708 = _S4706 + make_float3 (pSH11_32) * _S4707;
                float3  _S4709 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(11), bounds_stride_41, pair_pitch_41);
                float3  _S4710 = _S4708 + make_float3 (pSH12_38) * _S4709;
                float3  _S4711 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(12), bounds_stride_41, pair_pitch_41);
                float3  _S4712 = _S4710 + make_float3 (pSH13_32) * _S4711;
                float3  _S4713 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(13), bounds_stride_41, pair_pitch_41);
                float3  _S4714 = _S4712 + make_float3 (pSH14_32) * _S4713;
                float3  _S4715 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(14), bounds_stride_41, pair_pitch_41);
                float3  colors_125 = colors_124 + (_S4714 + make_float3 (pSH15_32) * _S4715);
                if(degree_9 <= int(3))
                {
                    v_viewdir_34 = colors_125;
                    break;
                }
                float fTmp0D_27 = z_64 * (-4.68332576751708984f * z2_40 + 2.00713968276977539f);
                float fTmp1C_27 = 3.31161141395568848f * z2_40 - 0.47308734059333801f;
                float fTmp2B_27 = -1.77013075351715088f * z_64;
                float pSH20_27 = 1.9843134880065918f * z_64 * pSH12_38 - 1.00623059272766113f * pSH6_49;
                float pSH21_21 = fTmp0D_27 * x_70;
                float pSH19_21 = fTmp0D_27 * y_63;
                float pSH22_21 = fTmp1C_27 * fC1_40;
                float pSH18_21 = fTmp1C_27 * fS1_40;
                float pSH23_21 = fTmp2B_27 * fC2_27;
                float pSH17_21 = fTmp2B_27 * fS2_27;
                float pSH24_21 = 0.62583571672439575f * (x_70 * fC2_27 - y_63 * fS2_27);
                float pSH16_21 = 0.62583571672439575f * (x_70 * fS2_27 + y_63 * fC2_27);
                float3  _S4716 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(15), bounds_stride_41, pair_pitch_41);
                float3  _S4717 = make_float3 (pSH16_21) * _S4716;
                float3  _S4718 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(16), bounds_stride_41, pair_pitch_41);
                float3  _S4719 = _S4717 + make_float3 (pSH17_21) * _S4718;
                float3  _S4720 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(17), bounds_stride_41, pair_pitch_41);
                float3  _S4721 = _S4719 + make_float3 (pSH18_21) * _S4720;
                float3  _S4722 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(18), bounds_stride_41, pair_pitch_41);
                float3  _S4723 = _S4721 + make_float3 (pSH19_21) * _S4722;
                float3  _S4724 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(19), bounds_stride_41, pair_pitch_41);
                float3  _S4725 = _S4723 + make_float3 (pSH20_27) * _S4724;
                float3  _S4726 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(20), bounds_stride_41, pair_pitch_41);
                float3  _S4727 = _S4725 + make_float3 (pSH21_21) * _S4726;
                float3  _S4728 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(21), bounds_stride_41, pair_pitch_41);
                float3  _S4729 = _S4727 + make_float3 (pSH22_21) * _S4728;
                float3  _S4730 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(22), bounds_stride_41, pair_pitch_41);
                float3  _S4731 = _S4729 + make_float3 (pSH23_21) * _S4730;
                float3  _S4732 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(23), bounds_stride_41, pair_pitch_41);
                v_viewdir_34 = colors_125 + (_S4731 + make_float3 (pSH24_21) * _S4732);
                break;
            }
            float3  _S4733 = v_colors_46 * make_float3 (float((v_viewdir_34.x) >= -0.5f), float((v_viewdir_34.y) >= -0.5f), float((v_viewdir_34.z) >= -0.5f));
            float3  v_viewdir_35 = make_float3 (0.0f);
            _S4679 = v_viewdir_35;
            for(;;)
            {
                *v_coeff_dc_45 = *v_coeff_dc_45 + make_float3 (0.282094806432724f) * _S4733;
                if(_S4678)
                {
                    v_viewdir_34 = v_viewdir_35;
                    break;
                }
                float _S4734 = _S4683.x;
                float _S4735 = _S4683.y;
                float _S4736 = _S4683.z;
                float inorm_11 = (F32_rsqrt((_S4734 * _S4734 + _S4735 * _S4735 + _S4736 * _S4736)));
                float x_71 = _S4734 * inorm_11;
                float y_64 = _S4735 * inorm_11;
                float z_65 = _S4736 * inorm_11;
                float3  temp_348 = make_float3 (-0.48860251903533936f * y_64) * _S4733;
                float _S4737 = dot_0(temp_348, temp_348);
                if((F32_isfinite((_S4737))))
                {
                    _S4676 = _S4737 != 0.0f;
                }
                else
                {
                    _S4676 = false;
                }
                if(_S4676)
                {
                    float3  * _S4738 = v_coeffs_45 + int(0);
                    float _S4739 = atomicAdd(&(_S4738->x), temp_348.x);
                    float _S4740 = atomicAdd(&(_S4738->y), temp_348.y);
                    float _S4741 = atomicAdd(&(_S4738->z), temp_348.z);
                }
                float3  temp_349 = make_float3 (0.48860251903533936f * z_65) * _S4733;
                float _S4742 = dot_0(temp_349, temp_349);
                if((F32_isfinite((_S4742))))
                {
                    _S4676 = _S4742 != 0.0f;
                }
                else
                {
                    _S4676 = false;
                }
                if(_S4676)
                {
                    float3  * _S4743 = v_coeffs_45 + int(1);
                    float _S4744 = atomicAdd(&(_S4743->x), temp_349.x);
                    float _S4745 = atomicAdd(&(_S4743->y), temp_349.y);
                    float _S4746 = atomicAdd(&(_S4743->z), temp_349.z);
                }
                float3  temp_350 = make_float3 (-0.48860251903533936f * x_71) * _S4733;
                float _S4747 = dot_0(temp_350, temp_350);
                if((F32_isfinite((_S4747))))
                {
                    _S4676 = _S4747 != 0.0f;
                }
                else
                {
                    _S4676 = false;
                }
                if(_S4676)
                {
                    float3  * _S4748 = v_coeffs_45 + int(2);
                    float _S4749 = atomicAdd(&(_S4748->x), temp_350.x);
                    float _S4750 = atomicAdd(&(_S4748->y), temp_350.y);
                    float _S4751 = atomicAdd(&(_S4748->z), temp_350.z);
                }
                float3  _S4752 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(2), bounds_stride_41, pair_pitch_41);
                float _S4753 = -0.48860251903533936f * dot_0(_S4752, _S4733);
                float3  _S4754 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(0), bounds_stride_41, pair_pitch_41);
                float _S4755 = -0.48860251903533936f * dot_0(_S4754, _S4733);
                float3  _S4756 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(1), bounds_stride_41, pair_pitch_41);
                float _S4757 = 0.48860251903533936f * dot_0(_S4756, _S4733);
                if(degree_9 <= int(1))
                {
                    float3  dir_n_52 = make_float3 (x_71, y_64, z_65);
                    float3  v_dir_n_68 = make_float3 (_S4753, _S4755, _S4757);
                    v_viewdir_34 = (v_dir_n_68 - make_float3 (dot_0(v_dir_n_68, dir_n_52)) * dir_n_52) * make_float3 (inorm_11);
                    break;
                }
                float z2_41 = z_65 * z_65;
                float fTmp0B_54 = -1.09254848957061768f * z_65;
                float fC1_41 = x_71 * x_71 - y_64 * y_64;
                float _S4758 = 2.0f * x_71;
                float fS1_41 = _S4758 * y_64;
                float pSH6_50 = 0.94617468118667603f * z2_41 - 0.31539157032966614f;
                float pSH7_44 = fTmp0B_54 * x_71;
                float pSH5_44 = fTmp0B_54 * y_64;
                float pSH8_44 = 0.54627424478530884f * fC1_41;
                float pSH4_44 = 0.54627424478530884f * fS1_41;
                float3  temp_351 = make_float3 (pSH4_44) * _S4733;
                float _S4759 = dot_0(temp_351, temp_351);
                if((F32_isfinite((_S4759))))
                {
                    _S4676 = _S4759 != 0.0f;
                }
                else
                {
                    _S4676 = false;
                }
                if(_S4676)
                {
                    float3  * _S4760 = v_coeffs_45 + int(3);
                    float _S4761 = atomicAdd(&(_S4760->x), temp_351.x);
                    float _S4762 = atomicAdd(&(_S4760->y), temp_351.y);
                    float _S4763 = atomicAdd(&(_S4760->z), temp_351.z);
                }
                float3  temp_352 = make_float3 (pSH5_44) * _S4733;
                float _S4764 = dot_0(temp_352, temp_352);
                if((F32_isfinite((_S4764))))
                {
                    _S4676 = _S4764 != 0.0f;
                }
                else
                {
                    _S4676 = false;
                }
                if(_S4676)
                {
                    float3  * _S4765 = v_coeffs_45 + int(4);
                    float _S4766 = atomicAdd(&(_S4765->x), temp_352.x);
                    float _S4767 = atomicAdd(&(_S4765->y), temp_352.y);
                    float _S4768 = atomicAdd(&(_S4765->z), temp_352.z);
                }
                float3  temp_353 = make_float3 (pSH6_50) * _S4733;
                float _S4769 = dot_0(temp_353, temp_353);
                if((F32_isfinite((_S4769))))
                {
                    _S4676 = _S4769 != 0.0f;
                }
                else
                {
                    _S4676 = false;
                }
                if(_S4676)
                {
                    float3  * _S4770 = v_coeffs_45 + int(5);
                    float _S4771 = atomicAdd(&(_S4770->x), temp_353.x);
                    float _S4772 = atomicAdd(&(_S4770->y), temp_353.y);
                    float _S4773 = atomicAdd(&(_S4770->z), temp_353.z);
                }
                float3  temp_354 = make_float3 (pSH7_44) * _S4733;
                float _S4774 = dot_0(temp_354, temp_354);
                if((F32_isfinite((_S4774))))
                {
                    _S4676 = _S4774 != 0.0f;
                }
                else
                {
                    _S4676 = false;
                }
                if(_S4676)
                {
                    float3  * _S4775 = v_coeffs_45 + int(6);
                    float _S4776 = atomicAdd(&(_S4775->x), temp_354.x);
                    float _S4777 = atomicAdd(&(_S4775->y), temp_354.y);
                    float _S4778 = atomicAdd(&(_S4775->z), temp_354.z);
                }
                float3  temp_355 = make_float3 (pSH8_44) * _S4733;
                float _S4779 = dot_0(temp_355, temp_355);
                if((F32_isfinite((_S4779))))
                {
                    _S4676 = _S4779 != 0.0f;
                }
                else
                {
                    _S4676 = false;
                }
                if(_S4676)
                {
                    float3  * _S4780 = v_coeffs_45 + int(7);
                    float _S4781 = atomicAdd(&(_S4780->x), temp_355.x);
                    float _S4782 = atomicAdd(&(_S4780->y), temp_355.y);
                    float _S4783 = atomicAdd(&(_S4780->z), temp_355.z);
                }
                float fC1_y_21 = -2.0f * y_64;
                float fS1_x_21 = 2.0f * y_64;
                float pSH6_z_25 = 1.89234936237335205f * z_65;
                float pSH7_z_21 = -1.09254848957061768f * x_71;
                float pSH5_z_21 = -1.09254848957061768f * y_64;
                float pSH8_x_29 = 0.54627424478530884f * _S4758;
                float pSH8_y_21 = 0.54627424478530884f * fC1_y_21;
                float pSH4_x_21 = 0.54627424478530884f * fS1_x_21;
                float3  _S4784 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(3), bounds_stride_41, pair_pitch_41);
                float3  _S4785 = make_float3 (pSH4_x_21) * _S4784;
                float3  _S4786 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(7), bounds_stride_41, pair_pitch_41);
                float3  _S4787 = _S4785 + make_float3 (pSH8_x_29) * _S4786;
                float3  _S4788 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(6), bounds_stride_41, pair_pitch_41);
                float v_x_61 = _S4753 + dot_0(_S4733, _S4787 + make_float3 (fTmp0B_54) * _S4788);
                float3  _S4789 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(3), bounds_stride_41, pair_pitch_41);
                float3  _S4790 = make_float3 (pSH8_x_29) * _S4789;
                float3  _S4791 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(7), bounds_stride_41, pair_pitch_41);
                float3  _S4792 = _S4790 + make_float3 (pSH8_y_21) * _S4791;
                float3  _S4793 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(4), bounds_stride_41, pair_pitch_41);
                float v_y_61 = _S4755 + dot_0(_S4733, _S4792 + make_float3 (fTmp0B_54) * _S4793);
                float3  _S4794 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(5), bounds_stride_41, pair_pitch_41);
                float3  _S4795 = make_float3 (pSH6_z_25) * _S4794;
                float3  _S4796 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(6), bounds_stride_41, pair_pitch_41);
                float3  _S4797 = _S4795 + make_float3 (pSH7_z_21) * _S4796;
                float3  _S4798 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(4), bounds_stride_41, pair_pitch_41);
                float v_z_46 = _S4757 + dot_0(_S4733, _S4797 + make_float3 (pSH5_z_21) * _S4798);
                if(degree_9 <= int(2))
                {
                    float3  dir_n_53 = make_float3 (x_71, y_64, z_65);
                    float3  v_dir_n_69 = make_float3 (v_x_61, v_y_61, v_z_46);
                    v_viewdir_34 = (v_dir_n_69 - make_float3 (dot_0(v_dir_n_69, dir_n_53)) * dir_n_53) * make_float3 (inorm_11);
                    break;
                }
                float fTmp0C_41 = -2.28522896766662598f * z2_41 + 0.4570457935333252f;
                float fTmp1B_41 = 1.44530570507049561f * z_65;
                float fC2_28 = x_71 * fC1_41 - y_64 * fS1_41;
                float fS2_28 = x_71 * fS1_41 + y_64 * fC1_41;
                float pSH12_39 = z_65 * (1.86588168144226074f * z2_41 - 1.11952900886535645f);
                float pSH13_33 = fTmp0C_41 * x_71;
                float pSH11_33 = fTmp0C_41 * y_64;
                float pSH14_33 = fTmp1B_41 * fC1_41;
                float pSH10_33 = fTmp1B_41 * fS1_41;
                float pSH15_33 = -0.59004360437393188f * fC2_28;
                float pSH9_33 = -0.59004360437393188f * fS2_28;
                float3  temp_356 = make_float3 (pSH9_33) * _S4733;
                float _S4799 = dot_0(temp_356, temp_356);
                if((F32_isfinite((_S4799))))
                {
                    _S4676 = _S4799 != 0.0f;
                }
                else
                {
                    _S4676 = false;
                }
                if(_S4676)
                {
                    float3  * _S4800 = v_coeffs_45 + int(8);
                    float _S4801 = atomicAdd(&(_S4800->x), temp_356.x);
                    float _S4802 = atomicAdd(&(_S4800->y), temp_356.y);
                    float _S4803 = atomicAdd(&(_S4800->z), temp_356.z);
                }
                float3  temp_357 = make_float3 (pSH10_33) * _S4733;
                float _S4804 = dot_0(temp_357, temp_357);
                if((F32_isfinite((_S4804))))
                {
                    _S4676 = _S4804 != 0.0f;
                }
                else
                {
                    _S4676 = false;
                }
                if(_S4676)
                {
                    float3  * _S4805 = v_coeffs_45 + int(9);
                    float _S4806 = atomicAdd(&(_S4805->x), temp_357.x);
                    float _S4807 = atomicAdd(&(_S4805->y), temp_357.y);
                    float _S4808 = atomicAdd(&(_S4805->z), temp_357.z);
                }
                float3  temp_358 = make_float3 (pSH11_33) * _S4733;
                float _S4809 = dot_0(temp_358, temp_358);
                if((F32_isfinite((_S4809))))
                {
                    _S4676 = _S4809 != 0.0f;
                }
                else
                {
                    _S4676 = false;
                }
                if(_S4676)
                {
                    float3  * _S4810 = v_coeffs_45 + int(10);
                    float _S4811 = atomicAdd(&(_S4810->x), temp_358.x);
                    float _S4812 = atomicAdd(&(_S4810->y), temp_358.y);
                    float _S4813 = atomicAdd(&(_S4810->z), temp_358.z);
                }
                float3  temp_359 = make_float3 (pSH12_39) * _S4733;
                float _S4814 = dot_0(temp_359, temp_359);
                if((F32_isfinite((_S4814))))
                {
                    _S4676 = _S4814 != 0.0f;
                }
                else
                {
                    _S4676 = false;
                }
                if(_S4676)
                {
                    float3  * _S4815 = v_coeffs_45 + int(11);
                    float _S4816 = atomicAdd(&(_S4815->x), temp_359.x);
                    float _S4817 = atomicAdd(&(_S4815->y), temp_359.y);
                    float _S4818 = atomicAdd(&(_S4815->z), temp_359.z);
                }
                float3  temp_360 = make_float3 (pSH13_33) * _S4733;
                float _S4819 = dot_0(temp_360, temp_360);
                if((F32_isfinite((_S4819))))
                {
                    _S4676 = _S4819 != 0.0f;
                }
                else
                {
                    _S4676 = false;
                }
                if(_S4676)
                {
                    float3  * _S4820 = v_coeffs_45 + int(12);
                    float _S4821 = atomicAdd(&(_S4820->x), temp_360.x);
                    float _S4822 = atomicAdd(&(_S4820->y), temp_360.y);
                    float _S4823 = atomicAdd(&(_S4820->z), temp_360.z);
                }
                float3  temp_361 = make_float3 (pSH14_33) * _S4733;
                float _S4824 = dot_0(temp_361, temp_361);
                if((F32_isfinite((_S4824))))
                {
                    _S4676 = _S4824 != 0.0f;
                }
                else
                {
                    _S4676 = false;
                }
                if(_S4676)
                {
                    float3  * _S4825 = v_coeffs_45 + int(13);
                    float _S4826 = atomicAdd(&(_S4825->x), temp_361.x);
                    float _S4827 = atomicAdd(&(_S4825->y), temp_361.y);
                    float _S4828 = atomicAdd(&(_S4825->z), temp_361.z);
                }
                float3  temp_362 = make_float3 (pSH15_33) * _S4733;
                float _S4829 = dot_0(temp_362, temp_362);
                if((F32_isfinite((_S4829))))
                {
                    _S4676 = _S4829 != 0.0f;
                }
                else
                {
                    _S4676 = false;
                }
                if(_S4676)
                {
                    float3  * _S4830 = v_coeffs_45 + int(14);
                    float _S4831 = atomicAdd(&(_S4830->x), temp_362.x);
                    float _S4832 = atomicAdd(&(_S4830->y), temp_362.y);
                    float _S4833 = atomicAdd(&(_S4830->z), temp_362.z);
                }
                float fTmp0C_z_21 = -4.57045793533325195f * z_65;
                float _S4834 = x_71 * _S4758;
                float fC2_x_13 = fC1_41 + _S4834 - y_64 * fS1_x_21;
                float _S4835 = y_64 * _S4758;
                float fC2_y_13 = x_71 * fC1_y_21 - fS1_41 - _S4835;
                float fS2_x_13 = fS1_41 + x_71 * fS1_x_21 + _S4835;
                float fS2_y_13 = _S4834 + fC1_41 + y_64 * fC1_y_21;
                float pSH12_z_19 = 5.59764480590820312f * z2_41 - 1.11952900886535645f;
                float pSH13_z_15 = fTmp0C_z_21 * x_71;
                float pSH11_z_15 = fTmp0C_z_21 * y_64;
                float pSH14_x_21 = fTmp1B_41 * _S4758;
                float pSH14_y_15 = fTmp1B_41 * fC1_y_21;
                float pSH14_z_15 = 1.44530570507049561f * fC1_41;
                float pSH10_x_15 = fTmp1B_41 * fS1_x_21;
                float pSH10_z_15 = 1.44530570507049561f * fS1_41;
                float pSH15_x_15 = -0.59004360437393188f * fC2_x_13;
                float pSH15_y_15 = -0.59004360437393188f * fC2_y_13;
                float pSH9_x_15 = -0.59004360437393188f * fS2_x_13;
                float pSH9_y_15 = -0.59004360437393188f * fS2_y_13;
                float3  _S4836 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(8), bounds_stride_41, pair_pitch_41);
                float3  _S4837 = make_float3 (pSH9_x_15) * _S4836;
                float3  _S4838 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(14), bounds_stride_41, pair_pitch_41);
                float3  _S4839 = _S4837 + make_float3 (pSH15_x_15) * _S4838;
                float3  _S4840 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(9), bounds_stride_41, pair_pitch_41);
                float3  _S4841 = _S4839 + make_float3 (pSH10_x_15) * _S4840;
                float3  _S4842 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(13), bounds_stride_41, pair_pitch_41);
                float3  _S4843 = _S4841 + make_float3 (pSH14_x_21) * _S4842;
                float3  _S4844 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(12), bounds_stride_41, pair_pitch_41);
                float v_x_62 = v_x_61 + dot_0(_S4733, _S4843 + make_float3 (fTmp0C_41) * _S4844);
                float3  _S4845 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(8), bounds_stride_41, pair_pitch_41);
                float3  _S4846 = make_float3 (pSH9_y_15) * _S4845;
                float3  _S4847 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(14), bounds_stride_41, pair_pitch_41);
                float3  _S4848 = _S4846 + make_float3 (pSH15_y_15) * _S4847;
                float3  _S4849 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(9), bounds_stride_41, pair_pitch_41);
                float3  _S4850 = _S4848 + make_float3 (pSH14_x_21) * _S4849;
                float3  _S4851 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(13), bounds_stride_41, pair_pitch_41);
                float3  _S4852 = _S4850 + make_float3 (pSH14_y_15) * _S4851;
                float3  _S4853 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(10), bounds_stride_41, pair_pitch_41);
                float v_y_62 = v_y_61 + dot_0(_S4733, _S4852 + make_float3 (fTmp0C_41) * _S4853);
                float3  _S4854 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(11), bounds_stride_41, pair_pitch_41);
                float3  _S4855 = make_float3 (pSH12_z_19) * _S4854;
                float3  _S4856 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(12), bounds_stride_41, pair_pitch_41);
                float3  _S4857 = _S4855 + make_float3 (pSH13_z_15) * _S4856;
                float3  _S4858 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(10), bounds_stride_41, pair_pitch_41);
                float3  _S4859 = _S4857 + make_float3 (pSH11_z_15) * _S4858;
                float3  _S4860 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(13), bounds_stride_41, pair_pitch_41);
                float3  _S4861 = _S4859 + make_float3 (pSH14_z_15) * _S4860;
                float3  _S4862 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(9), bounds_stride_41, pair_pitch_41);
                float v_z_47 = v_z_46 + dot_0(_S4733, _S4861 + make_float3 (pSH10_z_15) * _S4862);
                if(degree_9 <= int(3))
                {
                    float3  dir_n_54 = make_float3 (x_71, y_64, z_65);
                    float3  v_dir_n_70 = make_float3 (v_x_62, v_y_62, v_z_47);
                    v_viewdir_34 = (v_dir_n_70 - make_float3 (dot_0(v_dir_n_70, dir_n_54)) * dir_n_54) * make_float3 (inorm_11);
                    break;
                }
                float fTmp0D_28 = z_65 * (-4.68332576751708984f * z2_41 + 2.00713968276977539f);
                float fTmp1C_28 = 3.31161141395568848f * z2_41 - 0.47308734059333801f;
                float fTmp2B_28 = -1.77013075351715088f * z_65;
                float pSH20_28 = 1.9843134880065918f * z_65 * pSH12_39 + -1.00623059272766113f * pSH6_50;
                float pSH21_22 = fTmp0D_28 * x_71;
                float pSH19_22 = fTmp0D_28 * y_64;
                float pSH22_22 = fTmp1C_28 * fC1_41;
                float pSH18_22 = fTmp1C_28 * fS1_41;
                float pSH23_22 = fTmp2B_28 * fC2_28;
                float pSH17_22 = fTmp2B_28 * fS2_28;
                float pSH24_22 = 0.62583571672439575f * (x_71 * fC2_28 - y_64 * fS2_28);
                float pSH16_22 = 0.62583571672439575f * (x_71 * fS2_28 + y_64 * fC2_28);
                float3  temp_363 = make_float3 (pSH16_22) * _S4733;
                float _S4863 = dot_0(temp_363, temp_363);
                if((F32_isfinite((_S4863))))
                {
                    _S4676 = _S4863 != 0.0f;
                }
                else
                {
                    _S4676 = false;
                }
                if(_S4676)
                {
                    float3  * _S4864 = v_coeffs_45 + int(15);
                    float _S4865 = atomicAdd(&(_S4864->x), temp_363.x);
                    float _S4866 = atomicAdd(&(_S4864->y), temp_363.y);
                    float _S4867 = atomicAdd(&(_S4864->z), temp_363.z);
                }
                float3  temp_364 = make_float3 (pSH17_22) * _S4733;
                float _S4868 = dot_0(temp_364, temp_364);
                if((F32_isfinite((_S4868))))
                {
                    _S4676 = _S4868 != 0.0f;
                }
                else
                {
                    _S4676 = false;
                }
                if(_S4676)
                {
                    float3  * _S4869 = v_coeffs_45 + int(16);
                    float _S4870 = atomicAdd(&(_S4869->x), temp_364.x);
                    float _S4871 = atomicAdd(&(_S4869->y), temp_364.y);
                    float _S4872 = atomicAdd(&(_S4869->z), temp_364.z);
                }
                float3  temp_365 = make_float3 (pSH18_22) * _S4733;
                float _S4873 = dot_0(temp_365, temp_365);
                if((F32_isfinite((_S4873))))
                {
                    _S4676 = _S4873 != 0.0f;
                }
                else
                {
                    _S4676 = false;
                }
                if(_S4676)
                {
                    float3  * _S4874 = v_coeffs_45 + int(17);
                    float _S4875 = atomicAdd(&(_S4874->x), temp_365.x);
                    float _S4876 = atomicAdd(&(_S4874->y), temp_365.y);
                    float _S4877 = atomicAdd(&(_S4874->z), temp_365.z);
                }
                float3  temp_366 = make_float3 (pSH19_22) * _S4733;
                float _S4878 = dot_0(temp_366, temp_366);
                if((F32_isfinite((_S4878))))
                {
                    _S4676 = _S4878 != 0.0f;
                }
                else
                {
                    _S4676 = false;
                }
                if(_S4676)
                {
                    float3  * _S4879 = v_coeffs_45 + int(18);
                    float _S4880 = atomicAdd(&(_S4879->x), temp_366.x);
                    float _S4881 = atomicAdd(&(_S4879->y), temp_366.y);
                    float _S4882 = atomicAdd(&(_S4879->z), temp_366.z);
                }
                float3  temp_367 = make_float3 (pSH20_28) * _S4733;
                float _S4883 = dot_0(temp_367, temp_367);
                if((F32_isfinite((_S4883))))
                {
                    _S4676 = _S4883 != 0.0f;
                }
                else
                {
                    _S4676 = false;
                }
                if(_S4676)
                {
                    float3  * _S4884 = v_coeffs_45 + int(19);
                    float _S4885 = atomicAdd(&(_S4884->x), temp_367.x);
                    float _S4886 = atomicAdd(&(_S4884->y), temp_367.y);
                    float _S4887 = atomicAdd(&(_S4884->z), temp_367.z);
                }
                float3  temp_368 = make_float3 (pSH21_22) * _S4733;
                float _S4888 = dot_0(temp_368, temp_368);
                if((F32_isfinite((_S4888))))
                {
                    _S4676 = _S4888 != 0.0f;
                }
                else
                {
                    _S4676 = false;
                }
                if(_S4676)
                {
                    float3  * _S4889 = v_coeffs_45 + int(20);
                    float _S4890 = atomicAdd(&(_S4889->x), temp_368.x);
                    float _S4891 = atomicAdd(&(_S4889->y), temp_368.y);
                    float _S4892 = atomicAdd(&(_S4889->z), temp_368.z);
                }
                float3  temp_369 = make_float3 (pSH22_22) * _S4733;
                float _S4893 = dot_0(temp_369, temp_369);
                if((F32_isfinite((_S4893))))
                {
                    _S4676 = _S4893 != 0.0f;
                }
                else
                {
                    _S4676 = false;
                }
                if(_S4676)
                {
                    float3  * _S4894 = v_coeffs_45 + int(21);
                    float _S4895 = atomicAdd(&(_S4894->x), temp_369.x);
                    float _S4896 = atomicAdd(&(_S4894->y), temp_369.y);
                    float _S4897 = atomicAdd(&(_S4894->z), temp_369.z);
                }
                float3  temp_370 = make_float3 (pSH23_22) * _S4733;
                float _S4898 = dot_0(temp_370, temp_370);
                if((F32_isfinite((_S4898))))
                {
                    _S4676 = _S4898 != 0.0f;
                }
                else
                {
                    _S4676 = false;
                }
                if(_S4676)
                {
                    float3  * _S4899 = v_coeffs_45 + int(22);
                    float _S4900 = atomicAdd(&(_S4899->x), temp_370.x);
                    float _S4901 = atomicAdd(&(_S4899->y), temp_370.y);
                    float _S4902 = atomicAdd(&(_S4899->z), temp_370.z);
                }
                float3  temp_371 = make_float3 (pSH24_22) * _S4733;
                float _S4903 = dot_0(temp_371, temp_371);
                if((F32_isfinite((_S4903))))
                {
                    _S4676 = _S4903 != 0.0f;
                }
                else
                {
                    _S4676 = false;
                }
                if(_S4676)
                {
                    float3  * _S4904 = v_coeffs_45 + int(23);
                    float _S4905 = atomicAdd(&(_S4904->x), temp_371.x);
                    float _S4906 = atomicAdd(&(_S4904->y), temp_371.y);
                    float _S4907 = atomicAdd(&(_S4904->z), temp_371.z);
                }
                float fTmp0D_z_13 = -14.04997730255126953f * z2_41 + 2.00713968276977539f;
                float fTmp1C_z_13 = 6.62322282791137695f * z_65;
                float pSH20_z_9 = 1.9843134880065918f * (pSH12_39 + z_65 * pSH12_z_19) + -1.00623059272766113f * pSH6_z_25;
                float pSH21_z_9 = fTmp0D_z_13 * x_71;
                float pSH19_z_9 = fTmp0D_z_13 * y_64;
                float pSH22_x_13 = fTmp1C_28 * _S4758;
                float pSH22_y_9 = fTmp1C_28 * fC1_y_21;
                float pSH22_z_9 = fTmp1C_z_13 * fC1_41;
                float pSH18_x_9 = fTmp1C_28 * fS1_x_21;
                float pSH18_z_9 = fTmp1C_z_13 * fS1_41;
                float pSH23_x_9 = fTmp2B_28 * fC2_x_13;
                float pSH23_y_9 = fTmp2B_28 * fC2_y_13;
                float pSH23_z_9 = -1.77013075351715088f * fC2_28;
                float pSH17_x_9 = fTmp2B_28 * fS2_x_13;
                float pSH17_y_9 = fTmp2B_28 * fS2_y_13;
                float pSH17_z_9 = -1.77013075351715088f * fS2_28;
                float pSH24_x_9 = 0.62583571672439575f * (fC2_28 + x_71 * fC2_x_13 - y_64 * fS2_x_13);
                float pSH24_y_9 = 0.62583571672439575f * (x_71 * fC2_y_13 - fS2_28 - y_64 * fS2_y_13);
                float pSH16_x_9 = 0.62583571672439575f * (fS2_28 + y_64 * fC2_x_13 + x_71 * fS2_x_13);
                float pSH16_y_9 = 0.62583571672439575f * (x_71 * fS2_y_13 + fC2_28 + y_64 * fC2_y_13);
                float3  _S4908 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(15), bounds_stride_41, pair_pitch_41);
                float3  _S4909 = make_float3 (pSH16_x_9) * _S4908;
                float3  _S4910 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(23), bounds_stride_41, pair_pitch_41);
                float3  _S4911 = _S4909 + make_float3 (pSH24_x_9) * _S4910;
                float3  _S4912 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(16), bounds_stride_41, pair_pitch_41);
                float3  _S4913 = _S4911 + make_float3 (pSH17_x_9) * _S4912;
                float3  _S4914 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(22), bounds_stride_41, pair_pitch_41);
                float3  _S4915 = _S4913 + make_float3 (pSH23_x_9) * _S4914;
                float3  _S4916 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(17), bounds_stride_41, pair_pitch_41);
                float3  _S4917 = _S4915 + make_float3 (pSH18_x_9) * _S4916;
                float3  _S4918 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(21), bounds_stride_41, pair_pitch_41);
                float3  _S4919 = _S4917 + make_float3 (pSH22_x_13) * _S4918;
                float3  _S4920 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(20), bounds_stride_41, pair_pitch_41);
                float v_x_63 = v_x_62 + dot_0(_S4733, _S4919 + make_float3 (fTmp0D_28) * _S4920);
                float3  _S4921 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(15), bounds_stride_41, pair_pitch_41);
                float3  _S4922 = make_float3 (pSH16_y_9) * _S4921;
                float3  _S4923 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(23), bounds_stride_41, pair_pitch_41);
                float3  _S4924 = _S4922 + make_float3 (pSH24_y_9) * _S4923;
                float3  _S4925 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(16), bounds_stride_41, pair_pitch_41);
                float3  _S4926 = _S4924 + make_float3 (pSH17_y_9) * _S4925;
                float3  _S4927 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(22), bounds_stride_41, pair_pitch_41);
                float3  _S4928 = _S4926 + make_float3 (pSH23_y_9) * _S4927;
                float3  _S4929 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(17), bounds_stride_41, pair_pitch_41);
                float3  _S4930 = _S4928 + make_float3 (pSH22_x_13) * _S4929;
                float3  _S4931 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(21), bounds_stride_41, pair_pitch_41);
                float3  _S4932 = _S4930 + make_float3 (pSH22_y_9) * _S4931;
                float3  _S4933 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(18), bounds_stride_41, pair_pitch_41);
                float v_y_63 = v_y_62 + dot_0(_S4733, _S4932 + make_float3 (fTmp0D_28) * _S4933);
                float3  _S4934 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(19), bounds_stride_41, pair_pitch_41);
                float3  _S4935 = make_float3 (pSH20_z_9) * _S4934;
                float3  _S4936 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(20), bounds_stride_41, pair_pitch_41);
                float3  _S4937 = _S4935 + make_float3 (pSH21_z_9) * _S4936;
                float3  _S4938 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(18), bounds_stride_41, pair_pitch_41);
                float3  _S4939 = _S4937 + make_float3 (pSH19_z_9) * _S4938;
                float3  _S4940 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(21), bounds_stride_41, pair_pitch_41);
                float3  _S4941 = _S4939 + make_float3 (pSH22_z_9) * _S4940;
                float3  _S4942 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(17), bounds_stride_41, pair_pitch_41);
                float3  _S4943 = _S4941 + make_float3 (pSH18_z_9) * _S4942;
                float3  _S4944 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(22), bounds_stride_41, pair_pitch_41);
                float3  _S4945 = _S4943 + make_float3 (pSH23_z_9) * _S4944;
                float3  _S4946 = _sh_load_q16_0(packed_41, bounds_41, base_41, int(16), bounds_stride_41, pair_pitch_41);
                float3  dir_n_55 = make_float3 (x_71, y_64, z_65);
                float3  v_dir_n_71 = make_float3 (v_x_63, v_y_63, v_z_47 + dot_0(_S4733, _S4945 + make_float3 (pSH17_z_9) * _S4946));
                v_viewdir_34 = (v_dir_n_71 - make_float3 (dot_0(v_dir_n_71, dir_n_55)) * dir_n_55) * make_float3 (inorm_11);
                break;
            }
            Matrix<float, 3, 3>  _S4947 = makeMatrix<float, 3, 3> (0.0f);
            (&_S4680)->primal_0 = _S4682;
            (&_S4680)->differential_0 = _S4947;
            DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S4948;
            (&_S4948)->primal_0 = _S4682;
            (&_S4948)->differential_0 = _S4947;
            float3  _S4949 = make_float3 (0.0f);
            (&_S4681)->primal_0 = t_68;
            (&_S4681)->differential_0 = _S4949;
            DiffPair_vectorx3Cfloatx2C3x3E_0 _S4950;
            (&_S4950)->primal_0 = t_68;
            (&_S4950)->differential_0 = _S4949;
            s_bwd_prop_mul_0(&_S4948, &_S4950, v_viewdir_34);
            Matrix<float, 3, 3>  _S4951 = transpose_0(_S4948.differential_0);
            *v_mean_45 = *v_mean_45 + v_viewdir_34;
            *v_R_45 = *v_R_45 + _S4951;
            *v_t_45 = *v_t_45 + _S4950.differential_0;
            break;
        }
        break;
    }
    for(;;)
    {
        if(lobes_8 <= int(0))
        {
            break;
        }
        float inorm_12 = (F32_rsqrt((dot_0(_S4677, _S4677))));
        float3  dir_11 = _S4677 * make_float3 (inorm_12);
        int l_8 = int(0);
        float3  v_dir_5 = _S4679;
        for(;;)
        {
            if(l_8 < lobes_8)
            {
            }
            else
            {
                break;
            }
            float3  v_rgb_5;
            int j_8 = sb_base_8 + int(2) * l_8;
            float3  v_tpb_5 = _S4679;
            float3  _S4952 = _sh_load_q16_0(row_8.packed_37, row_8.bounds_37, row_8.base_37, j_8, row_8.bounds_stride_37, row_8.pair_pitch_37);
            int _S4953 = j_8 + int(1);
            float3  _S4954 = _sh_load_q16_0(row_8.packed_37, row_8.bounds_37, row_8.base_37, _S4953, row_8.bounds_stride_37, row_8.pair_pitch_37);
            for(;;)
            {
                float _S4955 = _S4954.x;
                float st_8 = (F32_sin((_S4955)));
                float ct_5 = (F32_cos((_S4955)));
                float _S4956 = _S4954.y;
                float sp_5 = (F32_sin((_S4956)));
                float cp_5 = (F32_cos((_S4956)));
                float3  axis_5 = make_float3 (st_8 * cp_5, st_8 * sp_5, ct_5);
                float _S4957 = (F32_min((dot_0(dir_11, axis_5)), (1.0f)));
                if(!(_S4957 > 0.0f))
                {
                    v_rgb_5 = _S4679;
                    break;
                }
                float n_5 = 4.0f * (F32_exp(((F32_min((_S4954.z), (80.0f))))));
                float log_d_5 = (F32_log((_S4957)));
                float nl_5 = n_5 * log_d_5;
                float w_5 = (F32_exp((nl_5)));
                float3  _S4958 = make_float3 (1.0f);
                float3  _S4959 = make_float3 (w_5) * v_colors_46 * (_S4958 / (_S4958 + exp_0(make_float3 (-6.93147182464599609f) * _S4952)));
                float bx_24 = 6.93147182464599609f * _S4952.x;
                float bx_25 = 6.93147182464599609f * _S4952.y;
                float bx_26 = 6.93147182464599609f * _S4952.z;
                float s_5 = dot_0(v_colors_46, make_float3 (((F32_max((bx_24), (0.0f))) + (F32_log((1.0f + (F32_exp((- (F32_abs((bx_24)))))))))) / 6.93147182464599609f, ((F32_max((bx_25), (0.0f))) + (F32_log((1.0f + (F32_exp((- (F32_abs((bx_25)))))))))) / 6.93147182464599609f, ((F32_max((bx_26), (0.0f))) + (F32_log((1.0f + (F32_exp((- (F32_abs((bx_26)))))))))) / 6.93147182464599609f));
                float log_ds_5;
                if(n_5 < 1.0f)
                {
                    log_ds_5 = (F32_max((log_d_5), (-6.90775537490844727f)));
                }
                else
                {
                    log_ds_5 = log_d_5;
                }
                float g_5 = s_5 * n_5 * (F32_exp(((n_5 - 1.0f) * log_ds_5)));
                float3  _S4960 = v_dir_5 + make_float3 (g_5) * axis_5;
                *&((&v_tpb_5)->x) = *&((&v_tpb_5)->x) + g_5 * dot_0(dir_11, make_float3 (ct_5 * cp_5, ct_5 * sp_5, - st_8));
                *&((&v_tpb_5)->y) = *&((&v_tpb_5)->y) + g_5 * (dir_11.y * st_8 * cp_5 - dir_11.x * st_8 * sp_5);
                if(w_5 > 0.0f)
                {
                    _S4676 = nl_5 > -1.00000001504746622e+30f;
                }
                else
                {
                    _S4676 = false;
                }
                float _S4961;
                if(_S4676)
                {
                    _S4961 = s_5 * w_5 * nl_5;
                }
                else
                {
                    _S4961 = 0.0f;
                }
                *&((&v_tpb_5)->z) = *&((&v_tpb_5)->z) + _S4961;
                v_rgb_5 = _S4959;
                v_dir_5 = _S4960;
                break;
            }
            float _S4962 = dot_0(v_rgb_5, v_rgb_5);
            if((F32_isfinite((_S4962))))
            {
                _S4676 = _S4962 != 0.0f;
            }
            else
            {
                _S4676 = false;
            }
            if(_S4676)
            {
                float3  * _S4963 = v_coeffs_45 + j_8;
                float _S4964 = atomicAdd(&(_S4963->x), v_rgb_5.x);
                float _S4965 = atomicAdd(&(_S4963->y), v_rgb_5.y);
                float _S4966 = atomicAdd(&(_S4963->z), v_rgb_5.z);
            }
            float3  _S4967 = v_tpb_5;
            float _S4968 = dot_0(v_tpb_5, v_tpb_5);
            bool _S4969;
            if((F32_isfinite((_S4968))))
            {
                _S4969 = _S4968 != 0.0f;
            }
            else
            {
                _S4969 = false;
            }
            if(_S4969)
            {
                float3  * _S4970 = v_coeffs_45 + _S4953;
                float _S4971 = atomicAdd(&(_S4970->x), _S4967.x);
                float _S4972 = atomicAdd(&(_S4970->y), _S4967.y);
                float _S4973 = atomicAdd(&(_S4970->z), _S4967.z);
            }
            l_8 = l_8 + int(1);
        }
        float3  _S4974 = (v_dir_5 - make_float3 (dot_0(v_dir_5, dir_11)) * dir_11) * make_float3 (inorm_12);
        DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S4975 = _S4680;
        DiffPair_vectorx3Cfloatx2C3x3E_0 _S4976 = _S4681;
        s_bwd_prop_mul_0(&_S4975, &_S4976, _S4974);
        Matrix<float, 3, 3>  _S4977 = transpose_0(_S4975.differential_0);
        *v_mean_45 = *v_mean_45 + _S4974;
        *v_R_45 = *v_R_45 + _S4977;
        *v_t_45 = *v_t_45 + _S4976.differential_0;
        break;
    }
    return;
}

