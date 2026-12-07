#pragma once

#include "generated/slang.cuh"

struct SurfelHit_0
{
    float g_0;
    float t_hit_0;
};

inline __device__ SurfelHit_0 SurfelHit_x24_syn_dzero_0()
{
    SurfelHit_0 result_0;
    (&result_0)->g_0 = 0.0f;
    (&result_0)->t_hit_0 = 0.0f;
    return result_0;
}

inline __device__ SurfelHit_0 SurfelHit_x24_syn_dadd_0(SurfelHit_0 * SLANG_anonymous_0_0, SurfelHit_0 * SLANG_anonymous_1_0)
{
    SurfelHit_0 result_1;
    (&result_1)->g_0 = SLANG_anonymous_0_0->g_0 + SLANG_anonymous_1_0->g_0;
    (&result_1)->t_hit_0 = SLANG_anonymous_0_0->t_hit_0 + SLANG_anonymous_1_0->t_hit_0;
    return result_1;
}

inline __device__ Matrix<float, 3, 3>  transpose_0(Matrix<float, 3, 3>  x_0)
{
    Matrix<float, 3, 3>  result_2;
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
            *_slang_vector_get_element_ptr(((&result_2)->rows + (r_0)), c_0) = _slang_vector_get_element(x_0.rows[c_0], r_0);
            c_0 = c_0 + int(1);
        }
        r_0 = r_0 + int(1);
    }
    return result_2;
}

inline __device__ Matrix<float, 2, 2>  transpose_1(Matrix<float, 2, 2>  x_1)
{
    Matrix<float, 2, 2>  result_3;
    int r_1 = int(0);
    for(;;)
    {
        if(r_1 < int(2))
        {
        }
        else
        {
            break;
        }
        int c_1 = int(0);
        for(;;)
        {
            if(c_1 < int(2))
            {
            }
            else
            {
                break;
            }
            *_slang_vector_get_element_ptr(((&result_3)->rows + (r_1)), c_1) = _slang_vector_get_element(x_1.rows[c_1], r_1);
            c_1 = c_1 + int(1);
        }
        r_1 = r_1 + int(1);
    }
    return result_3;
}

inline __device__ Matrix<float, 3, 3>  normalized_quat_to_rotmat(float4  quat_0)
{
    float x_2 = quat_0.y;
    float x2_0 = x_2 * x_2;
    float y2_0 = quat_0.z * quat_0.z;
    float z2_0 = quat_0.w * quat_0.w;
    float xy_0 = quat_0.y * quat_0.z;
    float xz_0 = quat_0.y * quat_0.w;
    float yz_0 = quat_0.z * quat_0.w;
    float wx_0 = quat_0.x * quat_0.y;
    float wy_0 = quat_0.x * quat_0.z;
    float wz_0 = quat_0.x * quat_0.w;
    return transpose_0(makeMatrix<float, 3, 3> (1.0f - 2.0f * (y2_0 + z2_0), 2.0f * (xy_0 + wz_0), 2.0f * (xz_0 - wy_0), 2.0f * (xy_0 - wz_0), 1.0f - 2.0f * (x2_0 + z2_0), 2.0f * (yz_0 + wx_0), 2.0f * (xz_0 + wy_0), 2.0f * (yz_0 - wx_0), 1.0f - 2.0f * (x2_0 + y2_0)));
}

struct DiffPair_matrixx3Cfloatx2C3x2C3x3E_0
{
    Matrix<float, 3, 3>  primal_0;
    Matrix<float, 3, 3>  differential_0;
};

inline __device__ void mul_0(DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 * left_0, DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 * right_0, Matrix<float, 3, 3>  dOut_0)
{
    Matrix<float, 3, 3>  left_d_result_0;
    *&(((&left_d_result_0)->rows + (int(0)))->x) = 0.0f;
    *&(((&left_d_result_0)->rows + (int(0)))->y) = 0.0f;
    *&(((&left_d_result_0)->rows + (int(0)))->z) = 0.0f;
    *&(((&left_d_result_0)->rows + (int(1)))->x) = 0.0f;
    *&(((&left_d_result_0)->rows + (int(1)))->y) = 0.0f;
    *&(((&left_d_result_0)->rows + (int(1)))->z) = 0.0f;
    *&(((&left_d_result_0)->rows + (int(2)))->x) = 0.0f;
    *&(((&left_d_result_0)->rows + (int(2)))->y) = 0.0f;
    *&(((&left_d_result_0)->rows + (int(2)))->z) = 0.0f;
    Matrix<float, 3, 3>  right_d_result_0;
    *&(((&right_d_result_0)->rows + (int(0)))->x) = 0.0f;
    *&(((&right_d_result_0)->rows + (int(0)))->y) = 0.0f;
    *&(((&right_d_result_0)->rows + (int(0)))->z) = 0.0f;
    *&(((&right_d_result_0)->rows + (int(1)))->x) = 0.0f;
    *&(((&right_d_result_0)->rows + (int(1)))->y) = 0.0f;
    *&(((&right_d_result_0)->rows + (int(1)))->z) = 0.0f;
    *&(((&right_d_result_0)->rows + (int(2)))->x) = 0.0f;
    *&(((&right_d_result_0)->rows + (int(2)))->y) = 0.0f;
    *&(((&right_d_result_0)->rows + (int(2)))->z) = 0.0f;
    *&(((&left_d_result_0)->rows + (int(0)))->x) = *&(((&left_d_result_0)->rows + (int(0)))->x) + (*right_0).primal_0.rows[int(0)].x * dOut_0.rows[int(0)].x;
    *&(((&right_d_result_0)->rows + (int(0)))->x) = *&(((&right_d_result_0)->rows + (int(0)))->x) + (*left_0).primal_0.rows[int(0)].x * dOut_0.rows[int(0)].x;
    *&(((&left_d_result_0)->rows + (int(0)))->y) = *&(((&left_d_result_0)->rows + (int(0)))->y) + (*right_0).primal_0.rows[int(1)].x * dOut_0.rows[int(0)].x;
    *&(((&right_d_result_0)->rows + (int(1)))->x) = *&(((&right_d_result_0)->rows + (int(1)))->x) + (*left_0).primal_0.rows[int(0)].y * dOut_0.rows[int(0)].x;
    *&(((&left_d_result_0)->rows + (int(0)))->z) = *&(((&left_d_result_0)->rows + (int(0)))->z) + (*right_0).primal_0.rows[int(2)].x * dOut_0.rows[int(0)].x;
    *&(((&right_d_result_0)->rows + (int(2)))->x) = *&(((&right_d_result_0)->rows + (int(2)))->x) + (*left_0).primal_0.rows[int(0)].z * dOut_0.rows[int(0)].x;
    *&(((&left_d_result_0)->rows + (int(0)))->x) = *&(((&left_d_result_0)->rows + (int(0)))->x) + (*right_0).primal_0.rows[int(0)].y * dOut_0.rows[int(0)].y;
    *&(((&right_d_result_0)->rows + (int(0)))->y) = *&(((&right_d_result_0)->rows + (int(0)))->y) + (*left_0).primal_0.rows[int(0)].x * dOut_0.rows[int(0)].y;
    *&(((&left_d_result_0)->rows + (int(0)))->y) = *&(((&left_d_result_0)->rows + (int(0)))->y) + (*right_0).primal_0.rows[int(1)].y * dOut_0.rows[int(0)].y;
    *&(((&right_d_result_0)->rows + (int(1)))->y) = *&(((&right_d_result_0)->rows + (int(1)))->y) + (*left_0).primal_0.rows[int(0)].y * dOut_0.rows[int(0)].y;
    *&(((&left_d_result_0)->rows + (int(0)))->z) = *&(((&left_d_result_0)->rows + (int(0)))->z) + (*right_0).primal_0.rows[int(2)].y * dOut_0.rows[int(0)].y;
    *&(((&right_d_result_0)->rows + (int(2)))->y) = *&(((&right_d_result_0)->rows + (int(2)))->y) + (*left_0).primal_0.rows[int(0)].z * dOut_0.rows[int(0)].y;
    *&(((&left_d_result_0)->rows + (int(0)))->x) = *&(((&left_d_result_0)->rows + (int(0)))->x) + (*right_0).primal_0.rows[int(0)].z * dOut_0.rows[int(0)].z;
    *&(((&right_d_result_0)->rows + (int(0)))->z) = *&(((&right_d_result_0)->rows + (int(0)))->z) + (*left_0).primal_0.rows[int(0)].x * dOut_0.rows[int(0)].z;
    *&(((&left_d_result_0)->rows + (int(0)))->y) = *&(((&left_d_result_0)->rows + (int(0)))->y) + (*right_0).primal_0.rows[int(1)].z * dOut_0.rows[int(0)].z;
    *&(((&right_d_result_0)->rows + (int(1)))->z) = *&(((&right_d_result_0)->rows + (int(1)))->z) + (*left_0).primal_0.rows[int(0)].y * dOut_0.rows[int(0)].z;
    *&(((&left_d_result_0)->rows + (int(0)))->z) = *&(((&left_d_result_0)->rows + (int(0)))->z) + (*right_0).primal_0.rows[int(2)].z * dOut_0.rows[int(0)].z;
    *&(((&right_d_result_0)->rows + (int(2)))->z) = *&(((&right_d_result_0)->rows + (int(2)))->z) + (*left_0).primal_0.rows[int(0)].z * dOut_0.rows[int(0)].z;
    *&(((&left_d_result_0)->rows + (int(1)))->x) = *&(((&left_d_result_0)->rows + (int(1)))->x) + (*right_0).primal_0.rows[int(0)].x * dOut_0.rows[int(1)].x;
    *&(((&right_d_result_0)->rows + (int(0)))->x) = *&(((&right_d_result_0)->rows + (int(0)))->x) + (*left_0).primal_0.rows[int(1)].x * dOut_0.rows[int(1)].x;
    *&(((&left_d_result_0)->rows + (int(1)))->y) = *&(((&left_d_result_0)->rows + (int(1)))->y) + (*right_0).primal_0.rows[int(1)].x * dOut_0.rows[int(1)].x;
    *&(((&right_d_result_0)->rows + (int(1)))->x) = *&(((&right_d_result_0)->rows + (int(1)))->x) + (*left_0).primal_0.rows[int(1)].y * dOut_0.rows[int(1)].x;
    *&(((&left_d_result_0)->rows + (int(1)))->z) = *&(((&left_d_result_0)->rows + (int(1)))->z) + (*right_0).primal_0.rows[int(2)].x * dOut_0.rows[int(1)].x;
    *&(((&right_d_result_0)->rows + (int(2)))->x) = *&(((&right_d_result_0)->rows + (int(2)))->x) + (*left_0).primal_0.rows[int(1)].z * dOut_0.rows[int(1)].x;
    *&(((&left_d_result_0)->rows + (int(1)))->x) = *&(((&left_d_result_0)->rows + (int(1)))->x) + (*right_0).primal_0.rows[int(0)].y * dOut_0.rows[int(1)].y;
    *&(((&right_d_result_0)->rows + (int(0)))->y) = *&(((&right_d_result_0)->rows + (int(0)))->y) + (*left_0).primal_0.rows[int(1)].x * dOut_0.rows[int(1)].y;
    *&(((&left_d_result_0)->rows + (int(1)))->y) = *&(((&left_d_result_0)->rows + (int(1)))->y) + (*right_0).primal_0.rows[int(1)].y * dOut_0.rows[int(1)].y;
    *&(((&right_d_result_0)->rows + (int(1)))->y) = *&(((&right_d_result_0)->rows + (int(1)))->y) + (*left_0).primal_0.rows[int(1)].y * dOut_0.rows[int(1)].y;
    *&(((&left_d_result_0)->rows + (int(1)))->z) = *&(((&left_d_result_0)->rows + (int(1)))->z) + (*right_0).primal_0.rows[int(2)].y * dOut_0.rows[int(1)].y;
    *&(((&right_d_result_0)->rows + (int(2)))->y) = *&(((&right_d_result_0)->rows + (int(2)))->y) + (*left_0).primal_0.rows[int(1)].z * dOut_0.rows[int(1)].y;
    *&(((&left_d_result_0)->rows + (int(1)))->x) = *&(((&left_d_result_0)->rows + (int(1)))->x) + (*right_0).primal_0.rows[int(0)].z * dOut_0.rows[int(1)].z;
    *&(((&right_d_result_0)->rows + (int(0)))->z) = *&(((&right_d_result_0)->rows + (int(0)))->z) + (*left_0).primal_0.rows[int(1)].x * dOut_0.rows[int(1)].z;
    *&(((&left_d_result_0)->rows + (int(1)))->y) = *&(((&left_d_result_0)->rows + (int(1)))->y) + (*right_0).primal_0.rows[int(1)].z * dOut_0.rows[int(1)].z;
    *&(((&right_d_result_0)->rows + (int(1)))->z) = *&(((&right_d_result_0)->rows + (int(1)))->z) + (*left_0).primal_0.rows[int(1)].y * dOut_0.rows[int(1)].z;
    *&(((&left_d_result_0)->rows + (int(1)))->z) = *&(((&left_d_result_0)->rows + (int(1)))->z) + (*right_0).primal_0.rows[int(2)].z * dOut_0.rows[int(1)].z;
    *&(((&right_d_result_0)->rows + (int(2)))->z) = *&(((&right_d_result_0)->rows + (int(2)))->z) + (*left_0).primal_0.rows[int(1)].z * dOut_0.rows[int(1)].z;
    *&(((&left_d_result_0)->rows + (int(2)))->x) = *&(((&left_d_result_0)->rows + (int(2)))->x) + (*right_0).primal_0.rows[int(0)].x * dOut_0.rows[int(2)].x;
    *&(((&right_d_result_0)->rows + (int(0)))->x) = *&(((&right_d_result_0)->rows + (int(0)))->x) + (*left_0).primal_0.rows[int(2)].x * dOut_0.rows[int(2)].x;
    *&(((&left_d_result_0)->rows + (int(2)))->y) = *&(((&left_d_result_0)->rows + (int(2)))->y) + (*right_0).primal_0.rows[int(1)].x * dOut_0.rows[int(2)].x;
    *&(((&right_d_result_0)->rows + (int(1)))->x) = *&(((&right_d_result_0)->rows + (int(1)))->x) + (*left_0).primal_0.rows[int(2)].y * dOut_0.rows[int(2)].x;
    *&(((&left_d_result_0)->rows + (int(2)))->z) = *&(((&left_d_result_0)->rows + (int(2)))->z) + (*right_0).primal_0.rows[int(2)].x * dOut_0.rows[int(2)].x;
    *&(((&right_d_result_0)->rows + (int(2)))->x) = *&(((&right_d_result_0)->rows + (int(2)))->x) + (*left_0).primal_0.rows[int(2)].z * dOut_0.rows[int(2)].x;
    *&(((&left_d_result_0)->rows + (int(2)))->x) = *&(((&left_d_result_0)->rows + (int(2)))->x) + (*right_0).primal_0.rows[int(0)].y * dOut_0.rows[int(2)].y;
    *&(((&right_d_result_0)->rows + (int(0)))->y) = *&(((&right_d_result_0)->rows + (int(0)))->y) + (*left_0).primal_0.rows[int(2)].x * dOut_0.rows[int(2)].y;
    *&(((&left_d_result_0)->rows + (int(2)))->y) = *&(((&left_d_result_0)->rows + (int(2)))->y) + (*right_0).primal_0.rows[int(1)].y * dOut_0.rows[int(2)].y;
    *&(((&right_d_result_0)->rows + (int(1)))->y) = *&(((&right_d_result_0)->rows + (int(1)))->y) + (*left_0).primal_0.rows[int(2)].y * dOut_0.rows[int(2)].y;
    *&(((&left_d_result_0)->rows + (int(2)))->z) = *&(((&left_d_result_0)->rows + (int(2)))->z) + (*right_0).primal_0.rows[int(2)].y * dOut_0.rows[int(2)].y;
    *&(((&right_d_result_0)->rows + (int(2)))->y) = *&(((&right_d_result_0)->rows + (int(2)))->y) + (*left_0).primal_0.rows[int(2)].z * dOut_0.rows[int(2)].y;
    *&(((&left_d_result_0)->rows + (int(2)))->x) = *&(((&left_d_result_0)->rows + (int(2)))->x) + (*right_0).primal_0.rows[int(0)].z * dOut_0.rows[int(2)].z;
    *&(((&right_d_result_0)->rows + (int(0)))->z) = *&(((&right_d_result_0)->rows + (int(0)))->z) + (*left_0).primal_0.rows[int(2)].x * dOut_0.rows[int(2)].z;
    *&(((&left_d_result_0)->rows + (int(2)))->y) = *&(((&left_d_result_0)->rows + (int(2)))->y) + (*right_0).primal_0.rows[int(1)].z * dOut_0.rows[int(2)].z;
    *&(((&right_d_result_0)->rows + (int(1)))->z) = *&(((&right_d_result_0)->rows + (int(1)))->z) + (*left_0).primal_0.rows[int(2)].y * dOut_0.rows[int(2)].z;
    *&(((&left_d_result_0)->rows + (int(2)))->z) = *&(((&left_d_result_0)->rows + (int(2)))->z) + (*right_0).primal_0.rows[int(2)].z * dOut_0.rows[int(2)].z;
    *&(((&right_d_result_0)->rows + (int(2)))->z) = *&(((&right_d_result_0)->rows + (int(2)))->z) + (*left_0).primal_0.rows[int(2)].z * dOut_0.rows[int(2)].z;
    left_0->primal_0 = (*left_0).primal_0;
    left_0->differential_0 = left_d_result_0;
    right_0->primal_0 = (*right_0).primal_0;
    right_0->differential_0 = right_d_result_0;
    return;
}

inline __device__ Matrix<float, 3, 3>  mul_1(Matrix<float, 3, 3>  left_1, Matrix<float, 3, 3>  right_1)
{
    Matrix<float, 3, 3>  result_4;
    int r_2 = int(0);
    for(;;)
    {
        if(r_2 < int(3))
        {
        }
        else
        {
            break;
        }
        int c_2 = int(0);
        for(;;)
        {
            if(c_2 < int(3))
            {
            }
            else
            {
                break;
            }
            int i_0 = int(0);
            float sum_0 = 0.0f;
            for(;;)
            {
                if(i_0 < int(3))
                {
                }
                else
                {
                    break;
                }
                float sum_1 = sum_0 + _slang_vector_get_element(left_1.rows[r_2], i_0) * _slang_vector_get_element(right_1.rows[i_0], c_2);
                i_0 = i_0 + int(1);
                sum_0 = sum_1;
            }
            *_slang_vector_get_element_ptr(((&result_4)->rows + (r_2)), c_2) = sum_0;
            c_2 = c_2 + int(1);
        }
        r_2 = r_2 + int(1);
    }
    return result_4;
}

inline __device__ void quat_scale_to_covar(float4  quat_1, float3  scale_0, Matrix<float, 3, 3>  * covar_0)
{
    float x_3 = quat_1.y;
    float x2_1 = x_3 * x_3;
    float y2_1 = quat_1.z * quat_1.z;
    float z2_1 = quat_1.w * quat_1.w;
    float xy_1 = quat_1.y * quat_1.z;
    float xz_1 = quat_1.y * quat_1.w;
    float yz_1 = quat_1.z * quat_1.w;
    float wx_1 = quat_1.x * quat_1.y;
    float wy_1 = quat_1.x * quat_1.z;
    float wz_1 = quat_1.x * quat_1.w;
    Matrix<float, 3, 3>  M_0 = mul_1(transpose_0(makeMatrix<float, 3, 3> (1.0f - 2.0f * (y2_1 + z2_1), 2.0f * (xy_1 + wz_1), 2.0f * (xz_1 - wy_1), 2.0f * (xy_1 - wz_1), 1.0f - 2.0f * (x2_1 + z2_1), 2.0f * (yz_1 + wx_1), 2.0f * (xz_1 + wy_1), 2.0f * (yz_1 - wx_1), 1.0f - 2.0f * (x2_1 + y2_1))), makeMatrix<float, 3, 3> (scale_0.x, 0.0f, 0.0f, 0.0f, scale_0.y, 0.0f, 0.0f, 0.0f, scale_0.z));
    *covar_0 = mul_1(M_0, transpose_0(M_0));
    return;
}

inline __device__ void quat_scale_to_sqrt_covar(float4  quat_2, float3  scale_1, Matrix<float, 3, 3>  * M_1)
{
    float x_4 = quat_2.y;
    float x2_2 = x_4 * x_4;
    float y2_2 = quat_2.z * quat_2.z;
    float z2_2 = quat_2.w * quat_2.w;
    float xy_2 = quat_2.y * quat_2.z;
    float xz_2 = quat_2.y * quat_2.w;
    float yz_2 = quat_2.z * quat_2.w;
    float wx_2 = quat_2.x * quat_2.y;
    float wy_2 = quat_2.x * quat_2.z;
    float wz_2 = quat_2.x * quat_2.w;
    *M_1 = mul_1(transpose_0(makeMatrix<float, 3, 3> (1.0f - 2.0f * (y2_2 + z2_2), 2.0f * (xy_2 + wz_2), 2.0f * (xz_2 - wy_2), 2.0f * (xy_2 - wz_2), 1.0f - 2.0f * (x2_2 + z2_2), 2.0f * (yz_2 + wx_2), 2.0f * (xz_2 + wy_2), 2.0f * (yz_2 - wx_2), 1.0f - 2.0f * (x2_2 + y2_2))), makeMatrix<float, 3, 3> (scale_1.x, 0.0f, 0.0f, 0.0f, scale_1.y, 0.0f, 0.0f, 0.0f, scale_1.z));
    return;
}

struct DiffPair_vectorx3Cfloatx2C3x3E_0
{
    float3  primal_0;
    float3  differential_0;
};

inline __device__ void _d_mul_0(DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 * left_2, DiffPair_vectorx3Cfloatx2C3x3E_0 * right_2, float3  dOut_1)
{
    float _S1 = (*left_2).primal_0.rows[int(0)].x * dOut_1.x;
    Matrix<float, 3, 3>  left_d_result_1;
    *&(((&left_d_result_1)->rows + (int(0)))->x) = (*right_2).primal_0.x * dOut_1.x;
    float sum_2 = _S1 + (*left_2).primal_0.rows[int(1)].x * dOut_1.y;
    *&(((&left_d_result_1)->rows + (int(1)))->x) = (*right_2).primal_0.x * dOut_1.y;
    float sum_3 = sum_2 + (*left_2).primal_0.rows[int(2)].x * dOut_1.z;
    *&(((&left_d_result_1)->rows + (int(2)))->x) = (*right_2).primal_0.x * dOut_1.z;
    float3  right_d_result_1;
    *&((&right_d_result_1)->x) = sum_3;
    float _S2 = (*left_2).primal_0.rows[int(0)].y * dOut_1.x;
    *&(((&left_d_result_1)->rows + (int(0)))->y) = (*right_2).primal_0.y * dOut_1.x;
    float sum_4 = _S2 + (*left_2).primal_0.rows[int(1)].y * dOut_1.y;
    *&(((&left_d_result_1)->rows + (int(1)))->y) = (*right_2).primal_0.y * dOut_1.y;
    float sum_5 = sum_4 + (*left_2).primal_0.rows[int(2)].y * dOut_1.z;
    *&(((&left_d_result_1)->rows + (int(2)))->y) = (*right_2).primal_0.y * dOut_1.z;
    *&((&right_d_result_1)->y) = sum_5;
    float _S3 = (*left_2).primal_0.rows[int(0)].z * dOut_1.x;
    *&(((&left_d_result_1)->rows + (int(0)))->z) = (*right_2).primal_0.z * dOut_1.x;
    float sum_6 = _S3 + (*left_2).primal_0.rows[int(1)].z * dOut_1.y;
    *&(((&left_d_result_1)->rows + (int(1)))->z) = (*right_2).primal_0.z * dOut_1.y;
    float sum_7 = sum_6 + (*left_2).primal_0.rows[int(2)].z * dOut_1.z;
    *&(((&left_d_result_1)->rows + (int(2)))->z) = (*right_2).primal_0.z * dOut_1.z;
    *&((&right_d_result_1)->z) = sum_7;
    left_2->primal_0 = (*left_2).primal_0;
    left_2->differential_0 = left_d_result_1;
    right_2->primal_0 = (*right_2).primal_0;
    right_2->differential_0 = right_d_result_1;
    return;
}

inline __device__ float3  mul_2(Matrix<float, 3, 3>  left_3, float3  right_3)
{
    float3  result_5;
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
        int j_0 = int(0);
        float sum_8 = 0.0f;
        for(;;)
        {
            if(j_0 < int(3))
            {
            }
            else
            {
                break;
            }
            float sum_9 = sum_8 + _slang_vector_get_element(left_3.rows[i_1], j_0) * _slang_vector_get_element(right_3, j_0);
            j_0 = j_0 + int(1);
            sum_8 = sum_9;
        }
        *_slang_vector_get_element_ptr(&result_5, i_1) = sum_8;
        i_1 = i_1 + int(1);
    }
    return result_5;
}

inline __device__ float3  apply_sqrt_covar_to_vec(float4  quat_3, float3  scale_2, float3  vec_0)
{
    float x_5 = quat_3.y;
    float x2_3 = x_5 * x_5;
    float y2_3 = quat_3.z * quat_3.z;
    float z2_3 = quat_3.w * quat_3.w;
    float xy_3 = quat_3.y * quat_3.z;
    float xz_3 = quat_3.y * quat_3.w;
    float yz_3 = quat_3.z * quat_3.w;
    float wx_3 = quat_3.x * quat_3.y;
    float wy_3 = quat_3.x * quat_3.z;
    float wz_3 = quat_3.x * quat_3.w;
    return mul_2(transpose_0(makeMatrix<float, 3, 3> (1.0f - 2.0f * (y2_3 + z2_3), 2.0f * (xy_3 + wz_3), 2.0f * (xz_3 - wy_3), 2.0f * (xy_3 - wz_3), 1.0f - 2.0f * (x2_3 + z2_3), 2.0f * (yz_3 + wx_3), 2.0f * (xz_3 + wy_3), 2.0f * (yz_3 - wx_3), 1.0f - 2.0f * (x2_3 + y2_3))), scale_2 * vec_0);
}

inline __device__ float3  apply_covar_to_vec(float4  quat_4, float3  scale_3, float3  vec_1)
{
    float x_6 = quat_4.y;
    float x2_4 = x_6 * x_6;
    float y2_4 = quat_4.z * quat_4.z;
    float z2_4 = quat_4.w * quat_4.w;
    float xy_4 = quat_4.y * quat_4.z;
    float xz_4 = quat_4.y * quat_4.w;
    float yz_4 = quat_4.z * quat_4.w;
    float wx_4 = quat_4.x * quat_4.y;
    float wy_4 = quat_4.x * quat_4.z;
    float wz_4 = quat_4.x * quat_4.w;
    Matrix<float, 3, 3>  M_2 = mul_1(transpose_0(makeMatrix<float, 3, 3> (1.0f - 2.0f * (y2_4 + z2_4), 2.0f * (xy_4 + wz_4), 2.0f * (xz_4 - wy_4), 2.0f * (xy_4 - wz_4), 1.0f - 2.0f * (x2_4 + z2_4), 2.0f * (yz_4 + wx_4), 2.0f * (xz_4 + wy_4), 2.0f * (yz_4 - wx_4), 1.0f - 2.0f * (x2_4 + y2_4))), makeMatrix<float, 3, 3> (scale_3.x, 0.0f, 0.0f, 0.0f, scale_3.y, 0.0f, 0.0f, 0.0f, scale_3.z));
    return mul_2(mul_1(M_2, transpose_0(M_2)), vec_1);
}

struct DiffPair_float_0
{
    float primal_0;
    float differential_0;
};

inline __device__ DiffPair_float_0 _d_atan2_0(DiffPair_float_0 * dpy_0, DiffPair_float_0 * dpx_0)
{
    float _S4 = dpx_0->primal_0 * dpx_0->primal_0 + dpy_0->primal_0 * dpy_0->primal_0;
    DiffPair_float_0 _S5 = { (F32_atan2((dpy_0->primal_0), (dpx_0->primal_0))), - dpy_0->primal_0 / _S4 * dpx_0->differential_0 + dpx_0->primal_0 / _S4 * dpy_0->differential_0 };
    return _S5;
}

inline __device__ DiffPair_float_0 _d_sqrt_0(DiffPair_float_0 * dpx_1)
{
    DiffPair_float_0 _S6 = { (F32_sqrt((dpx_1->primal_0))), 0.5f / (F32_sqrt(((F32_max((1.00000001168609742e-07f), (dpx_1->primal_0)))))) * dpx_1->differential_0 };
    return _S6;
}

struct DiffPair_vectorx3Cfloatx2C2x3E_0
{
    float2  primal_0;
    float2  differential_0;
};

inline __device__ void _d_dot_0(DiffPair_vectorx3Cfloatx2C2x3E_0 * dpx_2, DiffPair_vectorx3Cfloatx2C2x3E_0 * dpy_1, float dOut_2)
{
    float2  x_d_result_0;
    *&((&x_d_result_0)->x) = (*dpy_1).primal_0.x * dOut_2;
    float2  y_d_result_0;
    *&((&y_d_result_0)->x) = (*dpx_2).primal_0.x * dOut_2;
    *&((&x_d_result_0)->y) = (*dpy_1).primal_0.y * dOut_2;
    *&((&y_d_result_0)->y) = (*dpx_2).primal_0.y * dOut_2;
    dpx_2->primal_0 = (*dpx_2).primal_0;
    dpx_2->differential_0 = x_d_result_0;
    dpy_1->primal_0 = (*dpy_1).primal_0;
    dpy_1->differential_0 = y_d_result_0;
    return;
}

inline __device__ void _d_dot_1(DiffPair_vectorx3Cfloatx2C3x3E_0 * dpx_3, DiffPair_vectorx3Cfloatx2C3x3E_0 * dpy_2, float dOut_3)
{
    float3  x_d_result_1;
    *&((&x_d_result_1)->x) = (*dpy_2).primal_0.x * dOut_3;
    float3  y_d_result_1;
    *&((&y_d_result_1)->x) = (*dpx_3).primal_0.x * dOut_3;
    *&((&x_d_result_1)->y) = (*dpy_2).primal_0.y * dOut_3;
    *&((&y_d_result_1)->y) = (*dpx_3).primal_0.y * dOut_3;
    *&((&x_d_result_1)->z) = (*dpy_2).primal_0.z * dOut_3;
    *&((&y_d_result_1)->z) = (*dpx_3).primal_0.z * dOut_3;
    dpx_3->primal_0 = (*dpx_3).primal_0;
    dpx_3->differential_0 = x_d_result_1;
    dpy_2->primal_0 = (*dpy_2).primal_0;
    dpy_2->differential_0 = y_d_result_1;
    return;
}

inline __device__ float dot_0(float2  x_7, float2  y_0)
{
    int i_2 = int(0);
    float result_6 = 0.0f;
    for(;;)
    {
        if(i_2 < int(2))
        {
        }
        else
        {
            break;
        }
        float result_7 = result_6 + _slang_vector_get_element(x_7, i_2) * _slang_vector_get_element(y_0, i_2);
        i_2 = i_2 + int(1);
        result_6 = result_7;
    }
    return result_6;
}

inline __device__ float dot_1(float3  x_8, float3  y_1)
{
    int i_3 = int(0);
    float result_8 = 0.0f;
    for(;;)
    {
        if(i_3 < int(3))
        {
        }
        else
        {
            break;
        }
        float result_9 = result_8 + _slang_vector_get_element(x_8, i_3) * _slang_vector_get_element(y_1, i_3);
        i_3 = i_3 + int(1);
        result_8 = result_9;
    }
    return result_8;
}

inline __device__ float dot_2(float4  x_9, float4  y_2)
{
    int i_4 = int(0);
    float result_10 = 0.0f;
    for(;;)
    {
        if(i_4 < int(4))
        {
        }
        else
        {
            break;
        }
        float result_11 = result_10 + _slang_vector_get_element(x_9, i_4) * _slang_vector_get_element(y_2, i_4);
        i_4 = i_4 + int(1);
        result_10 = result_11;
    }
    return result_10;
}

inline __device__ float length_0(float2  x_10)
{
    return (F32_sqrt((dot_0(x_10, x_10))));
}

inline __device__ float length_1(float3  x_11)
{
    return (F32_sqrt((dot_1(x_11, x_11))));
}

inline __device__ float length_2(float4  x_12)
{
    return (F32_sqrt((dot_2(x_12, x_12))));
}

inline __device__ bool equirect_proj_nav(float3  p_view_0, float4  intrins_0, float2  * uv_0)
{
    *uv_0 = make_float2 (intrins_0.x * (F32_atan2((p_view_0.x), (p_view_0.z))) + intrins_0.z, intrins_0.y * (F32_atan2((p_view_0.y), (length_0(float2 {p_view_0.x, p_view_0.z})))) + intrins_0.w);
    return true;
}

inline __device__ DiffPair_float_0 s_fwd_length_impl_0(DiffPair_vectorx3Cfloatx2C2x3E_0 * dpx_4)
{
    float _S7 = *&((&dpx_4->differential_0)->x) * *&((&dpx_4->primal_0)->x);
    float _S8 = *&((&dpx_4->differential_0)->y) * *&((&dpx_4->primal_0)->y);
    float s_diff_len_0 = _S7 + _S7 + (_S8 + _S8);
    DiffPair_float_0 _S9;
    (&_S9)->primal_0 = *&((&dpx_4->primal_0)->x) * *&((&dpx_4->primal_0)->x) + *&((&dpx_4->primal_0)->y) * *&((&dpx_4->primal_0)->y);
    (&_S9)->differential_0 = s_diff_len_0;
    DiffPair_float_0 _S10 = _d_sqrt_0(&_S9);
    DiffPair_float_0 _S11 = { _S10.primal_0, _S10.differential_0 };
    return _S11;
}

inline __device__ Matrix<float, 2, 3>  equirect_proj_jac(float3  p_view_1, float4  intrins_1)
{
    float _S12 = p_view_1.x;
    float _S13 = p_view_1.z;
    DiffPair_float_0 _S14;
    (&_S14)->primal_0 = _S12;
    (&_S14)->differential_0 = 1.0f;
    DiffPair_float_0 _S15;
    (&_S15)->primal_0 = _S13;
    (&_S15)->differential_0 = 0.0f;
    DiffPair_float_0 _S16 = _d_atan2_0(&_S14, &_S15);
    float _S17 = p_view_1.y;
    float2  _S18 = float2 {p_view_1.x, p_view_1.z};
    float2  _S19 = make_float2 (1.0f, 0.0f);
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S20;
    (&_S20)->primal_0 = _S18;
    (&_S20)->differential_0 = _S19;
    DiffPair_float_0 _S21 = s_fwd_length_impl_0(&_S20);
    DiffPair_float_0 _S22;
    (&_S22)->primal_0 = _S17;
    (&_S22)->differential_0 = 0.0f;
    DiffPair_float_0 _S23;
    (&_S23)->primal_0 = _S21.primal_0;
    (&_S23)->differential_0 = _S21.differential_0;
    DiffPair_float_0 _S24 = _d_atan2_0(&_S22, &_S23);
    float fx_0 = intrins_1.x;
    float fy_0 = intrins_1.y;
    float _S25 = _S24.differential_0 * fy_0;
    Matrix<float, 2, 3>  J_0;
    *&(((&J_0)->rows + (int(0)))->x) = _S16.differential_0 * fx_0;
    *&(((&J_0)->rows + (int(1)))->x) = _S25;
    DiffPair_float_0 _S26;
    (&_S26)->primal_0 = _S12;
    (&_S26)->differential_0 = 0.0f;
    DiffPair_float_0 _S27;
    (&_S27)->primal_0 = _S13;
    (&_S27)->differential_0 = 0.0f;
    DiffPair_float_0 _S28 = _d_atan2_0(&_S26, &_S27);
    float2  _S29 = make_float2 (0.0f, 0.0f);
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S30;
    (&_S30)->primal_0 = _S18;
    (&_S30)->differential_0 = _S29;
    DiffPair_float_0 _S31 = s_fwd_length_impl_0(&_S30);
    DiffPair_float_0 _S32;
    (&_S32)->primal_0 = _S17;
    (&_S32)->differential_0 = 1.0f;
    DiffPair_float_0 _S33;
    (&_S33)->primal_0 = _S31.primal_0;
    (&_S33)->differential_0 = _S31.differential_0;
    DiffPair_float_0 _S34 = _d_atan2_0(&_S32, &_S33);
    float _S35 = _S34.differential_0 * fy_0;
    *&(((&J_0)->rows + (int(0)))->y) = _S28.differential_0 * fx_0;
    *&(((&J_0)->rows + (int(1)))->y) = _S35;
    DiffPair_float_0 _S36;
    (&_S36)->primal_0 = _S12;
    (&_S36)->differential_0 = 0.0f;
    DiffPair_float_0 _S37;
    (&_S37)->primal_0 = _S13;
    (&_S37)->differential_0 = 1.0f;
    DiffPair_float_0 _S38 = _d_atan2_0(&_S36, &_S37);
    float2  _S39 = make_float2 (0.0f, 1.0f);
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S40;
    (&_S40)->primal_0 = _S18;
    (&_S40)->differential_0 = _S39;
    DiffPair_float_0 _S41 = s_fwd_length_impl_0(&_S40);
    DiffPair_float_0 _S42;
    (&_S42)->primal_0 = _S17;
    (&_S42)->differential_0 = 0.0f;
    DiffPair_float_0 _S43;
    (&_S43)->primal_0 = _S41.primal_0;
    (&_S43)->differential_0 = _S41.differential_0;
    DiffPair_float_0 _S44 = _d_atan2_0(&_S42, &_S43);
    float _S45 = _S44.differential_0 * fy_0;
    *&(((&J_0)->rows + (int(0)))->z) = _S38.differential_0 * fx_0;
    *&(((&J_0)->rows + (int(1)))->z) = _S45;
    return J_0;
}

inline __device__ float determinant_0(Matrix<float, 2, 2>  m_0)
{
    return m_0.rows[int(0)].x * m_0.rows[int(1)].y - m_0.rows[int(0)].y * m_0.rows[int(1)].x;
}

inline __device__ bool is_valid_distortion_none(float2  uv_1, FixedArray<float, 1>  dist_coeffs_0)
{
    return true;
}

inline __device__ float2  DistNone_distort_0(float2  uv_2, FixedArray<float, 1>  * coeffs_0)
{
    return uv_2;
}

inline __device__ bool persp_proj_nav_none(float3  p_view_2, float4  intrins_2, FixedArray<float, 1>  dist_coeffs_1, float2  * uv_3)
{
    bool _S46;
    for(;;)
    {
        float2  _S47 = float2 {p_view_2.x, p_view_2.y};
        float _S48 = p_view_2.z;
        float2  uv0_0 = _S47 / make_float2 (_S48);
        bool _S49 = _S48 < 0.0f;
        if(_S49)
        {
            *uv_3 = uv0_0;
            _S46 = false;
            break;
        }
        float2  uv_4 = _S47 / make_float2 (_S48);
        FixedArray<float, 1>  _S50 = dist_coeffs_1;
        float2  _S51 = DistNone_distort_0(uv_4, &_S50);
        *uv_3 = make_float2 (intrins_2.x * _S51.x + intrins_2.z, intrins_2.y * _S51.y + intrins_2.w);
        _S46 = true;
        break;
    }
    return _S46;
}

inline __device__ bool fisheye_proj_nav_none(float3  p_view_3, float4  intrins_3, FixedArray<float, 1>  dist_coeffs_2, float2  * uv_5)
{
    float2  _S52 = float2 {p_view_3.x, p_view_3.y};
    float r_3 = length_0(_S52);
    float _S53 = p_view_3.z;
    float theta_0 = (F32_atan2((r_3), (_S53)));
    bool _S54;
    if(theta_0 < 0.00100000004749745f)
    {
        _S54 = _S53 > 0.0f;
    }
    else
    {
        _S54 = false;
    }
    float2  uv_6;
    if(_S54)
    {
        uv_6 = _S52 * make_float2 ((1.0f - theta_0 * theta_0 / 3.0f) / _S53);
    }
    else
    {
        if(r_3 <= 1.00000000317107685e-30f)
        {
            uv_6 = make_float2 (3.14159274101257324f, 0.0f);
        }
        else
        {
            uv_6 = _S52 * make_float2 (theta_0 / r_3);
        }
    }
    FixedArray<float, 1>  _S55 = dist_coeffs_2;
    float2  _S56 = DistNone_distort_0(uv_6, &_S55);
    *uv_5 = make_float2 (intrins_3.x * _S56.x + intrins_3.z, intrins_3.y * _S56.y + intrins_3.w);
    return true;
}

inline __device__ DiffPair_float_0 _d_sin_0(DiffPair_float_0 * dpx_5)
{
    DiffPair_float_0 _S57 = { (F32_sin((dpx_5->primal_0))), (F32_cos((dpx_5->primal_0))) * dpx_5->differential_0 };
    return _S57;
}

inline __device__ bool equisolid_proj_nav_none(float3  p_view_4, float4  intrins_4, FixedArray<float, 1>  dist_coeffs_3, float2  * uv_7)
{
    float2  _S58 = float2 {p_view_4.x, p_view_4.y};
    float r_4 = length_0(_S58);
    float _S59 = p_view_4.z;
    float theta_1 = (F32_atan2((r_4), (_S59)));
    bool _S60;
    if(theta_1 < 0.00100000004749745f)
    {
        _S60 = _S59 > 0.0f;
    }
    else
    {
        _S60 = false;
    }
    float2  uv_8;
    if(_S60)
    {
        uv_8 = _S58 * make_float2 ((1.0f - 0.375f * theta_1 * theta_1) / _S59);
    }
    else
    {
        if(r_4 <= 1.00000000317107685e-30f)
        {
            uv_8 = make_float2 (2.0f, 0.0f);
        }
        else
        {
            uv_8 = _S58 * make_float2 (2.0f * (F32_sin((0.5f * theta_1))) / r_4);
        }
    }
    FixedArray<float, 1>  _S61 = dist_coeffs_3;
    float2  _S62 = DistNone_distort_0(uv_8, &_S61);
    *uv_7 = make_float2 (intrins_4.x * _S62.x + intrins_4.z, intrins_4.y * _S62.y + intrins_4.w);
    return true;
}

inline __device__ DiffPair_vectorx3Cfloatx2C2x3E_0 s_fwd_DistNone_distort_0(DiffPair_vectorx3Cfloatx2C2x3E_0 * dpuv_0, FixedArray<float, 1>  * coeffs_1)
{
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S63 = { dpuv_0->primal_0, dpuv_0->differential_0 };
    return _S63;
}

inline __device__ Matrix<float, 2, 3>  persp_proj_jac_none(float3  p_view_5, float4  intrins_5, FixedArray<float, 1>  dist_coeffs_4)
{
    float2  _S64 = float2 {p_view_5.x, p_view_5.y};
    float _S65 = p_view_5.z;
    float2  _S66 = _S64 * make_float2 (0.0f);
    float _S67 = _S65 * _S65;
    float2  s_diff_uv_0 = (make_float2 (1.0f, 0.0f) * make_float2 (_S65) - _S66) / make_float2 (_S67);
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S68;
    (&_S68)->primal_0 = _S64 / make_float2 (_S65);
    (&_S68)->differential_0 = s_diff_uv_0;
    FixedArray<float, 1>  _S69 = dist_coeffs_4;
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S70 = s_fwd_DistNone_distort_0(&_S68, &_S69);
    float fx_1 = intrins_5.x;
    float fy_1 = intrins_5.y;
    float _S71 = _S70.differential_0.y * fy_1;
    Matrix<float, 2, 3>  J_1;
    *&(((&J_1)->rows + (int(0)))->x) = _S70.differential_0.x * fx_1;
    *&(((&J_1)->rows + (int(1)))->x) = _S71;
    float2  s_diff_uv_1 = (make_float2 (0.0f, 1.0f) * make_float2 (_S65) - _S66) / make_float2 (_S67);
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S72;
    (&_S72)->primal_0 = _S64 / make_float2 (_S65);
    (&_S72)->differential_0 = s_diff_uv_1;
    FixedArray<float, 1>  _S73 = dist_coeffs_4;
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S74 = s_fwd_DistNone_distort_0(&_S72, &_S73);
    float _S75 = _S74.differential_0.y * fy_1;
    *&(((&J_1)->rows + (int(0)))->y) = _S74.differential_0.x * fx_1;
    *&(((&J_1)->rows + (int(1)))->y) = _S75;
    float2  s_diff_uv_2 = (make_float2 (0.0f, 0.0f) * make_float2 (_S65) - _S64) / make_float2 (_S67);
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S76;
    (&_S76)->primal_0 = _S64 / make_float2 (_S65);
    (&_S76)->differential_0 = s_diff_uv_2;
    FixedArray<float, 1>  _S77 = dist_coeffs_4;
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S78 = s_fwd_DistNone_distort_0(&_S76, &_S77);
    float _S79 = _S78.differential_0.y * fy_1;
    *&(((&J_1)->rows + (int(0)))->z) = _S78.differential_0.x * fx_1;
    *&(((&J_1)->rows + (int(1)))->z) = _S79;
    return J_1;
}

inline __device__ Matrix<float, 2, 3>  fisheye_proj_jac_none(float3  p_view_6, float4  intrins_6, FixedArray<float, 1>  dist_coeffs_5)
{
    Matrix<float, 2, 3>  J_2;
    float2  _S80 = float2 {p_view_6.x, p_view_6.y};
    float2  _S81 = make_float2 (1.0f, 0.0f);
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S82;
    (&_S82)->primal_0 = _S80;
    (&_S82)->differential_0 = _S81;
    DiffPair_float_0 _S83 = s_fwd_length_impl_0(&_S82);
    float _S84 = p_view_6.z;
    DiffPair_float_0 _S85;
    (&_S85)->primal_0 = _S83.primal_0;
    (&_S85)->differential_0 = _S83.differential_0;
    DiffPair_float_0 _S86;
    (&_S86)->primal_0 = _S84;
    (&_S86)->differential_0 = 0.0f;
    DiffPair_float_0 _S87 = _d_atan2_0(&_S85, &_S86);
    bool _S88;
    if((_S87.primal_0) < 0.00100000004749745f)
    {
        _S88 = _S84 > 0.0f;
    }
    else
    {
        _S88 = false;
    }
    float2  uv_9;
    float2  s_diff_uv_3;
    if(_S88)
    {
        float _S89 = _S87.differential_0 * _S87.primal_0;
        float _S90 = 1.0f - _S87.primal_0 * _S87.primal_0 / 3.0f;
        float _S91 = _S90 / _S84;
        float2  _S92 = _S81 * make_float2 (_S91) + make_float2 (((0.0f - (_S89 + _S89) * 0.3333333432674408f) * _S84 - _S90 * 0.0f) / (_S84 * _S84)) * _S80;
        uv_9 = _S80 * make_float2 (_S91);
        s_diff_uv_3 = _S92;
    }
    else
    {
        if((_S83.primal_0) <= 1.00000000317107685e-30f)
        {
            float2  _S93 = make_float2 (0.0f, 0.0f);
            uv_9 = make_float2 (3.14159274101257324f, 0.0f);
            s_diff_uv_3 = _S93;
        }
        else
        {
            float _S94 = _S87.primal_0 / _S83.primal_0;
            float2  _S95 = _S81 * make_float2 (_S94) + make_float2 ((_S87.differential_0 * _S83.primal_0 - _S87.primal_0 * _S83.differential_0) / (_S83.primal_0 * _S83.primal_0)) * _S80;
            uv_9 = _S80 * make_float2 (_S94);
            s_diff_uv_3 = _S95;
        }
    }
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S96;
    (&_S96)->primal_0 = uv_9;
    (&_S96)->differential_0 = s_diff_uv_3;
    FixedArray<float, 1>  _S97 = dist_coeffs_5;
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S98 = s_fwd_DistNone_distort_0(&_S96, &_S97);
    float fx_2 = intrins_6.x;
    float fy_2 = intrins_6.y;
    float _S99 = _S98.differential_0.y * fy_2;
    *&(((&J_2)->rows + (int(0)))->x) = _S98.differential_0.x * fx_2;
    *&(((&J_2)->rows + (int(1)))->x) = _S99;
    float2  _S100 = make_float2 (0.0f, 1.0f);
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S101;
    (&_S101)->primal_0 = _S80;
    (&_S101)->differential_0 = _S100;
    DiffPair_float_0 _S102 = s_fwd_length_impl_0(&_S101);
    DiffPair_float_0 _S103;
    (&_S103)->primal_0 = _S102.primal_0;
    (&_S103)->differential_0 = _S102.differential_0;
    DiffPair_float_0 _S104;
    (&_S104)->primal_0 = _S84;
    (&_S104)->differential_0 = 0.0f;
    DiffPair_float_0 _S105 = _d_atan2_0(&_S103, &_S104);
    if((_S105.primal_0) < 0.00100000004749745f)
    {
        _S88 = _S84 > 0.0f;
    }
    else
    {
        _S88 = false;
    }
    if(_S88)
    {
        float _S106 = _S105.differential_0 * _S105.primal_0;
        float _S107 = 1.0f - _S105.primal_0 * _S105.primal_0 / 3.0f;
        float _S108 = _S107 / _S84;
        float2  _S109 = _S100 * make_float2 (_S108) + make_float2 (((0.0f - (_S106 + _S106) * 0.3333333432674408f) * _S84 - _S107 * 0.0f) / (_S84 * _S84)) * _S80;
        uv_9 = _S80 * make_float2 (_S108);
        s_diff_uv_3 = _S109;
    }
    else
    {
        if((_S102.primal_0) <= 1.00000000317107685e-30f)
        {
            float2  _S110 = make_float2 (0.0f, 0.0f);
            uv_9 = make_float2 (3.14159274101257324f, 0.0f);
            s_diff_uv_3 = _S110;
        }
        else
        {
            float _S111 = _S105.primal_0 / _S102.primal_0;
            float2  _S112 = _S100 * make_float2 (_S111) + make_float2 ((_S105.differential_0 * _S102.primal_0 - _S105.primal_0 * _S102.differential_0) / (_S102.primal_0 * _S102.primal_0)) * _S80;
            uv_9 = _S80 * make_float2 (_S111);
            s_diff_uv_3 = _S112;
        }
    }
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S113;
    (&_S113)->primal_0 = uv_9;
    (&_S113)->differential_0 = s_diff_uv_3;
    FixedArray<float, 1>  _S114 = dist_coeffs_5;
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S115 = s_fwd_DistNone_distort_0(&_S113, &_S114);
    float _S116 = _S115.differential_0.y * fy_2;
    *&(((&J_2)->rows + (int(0)))->y) = _S115.differential_0.x * fx_2;
    *&(((&J_2)->rows + (int(1)))->y) = _S116;
    float2  _S117 = make_float2 (0.0f, 0.0f);
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S118;
    (&_S118)->primal_0 = _S80;
    (&_S118)->differential_0 = _S117;
    DiffPair_float_0 _S119 = s_fwd_length_impl_0(&_S118);
    DiffPair_float_0 _S120;
    (&_S120)->primal_0 = _S119.primal_0;
    (&_S120)->differential_0 = _S119.differential_0;
    DiffPair_float_0 _S121;
    (&_S121)->primal_0 = _S84;
    (&_S121)->differential_0 = 1.0f;
    DiffPair_float_0 _S122 = _d_atan2_0(&_S120, &_S121);
    if((_S122.primal_0) < 0.00100000004749745f)
    {
        _S88 = _S84 > 0.0f;
    }
    else
    {
        _S88 = false;
    }
    if(_S88)
    {
        float _S123 = _S122.differential_0 * _S122.primal_0;
        float _S124 = 1.0f - _S122.primal_0 * _S122.primal_0 / 3.0f;
        float _S125 = _S124 / _S84;
        float2  _S126 = _S117 * make_float2 (_S125) + make_float2 (((0.0f - (_S123 + _S123) * 0.3333333432674408f) * _S84 - _S124) / (_S84 * _S84)) * _S80;
        uv_9 = _S80 * make_float2 (_S125);
        s_diff_uv_3 = _S126;
    }
    else
    {
        if((_S119.primal_0) <= 1.00000000317107685e-30f)
        {
            uv_9 = make_float2 (3.14159274101257324f, 0.0f);
            s_diff_uv_3 = _S117;
        }
        else
        {
            float _S127 = _S122.primal_0 / _S119.primal_0;
            float2  _S128 = _S117 * make_float2 (_S127) + make_float2 ((_S122.differential_0 * _S119.primal_0 - _S122.primal_0 * _S119.differential_0) / (_S119.primal_0 * _S119.primal_0)) * _S80;
            uv_9 = _S80 * make_float2 (_S127);
            s_diff_uv_3 = _S128;
        }
    }
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S129;
    (&_S129)->primal_0 = uv_9;
    (&_S129)->differential_0 = s_diff_uv_3;
    FixedArray<float, 1>  _S130 = dist_coeffs_5;
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S131 = s_fwd_DistNone_distort_0(&_S129, &_S130);
    float _S132 = _S131.differential_0.y * fy_2;
    *&(((&J_2)->rows + (int(0)))->z) = _S131.differential_0.x * fx_2;
    *&(((&J_2)->rows + (int(1)))->z) = _S132;
    return J_2;
}

inline __device__ Matrix<float, 2, 3>  equisolid_proj_jac_none(float3  p_view_7, float4  intrins_7, FixedArray<float, 1>  dist_coeffs_6)
{
    Matrix<float, 2, 3>  J_3;
    float2  _S133 = float2 {p_view_7.x, p_view_7.y};
    float2  _S134 = make_float2 (1.0f, 0.0f);
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S135;
    (&_S135)->primal_0 = _S133;
    (&_S135)->differential_0 = _S134;
    DiffPair_float_0 _S136 = s_fwd_length_impl_0(&_S135);
    float _S137 = p_view_7.z;
    DiffPair_float_0 _S138;
    (&_S138)->primal_0 = _S136.primal_0;
    (&_S138)->differential_0 = _S136.differential_0;
    DiffPair_float_0 _S139;
    (&_S139)->primal_0 = _S137;
    (&_S139)->differential_0 = 0.0f;
    DiffPair_float_0 _S140 = _d_atan2_0(&_S138, &_S139);
    bool _S141;
    if((_S140.primal_0) < 0.00100000004749745f)
    {
        _S141 = _S137 > 0.0f;
    }
    else
    {
        _S141 = false;
    }
    float2  uv_10;
    float2  s_diff_uv_4;
    if(_S141)
    {
        float _S142 = 0.375f * _S140.primal_0;
        float _S143 = 1.0f - _S142 * _S140.primal_0;
        float _S144 = _S143 / _S137;
        float2  _S145 = _S134 * make_float2 (_S144) + make_float2 (((0.0f - (_S140.differential_0 * 0.375f * _S140.primal_0 + _S140.differential_0 * _S142)) * _S137 - _S143 * 0.0f) / (_S137 * _S137)) * _S133;
        uv_10 = _S133 * make_float2 (_S144);
        s_diff_uv_4 = _S145;
    }
    else
    {
        if((_S136.primal_0) <= 1.00000000317107685e-30f)
        {
            float2  _S146 = make_float2 (0.0f, 0.0f);
            uv_10 = make_float2 (2.0f, 0.0f);
            s_diff_uv_4 = _S146;
        }
        else
        {
            float _S147 = _S140.differential_0 * 0.5f;
            DiffPair_float_0 _S148;
            (&_S148)->primal_0 = 0.5f * _S140.primal_0;
            (&_S148)->differential_0 = _S147;
            DiffPair_float_0 _S149 = _d_sin_0(&_S148);
            float _S150 = 2.0f * _S149.primal_0;
            float _S151 = _S150 / _S136.primal_0;
            float2  _S152 = _S134 * make_float2 (_S151) + make_float2 ((_S149.differential_0 * 2.0f * _S136.primal_0 - _S150 * _S136.differential_0) / (_S136.primal_0 * _S136.primal_0)) * _S133;
            uv_10 = _S133 * make_float2 (_S151);
            s_diff_uv_4 = _S152;
        }
    }
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S153;
    (&_S153)->primal_0 = uv_10;
    (&_S153)->differential_0 = s_diff_uv_4;
    FixedArray<float, 1>  _S154 = dist_coeffs_6;
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S155 = s_fwd_DistNone_distort_0(&_S153, &_S154);
    float fx_3 = intrins_7.x;
    float fy_3 = intrins_7.y;
    float _S156 = _S155.differential_0.y * fy_3;
    *&(((&J_3)->rows + (int(0)))->x) = _S155.differential_0.x * fx_3;
    *&(((&J_3)->rows + (int(1)))->x) = _S156;
    float2  _S157 = make_float2 (0.0f, 1.0f);
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S158;
    (&_S158)->primal_0 = _S133;
    (&_S158)->differential_0 = _S157;
    DiffPair_float_0 _S159 = s_fwd_length_impl_0(&_S158);
    DiffPair_float_0 _S160;
    (&_S160)->primal_0 = _S159.primal_0;
    (&_S160)->differential_0 = _S159.differential_0;
    DiffPair_float_0 _S161;
    (&_S161)->primal_0 = _S137;
    (&_S161)->differential_0 = 0.0f;
    DiffPair_float_0 _S162 = _d_atan2_0(&_S160, &_S161);
    if((_S162.primal_0) < 0.00100000004749745f)
    {
        _S141 = _S137 > 0.0f;
    }
    else
    {
        _S141 = false;
    }
    if(_S141)
    {
        float _S163 = 0.375f * _S162.primal_0;
        float _S164 = 1.0f - _S163 * _S162.primal_0;
        float _S165 = _S164 / _S137;
        float2  _S166 = _S157 * make_float2 (_S165) + make_float2 (((0.0f - (_S162.differential_0 * 0.375f * _S162.primal_0 + _S162.differential_0 * _S163)) * _S137 - _S164 * 0.0f) / (_S137 * _S137)) * _S133;
        uv_10 = _S133 * make_float2 (_S165);
        s_diff_uv_4 = _S166;
    }
    else
    {
        if((_S159.primal_0) <= 1.00000000317107685e-30f)
        {
            float2  _S167 = make_float2 (0.0f, 0.0f);
            uv_10 = make_float2 (2.0f, 0.0f);
            s_diff_uv_4 = _S167;
        }
        else
        {
            float _S168 = _S162.differential_0 * 0.5f;
            DiffPair_float_0 _S169;
            (&_S169)->primal_0 = 0.5f * _S162.primal_0;
            (&_S169)->differential_0 = _S168;
            DiffPair_float_0 _S170 = _d_sin_0(&_S169);
            float _S171 = 2.0f * _S170.primal_0;
            float _S172 = _S171 / _S159.primal_0;
            float2  _S173 = _S157 * make_float2 (_S172) + make_float2 ((_S170.differential_0 * 2.0f * _S159.primal_0 - _S171 * _S159.differential_0) / (_S159.primal_0 * _S159.primal_0)) * _S133;
            uv_10 = _S133 * make_float2 (_S172);
            s_diff_uv_4 = _S173;
        }
    }
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S174;
    (&_S174)->primal_0 = uv_10;
    (&_S174)->differential_0 = s_diff_uv_4;
    FixedArray<float, 1>  _S175 = dist_coeffs_6;
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S176 = s_fwd_DistNone_distort_0(&_S174, &_S175);
    float _S177 = _S176.differential_0.y * fy_3;
    *&(((&J_3)->rows + (int(0)))->y) = _S176.differential_0.x * fx_3;
    *&(((&J_3)->rows + (int(1)))->y) = _S177;
    float2  _S178 = make_float2 (0.0f, 0.0f);
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S179;
    (&_S179)->primal_0 = _S133;
    (&_S179)->differential_0 = _S178;
    DiffPair_float_0 _S180 = s_fwd_length_impl_0(&_S179);
    DiffPair_float_0 _S181;
    (&_S181)->primal_0 = _S180.primal_0;
    (&_S181)->differential_0 = _S180.differential_0;
    DiffPair_float_0 _S182;
    (&_S182)->primal_0 = _S137;
    (&_S182)->differential_0 = 1.0f;
    DiffPair_float_0 _S183 = _d_atan2_0(&_S181, &_S182);
    if((_S183.primal_0) < 0.00100000004749745f)
    {
        _S141 = _S137 > 0.0f;
    }
    else
    {
        _S141 = false;
    }
    if(_S141)
    {
        float _S184 = 0.375f * _S183.primal_0;
        float _S185 = 1.0f - _S184 * _S183.primal_0;
        float _S186 = _S185 / _S137;
        float2  _S187 = _S178 * make_float2 (_S186) + make_float2 (((0.0f - (_S183.differential_0 * 0.375f * _S183.primal_0 + _S183.differential_0 * _S184)) * _S137 - _S185) / (_S137 * _S137)) * _S133;
        uv_10 = _S133 * make_float2 (_S186);
        s_diff_uv_4 = _S187;
    }
    else
    {
        if((_S180.primal_0) <= 1.00000000317107685e-30f)
        {
            uv_10 = make_float2 (2.0f, 0.0f);
            s_diff_uv_4 = _S178;
        }
        else
        {
            float _S188 = _S183.differential_0 * 0.5f;
            DiffPair_float_0 _S189;
            (&_S189)->primal_0 = 0.5f * _S183.primal_0;
            (&_S189)->differential_0 = _S188;
            DiffPair_float_0 _S190 = _d_sin_0(&_S189);
            float _S191 = 2.0f * _S190.primal_0;
            float _S192 = _S191 / _S180.primal_0;
            float2  _S193 = _S178 * make_float2 (_S192) + make_float2 ((_S190.differential_0 * 2.0f * _S180.primal_0 - _S191 * _S180.differential_0) / (_S180.primal_0 * _S180.primal_0)) * _S133;
            uv_10 = _S133 * make_float2 (_S192);
            s_diff_uv_4 = _S193;
        }
    }
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S194;
    (&_S194)->primal_0 = uv_10;
    (&_S194)->differential_0 = s_diff_uv_4;
    FixedArray<float, 1>  _S195 = dist_coeffs_6;
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S196 = s_fwd_DistNone_distort_0(&_S194, &_S195);
    float _S197 = _S196.differential_0.y * fy_3;
    *&(((&J_3)->rows + (int(0)))->z) = _S196.differential_0.x * fx_3;
    *&(((&J_3)->rows + (int(1)))->z) = _S197;
    return J_3;
}

inline __device__ float2  distort_point_none(float2  uv_11, int camera_model_0, FixedArray<float, 1>  dist_coeffs_7)
{
    float2  _S198;
    for(;;)
    {
        if(camera_model_0 == int(3))
        {
            _S198 = uv_11;
            break;
        }
        float k_0;
        if(camera_model_0 == int(1))
        {
            float r_5 = length_0(uv_11);
            float theta_2 = (F32_atan((r_5)));
            if(r_5 < 0.00100000004749745f)
            {
                k_0 = 1.0f - theta_2 * theta_2 / 6.0f;
            }
            else
            {
                k_0 = theta_2 / r_5;
            }
            _S198 = uv_11 * make_float2 (k_0);
        }
        else
        {
            if(camera_model_0 == int(2))
            {
                float r_6 = length_0(uv_11);
                float theta_3 = (F32_atan((r_6)));
                if(r_6 < 0.00100000004749745f)
                {
                    k_0 = 1.0f - theta_3 * theta_3 / 24.0f;
                }
                else
                {
                    k_0 = 2.0f * (F32_sin((0.5f * theta_3))) / r_6;
                }
                _S198 = uv_11 * make_float2 (k_0);
            }
            else
            {
                _S198 = uv_11;
            }
        }
        FixedArray<float, 1>  _S199 = dist_coeffs_7;
        float2  _S200 = DistNone_distort_0(_S198, &_S199);
        _S198 = _S200;
        break;
    }
    return _S198;
}

inline __device__ bool undistort_point_0(float2  uv_12, FixedArray<float, 1>  * dist_coeffs_8, int maxiter_0, float2  * uv_undist_0)
{
    *uv_undist_0 = uv_12;
    return true;
}

inline __device__ float2  DistOpenCV_distort_0(float2  uv_13, FixedArray<float, 4>  * coeffs_2)
{
    float u_0 = uv_13.x;
    float v_0 = uv_13.y;
    float r2_0 = u_0 * u_0 + v_0 * v_0;
    return uv_13 * make_float2 (1.0f + r2_0 * ((*coeffs_2)[int(0)] + r2_0 * (*coeffs_2)[int(1)])) + make_float2 (2.0f * (*coeffs_2)[int(2)] * u_0 * v_0 + (*coeffs_2)[int(3)] * (r2_0 + 2.0f * u_0 * u_0), 2.0f * (*coeffs_2)[int(3)] * u_0 * v_0 + (*coeffs_2)[int(2)] * (r2_0 + 2.0f * v_0 * v_0));
}

inline __device__ DiffPair_vectorx3Cfloatx2C2x3E_0 s_fwd_DistOpenCV_distort_0(DiffPair_vectorx3Cfloatx2C2x3E_0 * dpuv_1, FixedArray<float, 4>  * coeffs_3)
{
    float u_1 = dpuv_1->primal_0.x;
    float s_diff_u_0 = dpuv_1->differential_0.x;
    float v_1 = dpuv_1->primal_0.y;
    float s_diff_v_0 = dpuv_1->differential_0.y;
    float _S201 = s_diff_u_0 * u_1;
    float _S202 = s_diff_v_0 * v_1;
    float r2_1 = u_1 * u_1 + v_1 * v_1;
    float s_diff_r2_0 = _S201 + _S201 + (_S202 + _S202);
    float _S203 = (*coeffs_3)[int(0)] + r2_1 * (*coeffs_3)[int(1)];
    float radial_0 = 1.0f + r2_1 * _S203;
    float _S204 = 2.0f * (*coeffs_3)[int(2)];
    float _S205 = _S204 * u_1;
    float _S206 = 2.0f * u_1;
    float _S207 = 2.0f * (*coeffs_3)[int(3)];
    float _S208 = _S207 * u_1;
    float _S209 = 2.0f * v_1;
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S210 = { dpuv_1->primal_0 * make_float2 (radial_0) + make_float2 (_S205 * v_1 + (*coeffs_3)[int(3)] * (r2_1 + _S206 * u_1), _S208 * v_1 + (*coeffs_3)[int(2)] * (r2_1 + _S209 * v_1)), dpuv_1->differential_0 * make_float2 (radial_0) + make_float2 (s_diff_r2_0 * _S203 + s_diff_r2_0 * (*coeffs_3)[int(1)] * r2_1) * dpuv_1->primal_0 + make_float2 (s_diff_u_0 * _S204 * v_1 + s_diff_v_0 * _S205 + (s_diff_r2_0 + (s_diff_u_0 * 2.0f * u_1 + s_diff_u_0 * _S206)) * (*coeffs_3)[int(3)], s_diff_u_0 * _S207 * v_1 + s_diff_v_0 * _S208 + (s_diff_r2_0 + (s_diff_v_0 * 2.0f * v_1 + s_diff_v_0 * _S209)) * (*coeffs_3)[int(2)]) };
    return _S210;
}

inline __device__ bool undistort_point_1(float2  uv_14, FixedArray<float, 4>  * dist_coeffs_9, int maxiter_1, float2  * uv_undist_1)
{
    int i_5 = int(0);
    float2  q_0 = uv_14;
    for(;;)
    {
        if(i_5 < maxiter_1)
        {
        }
        else
        {
            break;
        }
        float2  _S211 = DistOpenCV_distort_0(q_0, dist_coeffs_9);
        float2  r_7 = _S211 - uv_14;
        float2  _S212 = make_float2 (1.0f, 0.0f);
        DiffPair_vectorx3Cfloatx2C2x3E_0 _S213;
        (&_S213)->primal_0 = q_0;
        (&_S213)->differential_0 = _S212;
        DiffPair_vectorx3Cfloatx2C2x3E_0 _S214 = s_fwd_DistOpenCV_distort_0(&_S213, dist_coeffs_9);
        float2  _S215 = make_float2 (0.0f, 1.0f);
        DiffPair_vectorx3Cfloatx2C2x3E_0 _S216;
        (&_S216)->primal_0 = q_0;
        (&_S216)->differential_0 = _S215;
        DiffPair_vectorx3Cfloatx2C2x3E_0 _S217 = s_fwd_DistOpenCV_distort_0(&_S216, dist_coeffs_9);
        Matrix<float, 2, 2>  _S218 = transpose_1(makeMatrix<float, 2, 2> (_S214.differential_0, _S217.differential_0));
        float inv_det_0 = 1.0f / (_S218.rows[int(0)].x * _S218.rows[int(1)].y - _S218.rows[int(0)].y * _S218.rows[int(1)].x);
        float _S219 = r_7.x;
        float _S220 = r_7.y;
        float2  q_1 = q_0 - make_float2 ((_S219 * _S218.rows[int(1)].y - _S220 * _S218.rows[int(0)].y) * inv_det_0, (- _S219 * _S218.rows[int(1)].x + _S220 * _S218.rows[int(0)].x) * inv_det_0);
        i_5 = i_5 + int(1);
        q_0 = q_1;
    }
    *uv_undist_1 = q_0;
    float2  _S221 = make_float2 (1.0f, 0.0f);
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S222;
    (&_S222)->primal_0 = q_0;
    (&_S222)->differential_0 = _S221;
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S223 = s_fwd_DistOpenCV_distort_0(&_S222, dist_coeffs_9);
    float2  _S224 = make_float2 (0.0f, 1.0f);
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S225;
    (&_S225)->primal_0 = q_0;
    (&_S225)->differential_0 = _S224;
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S226 = s_fwd_DistOpenCV_distort_0(&_S225, dist_coeffs_9);
    Matrix<float, 2, 2>  _S227 = transpose_1(makeMatrix<float, 2, 2> (_S223.differential_0, _S226.differential_0));
    float _S228 = (F32_min((determinant_0(_S227)), ((F32_min((_S227.rows[int(0)].x), (_S227.rows[int(1)].y))))));
    bool _S229;
    if(_S228 > 0.25f)
    {
        _S229 = _S228 < 4.0f;
    }
    else
    {
        _S229 = false;
    }
    if(_S229)
    {
        float2  _S230 = DistOpenCV_distort_0(q_0, dist_coeffs_9);
        _S229 = (dot_0(q_0, _S230)) >= 0.0f;
    }
    else
    {
        _S229 = false;
    }
    if(_S229)
    {
        float2  _S231 = DistOpenCV_distort_0(*uv_undist_1, dist_coeffs_9);
        _S229 = (length_0(_S231 - uv_14)) < 0.00999999977648258f;
    }
    else
    {
        _S229 = false;
    }
    return _S229;
}

inline __device__ float2  DistThinPrism_distort_0(float2  uv_15, FixedArray<float, 8>  * coeffs_4)
{
    float u_2 = uv_15.x;
    float v_2 = uv_15.y;
    float r2_2 = u_2 * u_2 + v_2 * v_2;
    return uv_15 * make_float2 (1.0f + r2_2 * ((*coeffs_4)[int(0)] + r2_2 * ((*coeffs_4)[int(1)] + r2_2 * ((*coeffs_4)[int(2)] + r2_2 * (*coeffs_4)[int(3)])))) + make_float2 (2.0f * (*coeffs_4)[int(4)] * u_2 * v_2 + (*coeffs_4)[int(5)] * (r2_2 + 2.0f * u_2 * u_2) + (*coeffs_4)[int(6)] * r2_2, 2.0f * (*coeffs_4)[int(5)] * u_2 * v_2 + (*coeffs_4)[int(4)] * (r2_2 + 2.0f * v_2 * v_2) + (*coeffs_4)[int(7)] * r2_2);
}

inline __device__ DiffPair_vectorx3Cfloatx2C2x3E_0 s_fwd_DistThinPrism_distort_0(DiffPair_vectorx3Cfloatx2C2x3E_0 * dpuv_2, FixedArray<float, 8>  * coeffs_5)
{
    float u_3 = dpuv_2->primal_0.x;
    float s_diff_u_1 = dpuv_2->differential_0.x;
    float v_3 = dpuv_2->primal_0.y;
    float s_diff_v_1 = dpuv_2->differential_0.y;
    float _S232 = s_diff_u_1 * u_3;
    float _S233 = s_diff_v_1 * v_3;
    float r2_3 = u_3 * u_3 + v_3 * v_3;
    float s_diff_r2_1 = _S232 + _S232 + (_S233 + _S233);
    float _S234 = (*coeffs_5)[int(2)] + r2_3 * (*coeffs_5)[int(3)];
    float _S235 = (*coeffs_5)[int(1)] + r2_3 * _S234;
    float _S236 = (*coeffs_5)[int(0)] + r2_3 * _S235;
    float radial_1 = 1.0f + r2_3 * _S236;
    float _S237 = 2.0f * (*coeffs_5)[int(4)];
    float _S238 = _S237 * u_3;
    float _S239 = 2.0f * u_3;
    float _S240 = 2.0f * (*coeffs_5)[int(5)];
    float _S241 = _S240 * u_3;
    float _S242 = 2.0f * v_3;
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S243 = { dpuv_2->primal_0 * make_float2 (radial_1) + make_float2 (_S238 * v_3 + (*coeffs_5)[int(5)] * (r2_3 + _S239 * u_3) + (*coeffs_5)[int(6)] * r2_3, _S241 * v_3 + (*coeffs_5)[int(4)] * (r2_3 + _S242 * v_3) + (*coeffs_5)[int(7)] * r2_3), dpuv_2->differential_0 * make_float2 (radial_1) + make_float2 (s_diff_r2_1 * _S236 + (s_diff_r2_1 * _S235 + (s_diff_r2_1 * _S234 + s_diff_r2_1 * (*coeffs_5)[int(3)] * r2_3) * r2_3) * r2_3) * dpuv_2->primal_0 + make_float2 (s_diff_u_1 * _S237 * v_3 + s_diff_v_1 * _S238 + (s_diff_r2_1 + (s_diff_u_1 * 2.0f * u_3 + s_diff_u_1 * _S239)) * (*coeffs_5)[int(5)] + s_diff_r2_1 * (*coeffs_5)[int(6)], s_diff_u_1 * _S240 * v_3 + s_diff_v_1 * _S241 + (s_diff_r2_1 + (s_diff_v_1 * 2.0f * v_3 + s_diff_v_1 * _S242)) * (*coeffs_5)[int(4)] + s_diff_r2_1 * (*coeffs_5)[int(7)]) };
    return _S243;
}

inline __device__ bool undistort_point_2(float2  uv_16, FixedArray<float, 8>  * dist_coeffs_10, int maxiter_2, float2  * uv_undist_2)
{
    int i_6 = int(0);
    float2  q_2 = uv_16;
    for(;;)
    {
        if(i_6 < maxiter_2)
        {
        }
        else
        {
            break;
        }
        float2  _S244 = DistThinPrism_distort_0(q_2, dist_coeffs_10);
        float2  r_8 = _S244 - uv_16;
        float2  _S245 = make_float2 (1.0f, 0.0f);
        DiffPair_vectorx3Cfloatx2C2x3E_0 _S246;
        (&_S246)->primal_0 = q_2;
        (&_S246)->differential_0 = _S245;
        DiffPair_vectorx3Cfloatx2C2x3E_0 _S247 = s_fwd_DistThinPrism_distort_0(&_S246, dist_coeffs_10);
        float2  _S248 = make_float2 (0.0f, 1.0f);
        DiffPair_vectorx3Cfloatx2C2x3E_0 _S249;
        (&_S249)->primal_0 = q_2;
        (&_S249)->differential_0 = _S248;
        DiffPair_vectorx3Cfloatx2C2x3E_0 _S250 = s_fwd_DistThinPrism_distort_0(&_S249, dist_coeffs_10);
        Matrix<float, 2, 2>  _S251 = transpose_1(makeMatrix<float, 2, 2> (_S247.differential_0, _S250.differential_0));
        float inv_det_1 = 1.0f / (_S251.rows[int(0)].x * _S251.rows[int(1)].y - _S251.rows[int(0)].y * _S251.rows[int(1)].x);
        float _S252 = r_8.x;
        float _S253 = r_8.y;
        float2  q_3 = q_2 - make_float2 ((_S252 * _S251.rows[int(1)].y - _S253 * _S251.rows[int(0)].y) * inv_det_1, (- _S252 * _S251.rows[int(1)].x + _S253 * _S251.rows[int(0)].x) * inv_det_1);
        i_6 = i_6 + int(1);
        q_2 = q_3;
    }
    *uv_undist_2 = q_2;
    float2  _S254 = make_float2 (1.0f, 0.0f);
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S255;
    (&_S255)->primal_0 = q_2;
    (&_S255)->differential_0 = _S254;
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S256 = s_fwd_DistThinPrism_distort_0(&_S255, dist_coeffs_10);
    float2  _S257 = make_float2 (0.0f, 1.0f);
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S258;
    (&_S258)->primal_0 = q_2;
    (&_S258)->differential_0 = _S257;
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S259 = s_fwd_DistThinPrism_distort_0(&_S258, dist_coeffs_10);
    Matrix<float, 2, 2>  _S260 = transpose_1(makeMatrix<float, 2, 2> (_S256.differential_0, _S259.differential_0));
    float _S261 = (F32_min((determinant_0(_S260)), ((F32_min((_S260.rows[int(0)].x), (_S260.rows[int(1)].y))))));
    bool _S262;
    if(_S261 > 0.25f)
    {
        _S262 = _S261 < 4.0f;
    }
    else
    {
        _S262 = false;
    }
    if(_S262)
    {
        float2  _S263 = DistThinPrism_distort_0(q_2, dist_coeffs_10);
        _S262 = (dot_0(q_2, _S263)) >= 0.0f;
    }
    else
    {
        _S262 = false;
    }
    if(_S262)
    {
        float2  _S264 = DistThinPrism_distort_0(*uv_undist_2, dist_coeffs_10);
        _S262 = (length_0(_S264 - uv_16)) < 0.00999999977648258f;
    }
    else
    {
        _S262 = false;
    }
    return _S262;
}

inline __device__ bool undistort_point_none(float2  uv_17, int camera_model_1, FixedArray<float, 1>  dist_coeffs_11, float2  * uv_undist_3)
{
    bool _S265;
    for(;;)
    {
        *uv_undist_3 = make_float2 (0.0f);
        if(camera_model_1 == int(3))
        {
            float lon_0 = uv_17.x;
            float lat_0 = uv_17.y;
            float cl_0 = (F32_cos((lat_0)));
            *uv_undist_3 = make_float2 (cl_0 * (F32_sin((lon_0))), (F32_sin((lat_0)))) / make_float2 ((F32_max((cl_0 * (F32_cos((lon_0)))), (9.999999960041972e-13f))));
            _S265 = true;
            break;
        }
        FixedArray<float, 1>  _S266 = dist_coeffs_11;
        float2  uv_u_0;
        bool _S267 = undistort_point_0(uv_17, &_S266, int(8), &uv_u_0);
        if(!_S267)
        {
            _S265 = false;
            break;
        }
        float2  _S268 = uv_u_0;
        float3  raydir_0;
        if(camera_model_1 == int(1))
        {
            float r_9 = length_0(_S268);
            float s_0;
            if(r_9 < 0.00100000004749745f)
            {
                s_0 = 1.0f - r_9 * r_9 / 6.0f;
            }
            else
            {
                s_0 = (F32_sin((r_9))) / r_9;
            }
            raydir_0 = make_float3 ((_S268 * make_float2 (s_0)).x, (_S268 * make_float2 (s_0)).y, (F32_cos((r_9))));
        }
        else
        {
            if(camera_model_1 == int(2))
            {
                float r_10 = length_0(_S268);
                raydir_0 = make_float3 ((_S268 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_10 * r_10)))))))).x, (_S268 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_10 * r_10)))))))).y, 1.0f - 0.5f * r_10 * r_10);
            }
            else
            {
                raydir_0 = make_float3 (_S268.x, _S268.y, 1.0f);
            }
        }
        *uv_undist_3 = float2 {raydir_0.x, raydir_0.y} / make_float2 ((F32_max((raydir_0.z), (9.999999960041972e-13f))));
        _S265 = true;
        break;
    }
    return _S265;
}

inline __device__ bool unproject_point_none(float2  uv_18, int camera_model_2, FixedArray<float, 1>  dist_coeffs_12, float3  * raydir_1)
{
    bool _S269;
    for(;;)
    {
        if(camera_model_2 == int(4))
        {
            *raydir_1 = make_float3 (0.0f, 0.0f, 1.0f);
            _S269 = true;
            break;
        }
        int3  _S270 = make_int3 (int(0));
        float3  _S271 = make_float3 ((float)_S270.x, (float)_S270.y, (float)_S270.z);
        *raydir_1 = _S271;
        if(camera_model_2 == int(3))
        {
            float lon_1 = uv_18.x;
            float lat_1 = uv_18.y;
            float cl_1 = (F32_cos((lat_1)));
            *raydir_1 = make_float3 (cl_1 * (F32_sin((lon_1))), (F32_sin((lat_1))), cl_1 * (F32_cos((lon_1))));
            _S269 = true;
            break;
        }
        FixedArray<float, 1>  _S272 = dist_coeffs_12;
        float2  uv_u_1;
        bool _S273 = undistort_point_0(uv_18, &_S272, int(8), &uv_u_1);
        if(!_S273)
        {
            _S269 = false;
            break;
        }
        float2  _S274 = uv_u_1;
        if(camera_model_2 == int(1))
        {
            float r_11 = length_0(_S274);
            float s_1;
            if(r_11 < 0.00100000004749745f)
            {
                s_1 = 1.0f - r_11 * r_11 / 6.0f;
            }
            else
            {
                s_1 = (F32_sin((r_11))) / r_11;
            }
            *raydir_1 = make_float3 ((_S274 * make_float2 (s_1)).x, (_S274 * make_float2 (s_1)).y, (F32_cos((r_11))));
        }
        else
        {
            if(camera_model_2 == int(2))
            {
                float r_12 = length_0(_S274);
                *raydir_1 = make_float3 ((_S274 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_12 * r_12)))))))).x, (_S274 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_12 * r_12)))))))).y, 1.0f - 0.5f * r_12 * r_12);
            }
            else
            {
                *raydir_1 = make_float3 (_S274.x, _S274.y, 1.0f);
            }
        }
        _S269 = true;
        break;
    }
    return _S269;
}

inline __device__ float3  normalize_0(float3  x_13)
{
    return x_13 / make_float3 (length_1(x_13));
}

inline __device__ float4  normalize_1(float4  x_14)
{
    return x_14 / make_float4 (length_2(x_14));
}

inline __device__ bool generate_ray_none(float2  uv_19, int camera_model_3, FixedArray<float, 1>  dist_coeffs_13, float3  * raydir_2)
{
    bool _S275;
    for(;;)
    {
        if(camera_model_3 == int(4))
        {
            *raydir_2 = make_float3 (0.0f, 0.0f, 1.0f);
            _S275 = true;
            break;
        }
        if(camera_model_3 == int(3))
        {
            float _S276 = uv_19.x;
            if((F32_abs((_S276))) > 3.14159274101257324f)
            {
                _S275 = true;
            }
            else
            {
                _S275 = (F32_abs((uv_19.y))) > 1.57079637050628662f;
            }
            if(_S275)
            {
                int3  _S277 = make_int3 (int(0));
                float3  _S278 = make_float3 ((float)_S277.x, (float)_S277.y, (float)_S277.z);
                *raydir_2 = _S278;
                _S275 = false;
                break;
            }
            float lat_2 = uv_19.y;
            float cl_2 = (F32_cos((lat_2)));
            *raydir_2 = make_float3 (cl_2 * (F32_sin((_S276))), (F32_sin((lat_2))), cl_2 * (F32_cos((_S276))));
            _S275 = true;
            break;
        }
        FixedArray<float, 1>  _S279 = dist_coeffs_13;
        float2  uv_u_2;
        bool _S280 = undistort_point_0(uv_19, &_S279, int(8), &uv_u_2);
        if(!_S280)
        {
            int3  _S281 = make_int3 (int(0));
            float3  _S282 = make_float3 ((float)_S281.x, (float)_S281.y, (float)_S281.z);
            *raydir_2 = _S282;
            _S275 = false;
            break;
        }
        float2  _S283 = uv_u_2;
        if(camera_model_3 == int(1))
        {
            float r_13 = length_0(_S283);
            if(r_13 >= 3.14159274101257324f)
            {
                int3  _S284 = make_int3 (int(0));
                float3  _S285 = make_float3 ((float)_S284.x, (float)_S284.y, (float)_S284.z);
                *raydir_2 = _S285;
                _S275 = false;
                break;
            }
            float s_2;
            if(r_13 < 0.00100000004749745f)
            {
                s_2 = 1.0f - r_13 * r_13 / 6.0f;
            }
            else
            {
                s_2 = (F32_sin((r_13))) / r_13;
            }
            *raydir_2 = make_float3 ((_S283 * make_float2 (s_2)).x, (_S283 * make_float2 (s_2)).y, (F32_cos((r_13))));
        }
        else
        {
            if(camera_model_3 == int(2))
            {
                float r_14 = length_0(_S283);
                if(r_14 >= 2.0f)
                {
                    int3  _S286 = make_int3 (int(0));
                    float3  _S287 = make_float3 ((float)_S286.x, (float)_S286.y, (float)_S286.z);
                    *raydir_2 = _S287;
                    _S275 = false;
                    break;
                }
                *raydir_2 = make_float3 ((_S283 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_14 * r_14)))))))).x, (_S283 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_14 * r_14)))))))).y, 1.0f - 0.5f * r_14 * r_14);
            }
            else
            {
                *raydir_2 = make_float3 (_S283.x, _S283.y, 1.0f);
            }
        }
        *raydir_2 = normalize_0(*raydir_2);
        _S275 = true;
        break;
    }
    return _S275;
}

inline __device__ void _d_cross_0(DiffPair_vectorx3Cfloatx2C3x3E_0 * a_0, DiffPair_vectorx3Cfloatx2C3x3E_0 * b_0, float3  dOut_4)
{
    float _S288 = dOut_4.y;
    float _S289 = dOut_4.z;
    float _S290 = dOut_4.x;
    float _S291 = (*a_0).primal_0.z * _S288 + - (*a_0).primal_0.y * _S289;
    float _S292 = - (*a_0).primal_0.z * _S290 + (*a_0).primal_0.x * _S289;
    float _S293 = (*a_0).primal_0.y * _S290 + - (*a_0).primal_0.x * _S288;
    float3  _S294 = make_float3 (- (*b_0).primal_0.z * _S288 + (*b_0).primal_0.y * _S289, (*b_0).primal_0.z * _S290 + - (*b_0).primal_0.x * _S289, - (*b_0).primal_0.y * _S290 + (*b_0).primal_0.x * _S288);
    a_0->primal_0 = (*a_0).primal_0;
    a_0->differential_0 = _S294;
    float3  _S295 = make_float3 (_S291, _S292, _S293);
    b_0->primal_0 = (*b_0).primal_0;
    b_0->differential_0 = _S295;
    return;
}

inline __device__ float3  cross_0(float3  left_4, float3  right_4)
{
    float _S296 = left_4.y;
    float _S297 = right_4.z;
    float _S298 = left_4.z;
    float _S299 = right_4.y;
    float _S300 = right_4.x;
    float _S301 = left_4.x;
    return make_float3 (_S296 * _S297 - _S298 * _S299, _S298 * _S300 - _S301 * _S297, _S301 * _S299 - _S296 * _S300);
}

inline __device__ void _d_rsqrt_0(DiffPair_float_0 * dpx_6, float dOut_5)
{
    float _S302 = -0.5f / ((*dpx_6).primal_0 * (F32_sqrt(((*dpx_6).primal_0)))) * dOut_5;
    dpx_6->primal_0 = (*dpx_6).primal_0;
    dpx_6->differential_0 = _S302;
    return;
}

inline __device__ bool pixel_rect_quad_0(int camera_model_4, float4  intrins_8, FixedArray<float, 1>  * dist_coeffs_14, float2  lo_0, float2  hi_0, float3  * q0_0, float3  * q1_0, float3  * q2_0, float3  * q3_0)
{
    bool ok_0;
    float s_3;
    float2  _S303;
    float2  _S304;
    float3  * _S305;
    bool _S306;
    float3  _S307 = make_float3 (0.0f);
    *q0_0 = _S307;
    *q1_0 = _S307;
    *q2_0 = *q0_0;
    *q3_0 = *q0_0;
    float2  _S308 = make_float2 (hi_0.x, lo_0.y);
    float2  _S309 = make_float2 (lo_0.x, hi_0.y);
    FixedArray<float3 , 4>  r_15;
    FixedArray<float3 , 4>  n_0;
    for(;;)
    {
        float2  _S310 = float2 {intrins_8.z, intrins_8.w};
        _S303 = _S310;
        float2  _S311 = lo_0 - _S310;
        float2  _S312 = float2 {intrins_8.x, intrins_8.y};
        _S304 = _S312;
        float2  _S313 = _S311 / _S312;
        _S305 = &r_15[int(0)];
        for(;;)
        {
            bool _S314 = camera_model_4 == int(4);
            _S306 = _S314;
            if(_S314)
            {
                r_15[int(0)] = make_float3 (0.0f, 0.0f, 1.0f);
                ok_0 = true;
                break;
            }
            if(camera_model_4 == int(3))
            {
                float _S315 = _S313.x;
                if((F32_abs((_S315))) > 3.14159274101257324f)
                {
                    ok_0 = true;
                }
                else
                {
                    ok_0 = (F32_abs((_S313.y))) > 1.57079637050628662f;
                }
                if(ok_0)
                {
                    int3  _S316 = make_int3 (int(0));
                    float3  _S317 = make_float3 ((float)_S316.x, (float)_S316.y, (float)_S316.z);
                    r_15[int(0)] = _S317;
                    ok_0 = false;
                    break;
                }
                float lat_3 = _S313.y;
                float cl_3 = (F32_cos((lat_3)));
                r_15[int(0)] = make_float3 (cl_3 * (F32_sin((_S315))), (F32_sin((lat_3))), cl_3 * (F32_cos((_S315))));
                ok_0 = true;
                break;
            }
            float2  uv_u_3;
            bool _S318 = undistort_point_0(_S313, dist_coeffs_14, int(8), &uv_u_3);
            if(!_S318)
            {
                int3  _S319 = make_int3 (int(0));
                float3  _S320 = make_float3 ((float)_S319.x, (float)_S319.y, (float)_S319.z);
                r_15[int(0)] = _S320;
                ok_0 = false;
                break;
            }
            float2  _S321 = uv_u_3;
            if(camera_model_4 == int(1))
            {
                float r_16 = length_0(_S321);
                if(r_16 >= 3.14159274101257324f)
                {
                    int3  _S322 = make_int3 (int(0));
                    float3  _S323 = make_float3 ((float)_S322.x, (float)_S322.y, (float)_S322.z);
                    r_15[int(0)] = _S323;
                    ok_0 = false;
                    break;
                }
                if(r_16 < 0.00100000004749745f)
                {
                    s_3 = 1.0f - r_16 * r_16 / 6.0f;
                }
                else
                {
                    s_3 = (F32_sin((r_16))) / r_16;
                }
                r_15[int(0)] = make_float3 ((_S321 * make_float2 (s_3)).x, (_S321 * make_float2 (s_3)).y, (F32_cos((r_16))));
            }
            else
            {
                if(camera_model_4 == int(2))
                {
                    float r_17 = length_0(_S321);
                    if(r_17 >= 2.0f)
                    {
                        int3  _S324 = make_int3 (int(0));
                        float3  _S325 = make_float3 ((float)_S324.x, (float)_S324.y, (float)_S324.z);
                        r_15[int(0)] = _S325;
                        ok_0 = false;
                        break;
                    }
                    r_15[int(0)] = make_float3 ((_S321 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_17 * r_17)))))))).x, (_S321 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_17 * r_17)))))))).y, 1.0f - 0.5f * r_17 * r_17);
                }
                else
                {
                    r_15[int(0)] = make_float3 (_S321.x, _S321.y, 1.0f);
                }
            }
            r_15[int(0)] = normalize_0(r_15[int(0)]);
            ok_0 = true;
            break;
        }
        if(ok_0)
        {
            float2  _S326 = (_S308 - _S310) / _S312;
            for(;;)
            {
                if(_S306)
                {
                    r_15[int(1)] = make_float3 (0.0f, 0.0f, 1.0f);
                    ok_0 = true;
                    break;
                }
                if(camera_model_4 == int(3))
                {
                    float _S327 = _S326.x;
                    if((F32_abs((_S327))) > 3.14159274101257324f)
                    {
                        ok_0 = true;
                    }
                    else
                    {
                        ok_0 = (F32_abs((_S326.y))) > 1.57079637050628662f;
                    }
                    if(ok_0)
                    {
                        int3  _S328 = make_int3 (int(0));
                        float3  _S329 = make_float3 ((float)_S328.x, (float)_S328.y, (float)_S328.z);
                        r_15[int(1)] = _S329;
                        ok_0 = false;
                        break;
                    }
                    float lat_4 = _S326.y;
                    float cl_4 = (F32_cos((lat_4)));
                    r_15[int(1)] = make_float3 (cl_4 * (F32_sin((_S327))), (F32_sin((lat_4))), cl_4 * (F32_cos((_S327))));
                    ok_0 = true;
                    break;
                }
                float2  uv_u_4;
                bool _S330 = undistort_point_0(_S326, dist_coeffs_14, int(8), &uv_u_4);
                if(!_S330)
                {
                    int3  _S331 = make_int3 (int(0));
                    float3  _S332 = make_float3 ((float)_S331.x, (float)_S331.y, (float)_S331.z);
                    r_15[int(1)] = _S332;
                    ok_0 = false;
                    break;
                }
                float2  _S333 = uv_u_4;
                if(camera_model_4 == int(1))
                {
                    float r_18 = length_0(_S333);
                    if(r_18 >= 3.14159274101257324f)
                    {
                        int3  _S334 = make_int3 (int(0));
                        float3  _S335 = make_float3 ((float)_S334.x, (float)_S334.y, (float)_S334.z);
                        r_15[int(1)] = _S335;
                        ok_0 = false;
                        break;
                    }
                    if(r_18 < 0.00100000004749745f)
                    {
                        s_3 = 1.0f - r_18 * r_18 / 6.0f;
                    }
                    else
                    {
                        s_3 = (F32_sin((r_18))) / r_18;
                    }
                    r_15[int(1)] = make_float3 ((_S333 * make_float2 (s_3)).x, (_S333 * make_float2 (s_3)).y, (F32_cos((r_18))));
                }
                else
                {
                    if(camera_model_4 == int(2))
                    {
                        float r_19 = length_0(_S333);
                        if(r_19 >= 2.0f)
                        {
                            int3  _S336 = make_int3 (int(0));
                            float3  _S337 = make_float3 ((float)_S336.x, (float)_S336.y, (float)_S336.z);
                            r_15[int(1)] = _S337;
                            ok_0 = false;
                            break;
                        }
                        r_15[int(1)] = make_float3 ((_S333 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_19 * r_19)))))))).x, (_S333 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_19 * r_19)))))))).y, 1.0f - 0.5f * r_19 * r_19);
                    }
                    else
                    {
                        r_15[int(1)] = make_float3 (_S333.x, _S333.y, 1.0f);
                    }
                }
                r_15[int(1)] = normalize_0(r_15[int(1)]);
                ok_0 = true;
                break;
            }
        }
        else
        {
            ok_0 = false;
        }
        if(ok_0)
        {
            float2  _S338 = (hi_0 - _S310) / _S312;
            for(;;)
            {
                if(_S306)
                {
                    r_15[int(2)] = make_float3 (0.0f, 0.0f, 1.0f);
                    ok_0 = true;
                    break;
                }
                if(camera_model_4 == int(3))
                {
                    float _S339 = _S338.x;
                    if((F32_abs((_S339))) > 3.14159274101257324f)
                    {
                        ok_0 = true;
                    }
                    else
                    {
                        ok_0 = (F32_abs((_S338.y))) > 1.57079637050628662f;
                    }
                    if(ok_0)
                    {
                        int3  _S340 = make_int3 (int(0));
                        float3  _S341 = make_float3 ((float)_S340.x, (float)_S340.y, (float)_S340.z);
                        r_15[int(2)] = _S341;
                        ok_0 = false;
                        break;
                    }
                    float lat_5 = _S338.y;
                    float cl_5 = (F32_cos((lat_5)));
                    r_15[int(2)] = make_float3 (cl_5 * (F32_sin((_S339))), (F32_sin((lat_5))), cl_5 * (F32_cos((_S339))));
                    ok_0 = true;
                    break;
                }
                float2  uv_u_5;
                bool _S342 = undistort_point_0(_S338, dist_coeffs_14, int(8), &uv_u_5);
                if(!_S342)
                {
                    int3  _S343 = make_int3 (int(0));
                    float3  _S344 = make_float3 ((float)_S343.x, (float)_S343.y, (float)_S343.z);
                    r_15[int(2)] = _S344;
                    ok_0 = false;
                    break;
                }
                float2  _S345 = uv_u_5;
                if(camera_model_4 == int(1))
                {
                    float r_20 = length_0(_S345);
                    if(r_20 >= 3.14159274101257324f)
                    {
                        int3  _S346 = make_int3 (int(0));
                        float3  _S347 = make_float3 ((float)_S346.x, (float)_S346.y, (float)_S346.z);
                        r_15[int(2)] = _S347;
                        ok_0 = false;
                        break;
                    }
                    if(r_20 < 0.00100000004749745f)
                    {
                        s_3 = 1.0f - r_20 * r_20 / 6.0f;
                    }
                    else
                    {
                        s_3 = (F32_sin((r_20))) / r_20;
                    }
                    r_15[int(2)] = make_float3 ((_S345 * make_float2 (s_3)).x, (_S345 * make_float2 (s_3)).y, (F32_cos((r_20))));
                }
                else
                {
                    if(camera_model_4 == int(2))
                    {
                        float r_21 = length_0(_S345);
                        if(r_21 >= 2.0f)
                        {
                            int3  _S348 = make_int3 (int(0));
                            float3  _S349 = make_float3 ((float)_S348.x, (float)_S348.y, (float)_S348.z);
                            r_15[int(2)] = _S349;
                            ok_0 = false;
                            break;
                        }
                        r_15[int(2)] = make_float3 ((_S345 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_21 * r_21)))))))).x, (_S345 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_21 * r_21)))))))).y, 1.0f - 0.5f * r_21 * r_21);
                    }
                    else
                    {
                        r_15[int(2)] = make_float3 (_S345.x, _S345.y, 1.0f);
                    }
                }
                r_15[int(2)] = normalize_0(r_15[int(2)]);
                ok_0 = true;
                break;
            }
        }
        else
        {
            ok_0 = false;
        }
        if(ok_0)
        {
            float2  _S350 = (_S309 - _S310) / _S312;
            for(;;)
            {
                if(_S306)
                {
                    r_15[int(3)] = make_float3 (0.0f, 0.0f, 1.0f);
                    ok_0 = true;
                    break;
                }
                if(camera_model_4 == int(3))
                {
                    float _S351 = _S350.x;
                    if((F32_abs((_S351))) > 3.14159274101257324f)
                    {
                        ok_0 = true;
                    }
                    else
                    {
                        ok_0 = (F32_abs((_S350.y))) > 1.57079637050628662f;
                    }
                    if(ok_0)
                    {
                        int3  _S352 = make_int3 (int(0));
                        float3  _S353 = make_float3 ((float)_S352.x, (float)_S352.y, (float)_S352.z);
                        r_15[int(3)] = _S353;
                        ok_0 = false;
                        break;
                    }
                    float lat_6 = _S350.y;
                    float cl_6 = (F32_cos((lat_6)));
                    r_15[int(3)] = make_float3 (cl_6 * (F32_sin((_S351))), (F32_sin((lat_6))), cl_6 * (F32_cos((_S351))));
                    ok_0 = true;
                    break;
                }
                float2  uv_u_6;
                bool _S354 = undistort_point_0(_S350, dist_coeffs_14, int(8), &uv_u_6);
                if(!_S354)
                {
                    int3  _S355 = make_int3 (int(0));
                    float3  _S356 = make_float3 ((float)_S355.x, (float)_S355.y, (float)_S355.z);
                    r_15[int(3)] = _S356;
                    ok_0 = false;
                    break;
                }
                float2  _S357 = uv_u_6;
                if(camera_model_4 == int(1))
                {
                    float r_22 = length_0(_S357);
                    if(r_22 >= 3.14159274101257324f)
                    {
                        int3  _S358 = make_int3 (int(0));
                        float3  _S359 = make_float3 ((float)_S358.x, (float)_S358.y, (float)_S358.z);
                        r_15[int(3)] = _S359;
                        ok_0 = false;
                        break;
                    }
                    if(r_22 < 0.00100000004749745f)
                    {
                        s_3 = 1.0f - r_22 * r_22 / 6.0f;
                    }
                    else
                    {
                        s_3 = (F32_sin((r_22))) / r_22;
                    }
                    r_15[int(3)] = make_float3 ((_S357 * make_float2 (s_3)).x, (_S357 * make_float2 (s_3)).y, (F32_cos((r_22))));
                }
                else
                {
                    if(camera_model_4 == int(2))
                    {
                        float r_23 = length_0(_S357);
                        if(r_23 >= 2.0f)
                        {
                            int3  _S360 = make_int3 (int(0));
                            float3  _S361 = make_float3 ((float)_S360.x, (float)_S360.y, (float)_S360.z);
                            r_15[int(3)] = _S361;
                            ok_0 = false;
                            break;
                        }
                        r_15[int(3)] = make_float3 ((_S357 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_23 * r_23)))))))).x, (_S357 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_23 * r_23)))))))).y, 1.0f - 0.5f * r_23 * r_23);
                    }
                    else
                    {
                        r_15[int(3)] = make_float3 (_S357.x, _S357.y, 1.0f);
                    }
                }
                r_15[int(3)] = normalize_0(r_15[int(3)]);
                ok_0 = true;
                break;
            }
        }
        else
        {
            ok_0 = false;
        }
        break;
    }
    if(ok_0)
    {
        ok_0 = (dot_1(*_S305, r_15[int(2)])) > 0.5f;
    }
    else
    {
        ok_0 = false;
    }
    if(ok_0)
    {
        ok_0 = (dot_1(r_15[int(1)], r_15[int(3)])) > 0.5f;
    }
    else
    {
        ok_0 = false;
    }
    float3  mid_0;
    if(ok_0)
    {
        float2  _S362 = (make_float2 (0.5f) * (lo_0 + _S308) - _S303) / _S304;
        for(;;)
        {
            if(_S306)
            {
                float3  _S363 = make_float3 (0.0f, 0.0f, 1.0f);
                ok_0 = true;
                mid_0 = _S363;
                break;
            }
            if(camera_model_4 == int(3))
            {
                float _S364 = _S362.x;
                if((F32_abs((_S364))) > 3.14159274101257324f)
                {
                    ok_0 = true;
                }
                else
                {
                    ok_0 = (F32_abs((_S362.y))) > 1.57079637050628662f;
                }
                if(ok_0)
                {
                    int3  _S365 = make_int3 (int(0));
                    float3  _S366 = make_float3 ((float)_S365.x, (float)_S365.y, (float)_S365.z);
                    ok_0 = false;
                    mid_0 = _S366;
                    break;
                }
                float lat_7 = _S362.y;
                float cl_7 = (F32_cos((lat_7)));
                float3  _S367 = make_float3 (cl_7 * (F32_sin((_S364))), (F32_sin((lat_7))), cl_7 * (F32_cos((_S364))));
                ok_0 = true;
                mid_0 = _S367;
                break;
            }
            float2  uv_u_7;
            bool _S368 = undistort_point_0(_S362, dist_coeffs_14, int(8), &uv_u_7);
            if(!_S368)
            {
                int3  _S369 = make_int3 (int(0));
                float3  _S370 = make_float3 ((float)_S369.x, (float)_S369.y, (float)_S369.z);
                ok_0 = false;
                mid_0 = _S370;
                break;
            }
            float2  _S371 = uv_u_7;
            if(camera_model_4 == int(1))
            {
                float r_24 = length_0(_S371);
                if(r_24 >= 3.14159274101257324f)
                {
                    int3  _S372 = make_int3 (int(0));
                    float3  _S373 = make_float3 ((float)_S372.x, (float)_S372.y, (float)_S372.z);
                    ok_0 = false;
                    mid_0 = _S373;
                    break;
                }
                if(r_24 < 0.00100000004749745f)
                {
                    s_3 = 1.0f - r_24 * r_24 / 6.0f;
                }
                else
                {
                    s_3 = (F32_sin((r_24))) / r_24;
                }
                mid_0 = make_float3 ((_S371 * make_float2 (s_3)).x, (_S371 * make_float2 (s_3)).y, (F32_cos((r_24))));
            }
            else
            {
                if(camera_model_4 == int(2))
                {
                    float r_25 = length_0(_S371);
                    if(r_25 >= 2.0f)
                    {
                        int3  _S374 = make_int3 (int(0));
                        float3  _S375 = make_float3 ((float)_S374.x, (float)_S374.y, (float)_S374.z);
                        ok_0 = false;
                        mid_0 = _S375;
                        break;
                    }
                    mid_0 = make_float3 ((_S371 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_25 * r_25)))))))).x, (_S371 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_25 * r_25)))))))).y, 1.0f - 0.5f * r_25 * r_25);
                }
                else
                {
                    mid_0 = make_float3 (_S371.x, _S371.y, 1.0f);
                }
            }
            float3  _S376 = normalize_0(mid_0);
            ok_0 = true;
            mid_0 = _S376;
            break;
        }
    }
    else
    {
        ok_0 = false;
    }
    float3  along_0 = r_15[int(1)] - *_S305;
    float3  _S377 = cross_0(*_S305, along_0);
    n_0[int(0)] = _S377;
    float3  chord_0 = normalize_0(*_S305 + r_15[int(1)]);
    if((dot_1(_S377, mid_0)) < 0.0f)
    {
        n_0[int(0)] = cross_0(mid_0 + (mid_0 - chord_0), along_0);
    }
    if(ok_0)
    {
        float2  _S378 = (make_float2 (0.5f) * (_S308 + hi_0) - _S303) / _S304;
        for(;;)
        {
            if(_S306)
            {
                float3  _S379 = make_float3 (0.0f, 0.0f, 1.0f);
                ok_0 = true;
                mid_0 = _S379;
                break;
            }
            if(camera_model_4 == int(3))
            {
                float _S380 = _S378.x;
                if((F32_abs((_S380))) > 3.14159274101257324f)
                {
                    ok_0 = true;
                }
                else
                {
                    ok_0 = (F32_abs((_S378.y))) > 1.57079637050628662f;
                }
                if(ok_0)
                {
                    int3  _S381 = make_int3 (int(0));
                    float3  _S382 = make_float3 ((float)_S381.x, (float)_S381.y, (float)_S381.z);
                    ok_0 = false;
                    mid_0 = _S382;
                    break;
                }
                float lat_8 = _S378.y;
                float cl_8 = (F32_cos((lat_8)));
                float3  _S383 = make_float3 (cl_8 * (F32_sin((_S380))), (F32_sin((lat_8))), cl_8 * (F32_cos((_S380))));
                ok_0 = true;
                mid_0 = _S383;
                break;
            }
            float2  uv_u_8;
            bool _S384 = undistort_point_0(_S378, dist_coeffs_14, int(8), &uv_u_8);
            if(!_S384)
            {
                int3  _S385 = make_int3 (int(0));
                float3  _S386 = make_float3 ((float)_S385.x, (float)_S385.y, (float)_S385.z);
                ok_0 = false;
                mid_0 = _S386;
                break;
            }
            float2  _S387 = uv_u_8;
            if(camera_model_4 == int(1))
            {
                float r_26 = length_0(_S387);
                if(r_26 >= 3.14159274101257324f)
                {
                    int3  _S388 = make_int3 (int(0));
                    float3  _S389 = make_float3 ((float)_S388.x, (float)_S388.y, (float)_S388.z);
                    ok_0 = false;
                    mid_0 = _S389;
                    break;
                }
                if(r_26 < 0.00100000004749745f)
                {
                    s_3 = 1.0f - r_26 * r_26 / 6.0f;
                }
                else
                {
                    s_3 = (F32_sin((r_26))) / r_26;
                }
                mid_0 = make_float3 ((_S387 * make_float2 (s_3)).x, (_S387 * make_float2 (s_3)).y, (F32_cos((r_26))));
            }
            else
            {
                if(camera_model_4 == int(2))
                {
                    float r_27 = length_0(_S387);
                    if(r_27 >= 2.0f)
                    {
                        int3  _S390 = make_int3 (int(0));
                        float3  _S391 = make_float3 ((float)_S390.x, (float)_S390.y, (float)_S390.z);
                        ok_0 = false;
                        mid_0 = _S391;
                        break;
                    }
                    mid_0 = make_float3 ((_S387 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_27 * r_27)))))))).x, (_S387 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_27 * r_27)))))))).y, 1.0f - 0.5f * r_27 * r_27);
                }
                else
                {
                    mid_0 = make_float3 (_S387.x, _S387.y, 1.0f);
                }
            }
            float3  _S392 = normalize_0(mid_0);
            ok_0 = true;
            mid_0 = _S392;
            break;
        }
    }
    else
    {
        ok_0 = false;
    }
    float3  along_1 = r_15[int(2)] - r_15[int(1)];
    float3  _S393 = cross_0(r_15[int(1)], along_1);
    n_0[int(1)] = _S393;
    float3  chord_1 = normalize_0(r_15[int(1)] + r_15[int(2)]);
    if((dot_1(_S393, mid_0)) < 0.0f)
    {
        n_0[int(1)] = cross_0(mid_0 + (mid_0 - chord_1), along_1);
    }
    if(ok_0)
    {
        float2  _S394 = (make_float2 (0.5f) * (hi_0 + _S309) - _S303) / _S304;
        for(;;)
        {
            if(_S306)
            {
                float3  _S395 = make_float3 (0.0f, 0.0f, 1.0f);
                ok_0 = true;
                mid_0 = _S395;
                break;
            }
            if(camera_model_4 == int(3))
            {
                float _S396 = _S394.x;
                if((F32_abs((_S396))) > 3.14159274101257324f)
                {
                    ok_0 = true;
                }
                else
                {
                    ok_0 = (F32_abs((_S394.y))) > 1.57079637050628662f;
                }
                if(ok_0)
                {
                    int3  _S397 = make_int3 (int(0));
                    float3  _S398 = make_float3 ((float)_S397.x, (float)_S397.y, (float)_S397.z);
                    ok_0 = false;
                    mid_0 = _S398;
                    break;
                }
                float lat_9 = _S394.y;
                float cl_9 = (F32_cos((lat_9)));
                float3  _S399 = make_float3 (cl_9 * (F32_sin((_S396))), (F32_sin((lat_9))), cl_9 * (F32_cos((_S396))));
                ok_0 = true;
                mid_0 = _S399;
                break;
            }
            float2  uv_u_9;
            bool _S400 = undistort_point_0(_S394, dist_coeffs_14, int(8), &uv_u_9);
            if(!_S400)
            {
                int3  _S401 = make_int3 (int(0));
                float3  _S402 = make_float3 ((float)_S401.x, (float)_S401.y, (float)_S401.z);
                ok_0 = false;
                mid_0 = _S402;
                break;
            }
            float2  _S403 = uv_u_9;
            if(camera_model_4 == int(1))
            {
                float r_28 = length_0(_S403);
                if(r_28 >= 3.14159274101257324f)
                {
                    int3  _S404 = make_int3 (int(0));
                    float3  _S405 = make_float3 ((float)_S404.x, (float)_S404.y, (float)_S404.z);
                    ok_0 = false;
                    mid_0 = _S405;
                    break;
                }
                if(r_28 < 0.00100000004749745f)
                {
                    s_3 = 1.0f - r_28 * r_28 / 6.0f;
                }
                else
                {
                    s_3 = (F32_sin((r_28))) / r_28;
                }
                mid_0 = make_float3 ((_S403 * make_float2 (s_3)).x, (_S403 * make_float2 (s_3)).y, (F32_cos((r_28))));
            }
            else
            {
                if(camera_model_4 == int(2))
                {
                    float r_29 = length_0(_S403);
                    if(r_29 >= 2.0f)
                    {
                        int3  _S406 = make_int3 (int(0));
                        float3  _S407 = make_float3 ((float)_S406.x, (float)_S406.y, (float)_S406.z);
                        ok_0 = false;
                        mid_0 = _S407;
                        break;
                    }
                    mid_0 = make_float3 ((_S403 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_29 * r_29)))))))).x, (_S403 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_29 * r_29)))))))).y, 1.0f - 0.5f * r_29 * r_29);
                }
                else
                {
                    mid_0 = make_float3 (_S403.x, _S403.y, 1.0f);
                }
            }
            float3  _S408 = normalize_0(mid_0);
            ok_0 = true;
            mid_0 = _S408;
            break;
        }
    }
    else
    {
        ok_0 = false;
    }
    float3  along_2 = r_15[int(3)] - r_15[int(2)];
    float3  _S409 = cross_0(r_15[int(2)], along_2);
    n_0[int(2)] = _S409;
    float3  chord_2 = normalize_0(r_15[int(2)] + r_15[int(3)]);
    if((dot_1(_S409, mid_0)) < 0.0f)
    {
        n_0[int(2)] = cross_0(mid_0 + (mid_0 - chord_2), along_2);
    }
    if(ok_0)
    {
        float2  _S410 = (make_float2 (0.5f) * (_S309 + lo_0) - _S303) / _S304;
        for(;;)
        {
            if(_S306)
            {
                float3  _S411 = make_float3 (0.0f, 0.0f, 1.0f);
                ok_0 = true;
                mid_0 = _S411;
                break;
            }
            if(camera_model_4 == int(3))
            {
                float _S412 = _S410.x;
                if((F32_abs((_S412))) > 3.14159274101257324f)
                {
                    ok_0 = true;
                }
                else
                {
                    ok_0 = (F32_abs((_S410.y))) > 1.57079637050628662f;
                }
                if(ok_0)
                {
                    int3  _S413 = make_int3 (int(0));
                    float3  _S414 = make_float3 ((float)_S413.x, (float)_S413.y, (float)_S413.z);
                    ok_0 = false;
                    mid_0 = _S414;
                    break;
                }
                float lat_10 = _S410.y;
                float cl_10 = (F32_cos((lat_10)));
                float3  _S415 = make_float3 (cl_10 * (F32_sin((_S412))), (F32_sin((lat_10))), cl_10 * (F32_cos((_S412))));
                ok_0 = true;
                mid_0 = _S415;
                break;
            }
            float2  uv_u_10;
            bool _S416 = undistort_point_0(_S410, dist_coeffs_14, int(8), &uv_u_10);
            if(!_S416)
            {
                int3  _S417 = make_int3 (int(0));
                float3  _S418 = make_float3 ((float)_S417.x, (float)_S417.y, (float)_S417.z);
                ok_0 = false;
                mid_0 = _S418;
                break;
            }
            float2  _S419 = uv_u_10;
            if(camera_model_4 == int(1))
            {
                float r_30 = length_0(_S419);
                if(r_30 >= 3.14159274101257324f)
                {
                    int3  _S420 = make_int3 (int(0));
                    float3  _S421 = make_float3 ((float)_S420.x, (float)_S420.y, (float)_S420.z);
                    ok_0 = false;
                    mid_0 = _S421;
                    break;
                }
                if(r_30 < 0.00100000004749745f)
                {
                    s_3 = 1.0f - r_30 * r_30 / 6.0f;
                }
                else
                {
                    s_3 = (F32_sin((r_30))) / r_30;
                }
                mid_0 = make_float3 ((_S419 * make_float2 (s_3)).x, (_S419 * make_float2 (s_3)).y, (F32_cos((r_30))));
            }
            else
            {
                if(camera_model_4 == int(2))
                {
                    float r_31 = length_0(_S419);
                    if(r_31 >= 2.0f)
                    {
                        int3  _S422 = make_int3 (int(0));
                        float3  _S423 = make_float3 ((float)_S422.x, (float)_S422.y, (float)_S422.z);
                        ok_0 = false;
                        mid_0 = _S423;
                        break;
                    }
                    mid_0 = make_float3 ((_S419 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_31 * r_31)))))))).x, (_S419 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_31 * r_31)))))))).y, 1.0f - 0.5f * r_31 * r_31);
                }
                else
                {
                    mid_0 = make_float3 (_S419.x, _S419.y, 1.0f);
                }
            }
            float3  _S424 = normalize_0(mid_0);
            ok_0 = true;
            mid_0 = _S424;
            break;
        }
    }
    else
    {
        ok_0 = false;
    }
    float3  along_3 = *_S305 - r_15[int(3)];
    float3  _S425 = cross_0(r_15[int(3)], along_3);
    n_0[int(3)] = _S425;
    float3  chord_3 = normalize_0(r_15[int(3)] + *_S305);
    if((dot_1(_S425, mid_0)) < 0.0f)
    {
        n_0[int(3)] = cross_0(mid_0 + (mid_0 - chord_3), along_3);
    }
    if(!ok_0)
    {
        return false;
    }
    FixedArray<float3 , 4>  q_4;
    float3  x_15 = cross_0(n_0[int(3)], n_0[int(0)]);
    float xx_0 = dot_1(x_15, x_15);
    if(xx_0 > 9.99999968265522539e-21f)
    {
        float _S426 = (F32_rsqrt((xx_0)));
        if((dot_1(x_15, *_S305)) < 0.0f)
        {
            s_3 = -1.0f;
        }
        else
        {
            s_3 = 1.0f;
        }
        mid_0 = x_15 * make_float3 (_S426 * s_3);
    }
    else
    {
        mid_0 = *_S305;
    }
    q_4[int(0)] = mid_0;
    float3  x_16 = cross_0(n_0[int(0)], n_0[int(1)]);
    float xx_1 = dot_1(x_16, x_16);
    if(xx_1 > 9.99999968265522539e-21f)
    {
        float _S427 = (F32_rsqrt((xx_1)));
        if((dot_1(x_16, r_15[int(1)])) < 0.0f)
        {
            s_3 = -1.0f;
        }
        else
        {
            s_3 = 1.0f;
        }
        mid_0 = x_16 * make_float3 (_S427 * s_3);
    }
    else
    {
        mid_0 = r_15[int(1)];
    }
    q_4[int(1)] = mid_0;
    float3  x_17 = cross_0(n_0[int(1)], n_0[int(2)]);
    float xx_2 = dot_1(x_17, x_17);
    if(xx_2 > 9.99999968265522539e-21f)
    {
        float _S428 = (F32_rsqrt((xx_2)));
        if((dot_1(x_17, r_15[int(2)])) < 0.0f)
        {
            s_3 = -1.0f;
        }
        else
        {
            s_3 = 1.0f;
        }
        mid_0 = x_17 * make_float3 (_S428 * s_3);
    }
    else
    {
        mid_0 = r_15[int(2)];
    }
    q_4[int(2)] = mid_0;
    float3  x_18 = cross_0(n_0[int(2)], n_0[int(3)]);
    float xx_3 = dot_1(x_18, x_18);
    if(xx_3 > 9.99999968265522539e-21f)
    {
        float _S429 = (F32_rsqrt((xx_3)));
        if((dot_1(x_18, r_15[int(3)])) < 0.0f)
        {
            s_3 = -1.0f;
        }
        else
        {
            s_3 = 1.0f;
        }
        mid_0 = x_18 * make_float3 (_S429 * s_3);
    }
    else
    {
        mid_0 = r_15[int(3)];
    }
    q_4[int(3)] = mid_0;
    *q0_0 = q_4[int(0)];
    *q1_0 = q_4[int(1)];
    *q2_0 = q_4[int(2)];
    *q3_0 = q_4[int(3)];
    return true;
}

inline __device__ bool pixel_rect_quad_1(int camera_model_5, float4  intrins_9, FixedArray<float, 4>  * dist_coeffs_15, float2  lo_1, float2  hi_1, float3  * q0_1, float3  * q1_1, float3  * q2_1, float3  * q3_1)
{
    bool ok_1;
    float s_4;
    float2  _S430;
    float2  _S431;
    float3  * _S432;
    bool _S433;
    float3  _S434 = make_float3 (0.0f);
    *q0_1 = _S434;
    *q1_1 = _S434;
    *q2_1 = *q0_1;
    *q3_1 = *q0_1;
    float2  _S435 = make_float2 (hi_1.x, lo_1.y);
    float2  _S436 = make_float2 (lo_1.x, hi_1.y);
    FixedArray<float3 , 4>  r_32;
    FixedArray<float3 , 4>  n_1;
    for(;;)
    {
        float2  _S437 = float2 {intrins_9.z, intrins_9.w};
        _S430 = _S437;
        float2  _S438 = lo_1 - _S437;
        float2  _S439 = float2 {intrins_9.x, intrins_9.y};
        _S431 = _S439;
        float2  _S440 = _S438 / _S439;
        _S432 = &r_32[int(0)];
        for(;;)
        {
            bool _S441 = camera_model_5 == int(4);
            _S433 = _S441;
            if(_S441)
            {
                r_32[int(0)] = make_float3 (0.0f, 0.0f, 1.0f);
                ok_1 = true;
                break;
            }
            if(camera_model_5 == int(3))
            {
                float _S442 = _S440.x;
                if((F32_abs((_S442))) > 3.14159274101257324f)
                {
                    ok_1 = true;
                }
                else
                {
                    ok_1 = (F32_abs((_S440.y))) > 1.57079637050628662f;
                }
                if(ok_1)
                {
                    int3  _S443 = make_int3 (int(0));
                    float3  _S444 = make_float3 ((float)_S443.x, (float)_S443.y, (float)_S443.z);
                    r_32[int(0)] = _S444;
                    ok_1 = false;
                    break;
                }
                float lat_11 = _S440.y;
                float cl_11 = (F32_cos((lat_11)));
                r_32[int(0)] = make_float3 (cl_11 * (F32_sin((_S442))), (F32_sin((lat_11))), cl_11 * (F32_cos((_S442))));
                ok_1 = true;
                break;
            }
            float2  uv_u_11;
            bool _S445 = undistort_point_1(_S440, dist_coeffs_15, int(8), &uv_u_11);
            if(!_S445)
            {
                int3  _S446 = make_int3 (int(0));
                float3  _S447 = make_float3 ((float)_S446.x, (float)_S446.y, (float)_S446.z);
                r_32[int(0)] = _S447;
                ok_1 = false;
                break;
            }
            float2  _S448 = uv_u_11;
            if(camera_model_5 == int(1))
            {
                float r_33 = length_0(_S448);
                if(r_33 >= 3.14159274101257324f)
                {
                    int3  _S449 = make_int3 (int(0));
                    float3  _S450 = make_float3 ((float)_S449.x, (float)_S449.y, (float)_S449.z);
                    r_32[int(0)] = _S450;
                    ok_1 = false;
                    break;
                }
                if(r_33 < 0.00100000004749745f)
                {
                    s_4 = 1.0f - r_33 * r_33 / 6.0f;
                }
                else
                {
                    s_4 = (F32_sin((r_33))) / r_33;
                }
                r_32[int(0)] = make_float3 ((_S448 * make_float2 (s_4)).x, (_S448 * make_float2 (s_4)).y, (F32_cos((r_33))));
            }
            else
            {
                if(camera_model_5 == int(2))
                {
                    float r_34 = length_0(_S448);
                    if(r_34 >= 2.0f)
                    {
                        int3  _S451 = make_int3 (int(0));
                        float3  _S452 = make_float3 ((float)_S451.x, (float)_S451.y, (float)_S451.z);
                        r_32[int(0)] = _S452;
                        ok_1 = false;
                        break;
                    }
                    r_32[int(0)] = make_float3 ((_S448 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_34 * r_34)))))))).x, (_S448 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_34 * r_34)))))))).y, 1.0f - 0.5f * r_34 * r_34);
                }
                else
                {
                    r_32[int(0)] = make_float3 (_S448.x, _S448.y, 1.0f);
                }
            }
            r_32[int(0)] = normalize_0(r_32[int(0)]);
            ok_1 = true;
            break;
        }
        if(ok_1)
        {
            float2  _S453 = (_S435 - _S437) / _S439;
            for(;;)
            {
                if(_S433)
                {
                    r_32[int(1)] = make_float3 (0.0f, 0.0f, 1.0f);
                    ok_1 = true;
                    break;
                }
                if(camera_model_5 == int(3))
                {
                    float _S454 = _S453.x;
                    if((F32_abs((_S454))) > 3.14159274101257324f)
                    {
                        ok_1 = true;
                    }
                    else
                    {
                        ok_1 = (F32_abs((_S453.y))) > 1.57079637050628662f;
                    }
                    if(ok_1)
                    {
                        int3  _S455 = make_int3 (int(0));
                        float3  _S456 = make_float3 ((float)_S455.x, (float)_S455.y, (float)_S455.z);
                        r_32[int(1)] = _S456;
                        ok_1 = false;
                        break;
                    }
                    float lat_12 = _S453.y;
                    float cl_12 = (F32_cos((lat_12)));
                    r_32[int(1)] = make_float3 (cl_12 * (F32_sin((_S454))), (F32_sin((lat_12))), cl_12 * (F32_cos((_S454))));
                    ok_1 = true;
                    break;
                }
                float2  uv_u_12;
                bool _S457 = undistort_point_1(_S453, dist_coeffs_15, int(8), &uv_u_12);
                if(!_S457)
                {
                    int3  _S458 = make_int3 (int(0));
                    float3  _S459 = make_float3 ((float)_S458.x, (float)_S458.y, (float)_S458.z);
                    r_32[int(1)] = _S459;
                    ok_1 = false;
                    break;
                }
                float2  _S460 = uv_u_12;
                if(camera_model_5 == int(1))
                {
                    float r_35 = length_0(_S460);
                    if(r_35 >= 3.14159274101257324f)
                    {
                        int3  _S461 = make_int3 (int(0));
                        float3  _S462 = make_float3 ((float)_S461.x, (float)_S461.y, (float)_S461.z);
                        r_32[int(1)] = _S462;
                        ok_1 = false;
                        break;
                    }
                    if(r_35 < 0.00100000004749745f)
                    {
                        s_4 = 1.0f - r_35 * r_35 / 6.0f;
                    }
                    else
                    {
                        s_4 = (F32_sin((r_35))) / r_35;
                    }
                    r_32[int(1)] = make_float3 ((_S460 * make_float2 (s_4)).x, (_S460 * make_float2 (s_4)).y, (F32_cos((r_35))));
                }
                else
                {
                    if(camera_model_5 == int(2))
                    {
                        float r_36 = length_0(_S460);
                        if(r_36 >= 2.0f)
                        {
                            int3  _S463 = make_int3 (int(0));
                            float3  _S464 = make_float3 ((float)_S463.x, (float)_S463.y, (float)_S463.z);
                            r_32[int(1)] = _S464;
                            ok_1 = false;
                            break;
                        }
                        r_32[int(1)] = make_float3 ((_S460 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_36 * r_36)))))))).x, (_S460 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_36 * r_36)))))))).y, 1.0f - 0.5f * r_36 * r_36);
                    }
                    else
                    {
                        r_32[int(1)] = make_float3 (_S460.x, _S460.y, 1.0f);
                    }
                }
                r_32[int(1)] = normalize_0(r_32[int(1)]);
                ok_1 = true;
                break;
            }
        }
        else
        {
            ok_1 = false;
        }
        if(ok_1)
        {
            float2  _S465 = (hi_1 - _S437) / _S439;
            for(;;)
            {
                if(_S433)
                {
                    r_32[int(2)] = make_float3 (0.0f, 0.0f, 1.0f);
                    ok_1 = true;
                    break;
                }
                if(camera_model_5 == int(3))
                {
                    float _S466 = _S465.x;
                    if((F32_abs((_S466))) > 3.14159274101257324f)
                    {
                        ok_1 = true;
                    }
                    else
                    {
                        ok_1 = (F32_abs((_S465.y))) > 1.57079637050628662f;
                    }
                    if(ok_1)
                    {
                        int3  _S467 = make_int3 (int(0));
                        float3  _S468 = make_float3 ((float)_S467.x, (float)_S467.y, (float)_S467.z);
                        r_32[int(2)] = _S468;
                        ok_1 = false;
                        break;
                    }
                    float lat_13 = _S465.y;
                    float cl_13 = (F32_cos((lat_13)));
                    r_32[int(2)] = make_float3 (cl_13 * (F32_sin((_S466))), (F32_sin((lat_13))), cl_13 * (F32_cos((_S466))));
                    ok_1 = true;
                    break;
                }
                float2  uv_u_13;
                bool _S469 = undistort_point_1(_S465, dist_coeffs_15, int(8), &uv_u_13);
                if(!_S469)
                {
                    int3  _S470 = make_int3 (int(0));
                    float3  _S471 = make_float3 ((float)_S470.x, (float)_S470.y, (float)_S470.z);
                    r_32[int(2)] = _S471;
                    ok_1 = false;
                    break;
                }
                float2  _S472 = uv_u_13;
                if(camera_model_5 == int(1))
                {
                    float r_37 = length_0(_S472);
                    if(r_37 >= 3.14159274101257324f)
                    {
                        int3  _S473 = make_int3 (int(0));
                        float3  _S474 = make_float3 ((float)_S473.x, (float)_S473.y, (float)_S473.z);
                        r_32[int(2)] = _S474;
                        ok_1 = false;
                        break;
                    }
                    if(r_37 < 0.00100000004749745f)
                    {
                        s_4 = 1.0f - r_37 * r_37 / 6.0f;
                    }
                    else
                    {
                        s_4 = (F32_sin((r_37))) / r_37;
                    }
                    r_32[int(2)] = make_float3 ((_S472 * make_float2 (s_4)).x, (_S472 * make_float2 (s_4)).y, (F32_cos((r_37))));
                }
                else
                {
                    if(camera_model_5 == int(2))
                    {
                        float r_38 = length_0(_S472);
                        if(r_38 >= 2.0f)
                        {
                            int3  _S475 = make_int3 (int(0));
                            float3  _S476 = make_float3 ((float)_S475.x, (float)_S475.y, (float)_S475.z);
                            r_32[int(2)] = _S476;
                            ok_1 = false;
                            break;
                        }
                        r_32[int(2)] = make_float3 ((_S472 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_38 * r_38)))))))).x, (_S472 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_38 * r_38)))))))).y, 1.0f - 0.5f * r_38 * r_38);
                    }
                    else
                    {
                        r_32[int(2)] = make_float3 (_S472.x, _S472.y, 1.0f);
                    }
                }
                r_32[int(2)] = normalize_0(r_32[int(2)]);
                ok_1 = true;
                break;
            }
        }
        else
        {
            ok_1 = false;
        }
        if(ok_1)
        {
            float2  _S477 = (_S436 - _S437) / _S439;
            for(;;)
            {
                if(_S433)
                {
                    r_32[int(3)] = make_float3 (0.0f, 0.0f, 1.0f);
                    ok_1 = true;
                    break;
                }
                if(camera_model_5 == int(3))
                {
                    float _S478 = _S477.x;
                    if((F32_abs((_S478))) > 3.14159274101257324f)
                    {
                        ok_1 = true;
                    }
                    else
                    {
                        ok_1 = (F32_abs((_S477.y))) > 1.57079637050628662f;
                    }
                    if(ok_1)
                    {
                        int3  _S479 = make_int3 (int(0));
                        float3  _S480 = make_float3 ((float)_S479.x, (float)_S479.y, (float)_S479.z);
                        r_32[int(3)] = _S480;
                        ok_1 = false;
                        break;
                    }
                    float lat_14 = _S477.y;
                    float cl_14 = (F32_cos((lat_14)));
                    r_32[int(3)] = make_float3 (cl_14 * (F32_sin((_S478))), (F32_sin((lat_14))), cl_14 * (F32_cos((_S478))));
                    ok_1 = true;
                    break;
                }
                float2  uv_u_14;
                bool _S481 = undistort_point_1(_S477, dist_coeffs_15, int(8), &uv_u_14);
                if(!_S481)
                {
                    int3  _S482 = make_int3 (int(0));
                    float3  _S483 = make_float3 ((float)_S482.x, (float)_S482.y, (float)_S482.z);
                    r_32[int(3)] = _S483;
                    ok_1 = false;
                    break;
                }
                float2  _S484 = uv_u_14;
                if(camera_model_5 == int(1))
                {
                    float r_39 = length_0(_S484);
                    if(r_39 >= 3.14159274101257324f)
                    {
                        int3  _S485 = make_int3 (int(0));
                        float3  _S486 = make_float3 ((float)_S485.x, (float)_S485.y, (float)_S485.z);
                        r_32[int(3)] = _S486;
                        ok_1 = false;
                        break;
                    }
                    if(r_39 < 0.00100000004749745f)
                    {
                        s_4 = 1.0f - r_39 * r_39 / 6.0f;
                    }
                    else
                    {
                        s_4 = (F32_sin((r_39))) / r_39;
                    }
                    r_32[int(3)] = make_float3 ((_S484 * make_float2 (s_4)).x, (_S484 * make_float2 (s_4)).y, (F32_cos((r_39))));
                }
                else
                {
                    if(camera_model_5 == int(2))
                    {
                        float r_40 = length_0(_S484);
                        if(r_40 >= 2.0f)
                        {
                            int3  _S487 = make_int3 (int(0));
                            float3  _S488 = make_float3 ((float)_S487.x, (float)_S487.y, (float)_S487.z);
                            r_32[int(3)] = _S488;
                            ok_1 = false;
                            break;
                        }
                        r_32[int(3)] = make_float3 ((_S484 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_40 * r_40)))))))).x, (_S484 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_40 * r_40)))))))).y, 1.0f - 0.5f * r_40 * r_40);
                    }
                    else
                    {
                        r_32[int(3)] = make_float3 (_S484.x, _S484.y, 1.0f);
                    }
                }
                r_32[int(3)] = normalize_0(r_32[int(3)]);
                ok_1 = true;
                break;
            }
        }
        else
        {
            ok_1 = false;
        }
        break;
    }
    if(ok_1)
    {
        ok_1 = (dot_1(*_S432, r_32[int(2)])) > 0.5f;
    }
    else
    {
        ok_1 = false;
    }
    if(ok_1)
    {
        ok_1 = (dot_1(r_32[int(1)], r_32[int(3)])) > 0.5f;
    }
    else
    {
        ok_1 = false;
    }
    float3  mid_1;
    if(ok_1)
    {
        float2  _S489 = (make_float2 (0.5f) * (lo_1 + _S435) - _S430) / _S431;
        for(;;)
        {
            if(_S433)
            {
                float3  _S490 = make_float3 (0.0f, 0.0f, 1.0f);
                ok_1 = true;
                mid_1 = _S490;
                break;
            }
            if(camera_model_5 == int(3))
            {
                float _S491 = _S489.x;
                if((F32_abs((_S491))) > 3.14159274101257324f)
                {
                    ok_1 = true;
                }
                else
                {
                    ok_1 = (F32_abs((_S489.y))) > 1.57079637050628662f;
                }
                if(ok_1)
                {
                    int3  _S492 = make_int3 (int(0));
                    float3  _S493 = make_float3 ((float)_S492.x, (float)_S492.y, (float)_S492.z);
                    ok_1 = false;
                    mid_1 = _S493;
                    break;
                }
                float lat_15 = _S489.y;
                float cl_15 = (F32_cos((lat_15)));
                float3  _S494 = make_float3 (cl_15 * (F32_sin((_S491))), (F32_sin((lat_15))), cl_15 * (F32_cos((_S491))));
                ok_1 = true;
                mid_1 = _S494;
                break;
            }
            float2  uv_u_15;
            bool _S495 = undistort_point_1(_S489, dist_coeffs_15, int(8), &uv_u_15);
            if(!_S495)
            {
                int3  _S496 = make_int3 (int(0));
                float3  _S497 = make_float3 ((float)_S496.x, (float)_S496.y, (float)_S496.z);
                ok_1 = false;
                mid_1 = _S497;
                break;
            }
            float2  _S498 = uv_u_15;
            if(camera_model_5 == int(1))
            {
                float r_41 = length_0(_S498);
                if(r_41 >= 3.14159274101257324f)
                {
                    int3  _S499 = make_int3 (int(0));
                    float3  _S500 = make_float3 ((float)_S499.x, (float)_S499.y, (float)_S499.z);
                    ok_1 = false;
                    mid_1 = _S500;
                    break;
                }
                if(r_41 < 0.00100000004749745f)
                {
                    s_4 = 1.0f - r_41 * r_41 / 6.0f;
                }
                else
                {
                    s_4 = (F32_sin((r_41))) / r_41;
                }
                mid_1 = make_float3 ((_S498 * make_float2 (s_4)).x, (_S498 * make_float2 (s_4)).y, (F32_cos((r_41))));
            }
            else
            {
                if(camera_model_5 == int(2))
                {
                    float r_42 = length_0(_S498);
                    if(r_42 >= 2.0f)
                    {
                        int3  _S501 = make_int3 (int(0));
                        float3  _S502 = make_float3 ((float)_S501.x, (float)_S501.y, (float)_S501.z);
                        ok_1 = false;
                        mid_1 = _S502;
                        break;
                    }
                    mid_1 = make_float3 ((_S498 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_42 * r_42)))))))).x, (_S498 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_42 * r_42)))))))).y, 1.0f - 0.5f * r_42 * r_42);
                }
                else
                {
                    mid_1 = make_float3 (_S498.x, _S498.y, 1.0f);
                }
            }
            float3  _S503 = normalize_0(mid_1);
            ok_1 = true;
            mid_1 = _S503;
            break;
        }
    }
    else
    {
        ok_1 = false;
    }
    float3  along_4 = r_32[int(1)] - *_S432;
    float3  _S504 = cross_0(*_S432, along_4);
    n_1[int(0)] = _S504;
    float3  chord_4 = normalize_0(*_S432 + r_32[int(1)]);
    if((dot_1(_S504, mid_1)) < 0.0f)
    {
        n_1[int(0)] = cross_0(mid_1 + (mid_1 - chord_4), along_4);
    }
    if(ok_1)
    {
        float2  _S505 = (make_float2 (0.5f) * (_S435 + hi_1) - _S430) / _S431;
        for(;;)
        {
            if(_S433)
            {
                float3  _S506 = make_float3 (0.0f, 0.0f, 1.0f);
                ok_1 = true;
                mid_1 = _S506;
                break;
            }
            if(camera_model_5 == int(3))
            {
                float _S507 = _S505.x;
                if((F32_abs((_S507))) > 3.14159274101257324f)
                {
                    ok_1 = true;
                }
                else
                {
                    ok_1 = (F32_abs((_S505.y))) > 1.57079637050628662f;
                }
                if(ok_1)
                {
                    int3  _S508 = make_int3 (int(0));
                    float3  _S509 = make_float3 ((float)_S508.x, (float)_S508.y, (float)_S508.z);
                    ok_1 = false;
                    mid_1 = _S509;
                    break;
                }
                float lat_16 = _S505.y;
                float cl_16 = (F32_cos((lat_16)));
                float3  _S510 = make_float3 (cl_16 * (F32_sin((_S507))), (F32_sin((lat_16))), cl_16 * (F32_cos((_S507))));
                ok_1 = true;
                mid_1 = _S510;
                break;
            }
            float2  uv_u_16;
            bool _S511 = undistort_point_1(_S505, dist_coeffs_15, int(8), &uv_u_16);
            if(!_S511)
            {
                int3  _S512 = make_int3 (int(0));
                float3  _S513 = make_float3 ((float)_S512.x, (float)_S512.y, (float)_S512.z);
                ok_1 = false;
                mid_1 = _S513;
                break;
            }
            float2  _S514 = uv_u_16;
            if(camera_model_5 == int(1))
            {
                float r_43 = length_0(_S514);
                if(r_43 >= 3.14159274101257324f)
                {
                    int3  _S515 = make_int3 (int(0));
                    float3  _S516 = make_float3 ((float)_S515.x, (float)_S515.y, (float)_S515.z);
                    ok_1 = false;
                    mid_1 = _S516;
                    break;
                }
                if(r_43 < 0.00100000004749745f)
                {
                    s_4 = 1.0f - r_43 * r_43 / 6.0f;
                }
                else
                {
                    s_4 = (F32_sin((r_43))) / r_43;
                }
                mid_1 = make_float3 ((_S514 * make_float2 (s_4)).x, (_S514 * make_float2 (s_4)).y, (F32_cos((r_43))));
            }
            else
            {
                if(camera_model_5 == int(2))
                {
                    float r_44 = length_0(_S514);
                    if(r_44 >= 2.0f)
                    {
                        int3  _S517 = make_int3 (int(0));
                        float3  _S518 = make_float3 ((float)_S517.x, (float)_S517.y, (float)_S517.z);
                        ok_1 = false;
                        mid_1 = _S518;
                        break;
                    }
                    mid_1 = make_float3 ((_S514 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_44 * r_44)))))))).x, (_S514 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_44 * r_44)))))))).y, 1.0f - 0.5f * r_44 * r_44);
                }
                else
                {
                    mid_1 = make_float3 (_S514.x, _S514.y, 1.0f);
                }
            }
            float3  _S519 = normalize_0(mid_1);
            ok_1 = true;
            mid_1 = _S519;
            break;
        }
    }
    else
    {
        ok_1 = false;
    }
    float3  along_5 = r_32[int(2)] - r_32[int(1)];
    float3  _S520 = cross_0(r_32[int(1)], along_5);
    n_1[int(1)] = _S520;
    float3  chord_5 = normalize_0(r_32[int(1)] + r_32[int(2)]);
    if((dot_1(_S520, mid_1)) < 0.0f)
    {
        n_1[int(1)] = cross_0(mid_1 + (mid_1 - chord_5), along_5);
    }
    if(ok_1)
    {
        float2  _S521 = (make_float2 (0.5f) * (hi_1 + _S436) - _S430) / _S431;
        for(;;)
        {
            if(_S433)
            {
                float3  _S522 = make_float3 (0.0f, 0.0f, 1.0f);
                ok_1 = true;
                mid_1 = _S522;
                break;
            }
            if(camera_model_5 == int(3))
            {
                float _S523 = _S521.x;
                if((F32_abs((_S523))) > 3.14159274101257324f)
                {
                    ok_1 = true;
                }
                else
                {
                    ok_1 = (F32_abs((_S521.y))) > 1.57079637050628662f;
                }
                if(ok_1)
                {
                    int3  _S524 = make_int3 (int(0));
                    float3  _S525 = make_float3 ((float)_S524.x, (float)_S524.y, (float)_S524.z);
                    ok_1 = false;
                    mid_1 = _S525;
                    break;
                }
                float lat_17 = _S521.y;
                float cl_17 = (F32_cos((lat_17)));
                float3  _S526 = make_float3 (cl_17 * (F32_sin((_S523))), (F32_sin((lat_17))), cl_17 * (F32_cos((_S523))));
                ok_1 = true;
                mid_1 = _S526;
                break;
            }
            float2  uv_u_17;
            bool _S527 = undistort_point_1(_S521, dist_coeffs_15, int(8), &uv_u_17);
            if(!_S527)
            {
                int3  _S528 = make_int3 (int(0));
                float3  _S529 = make_float3 ((float)_S528.x, (float)_S528.y, (float)_S528.z);
                ok_1 = false;
                mid_1 = _S529;
                break;
            }
            float2  _S530 = uv_u_17;
            if(camera_model_5 == int(1))
            {
                float r_45 = length_0(_S530);
                if(r_45 >= 3.14159274101257324f)
                {
                    int3  _S531 = make_int3 (int(0));
                    float3  _S532 = make_float3 ((float)_S531.x, (float)_S531.y, (float)_S531.z);
                    ok_1 = false;
                    mid_1 = _S532;
                    break;
                }
                if(r_45 < 0.00100000004749745f)
                {
                    s_4 = 1.0f - r_45 * r_45 / 6.0f;
                }
                else
                {
                    s_4 = (F32_sin((r_45))) / r_45;
                }
                mid_1 = make_float3 ((_S530 * make_float2 (s_4)).x, (_S530 * make_float2 (s_4)).y, (F32_cos((r_45))));
            }
            else
            {
                if(camera_model_5 == int(2))
                {
                    float r_46 = length_0(_S530);
                    if(r_46 >= 2.0f)
                    {
                        int3  _S533 = make_int3 (int(0));
                        float3  _S534 = make_float3 ((float)_S533.x, (float)_S533.y, (float)_S533.z);
                        ok_1 = false;
                        mid_1 = _S534;
                        break;
                    }
                    mid_1 = make_float3 ((_S530 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_46 * r_46)))))))).x, (_S530 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_46 * r_46)))))))).y, 1.0f - 0.5f * r_46 * r_46);
                }
                else
                {
                    mid_1 = make_float3 (_S530.x, _S530.y, 1.0f);
                }
            }
            float3  _S535 = normalize_0(mid_1);
            ok_1 = true;
            mid_1 = _S535;
            break;
        }
    }
    else
    {
        ok_1 = false;
    }
    float3  along_6 = r_32[int(3)] - r_32[int(2)];
    float3  _S536 = cross_0(r_32[int(2)], along_6);
    n_1[int(2)] = _S536;
    float3  chord_6 = normalize_0(r_32[int(2)] + r_32[int(3)]);
    if((dot_1(_S536, mid_1)) < 0.0f)
    {
        n_1[int(2)] = cross_0(mid_1 + (mid_1 - chord_6), along_6);
    }
    if(ok_1)
    {
        float2  _S537 = (make_float2 (0.5f) * (_S436 + lo_1) - _S430) / _S431;
        for(;;)
        {
            if(_S433)
            {
                float3  _S538 = make_float3 (0.0f, 0.0f, 1.0f);
                ok_1 = true;
                mid_1 = _S538;
                break;
            }
            if(camera_model_5 == int(3))
            {
                float _S539 = _S537.x;
                if((F32_abs((_S539))) > 3.14159274101257324f)
                {
                    ok_1 = true;
                }
                else
                {
                    ok_1 = (F32_abs((_S537.y))) > 1.57079637050628662f;
                }
                if(ok_1)
                {
                    int3  _S540 = make_int3 (int(0));
                    float3  _S541 = make_float3 ((float)_S540.x, (float)_S540.y, (float)_S540.z);
                    ok_1 = false;
                    mid_1 = _S541;
                    break;
                }
                float lat_18 = _S537.y;
                float cl_18 = (F32_cos((lat_18)));
                float3  _S542 = make_float3 (cl_18 * (F32_sin((_S539))), (F32_sin((lat_18))), cl_18 * (F32_cos((_S539))));
                ok_1 = true;
                mid_1 = _S542;
                break;
            }
            float2  uv_u_18;
            bool _S543 = undistort_point_1(_S537, dist_coeffs_15, int(8), &uv_u_18);
            if(!_S543)
            {
                int3  _S544 = make_int3 (int(0));
                float3  _S545 = make_float3 ((float)_S544.x, (float)_S544.y, (float)_S544.z);
                ok_1 = false;
                mid_1 = _S545;
                break;
            }
            float2  _S546 = uv_u_18;
            if(camera_model_5 == int(1))
            {
                float r_47 = length_0(_S546);
                if(r_47 >= 3.14159274101257324f)
                {
                    int3  _S547 = make_int3 (int(0));
                    float3  _S548 = make_float3 ((float)_S547.x, (float)_S547.y, (float)_S547.z);
                    ok_1 = false;
                    mid_1 = _S548;
                    break;
                }
                if(r_47 < 0.00100000004749745f)
                {
                    s_4 = 1.0f - r_47 * r_47 / 6.0f;
                }
                else
                {
                    s_4 = (F32_sin((r_47))) / r_47;
                }
                mid_1 = make_float3 ((_S546 * make_float2 (s_4)).x, (_S546 * make_float2 (s_4)).y, (F32_cos((r_47))));
            }
            else
            {
                if(camera_model_5 == int(2))
                {
                    float r_48 = length_0(_S546);
                    if(r_48 >= 2.0f)
                    {
                        int3  _S549 = make_int3 (int(0));
                        float3  _S550 = make_float3 ((float)_S549.x, (float)_S549.y, (float)_S549.z);
                        ok_1 = false;
                        mid_1 = _S550;
                        break;
                    }
                    mid_1 = make_float3 ((_S546 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_48 * r_48)))))))).x, (_S546 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_48 * r_48)))))))).y, 1.0f - 0.5f * r_48 * r_48);
                }
                else
                {
                    mid_1 = make_float3 (_S546.x, _S546.y, 1.0f);
                }
            }
            float3  _S551 = normalize_0(mid_1);
            ok_1 = true;
            mid_1 = _S551;
            break;
        }
    }
    else
    {
        ok_1 = false;
    }
    float3  along_7 = *_S432 - r_32[int(3)];
    float3  _S552 = cross_0(r_32[int(3)], along_7);
    n_1[int(3)] = _S552;
    float3  chord_7 = normalize_0(r_32[int(3)] + *_S432);
    if((dot_1(_S552, mid_1)) < 0.0f)
    {
        n_1[int(3)] = cross_0(mid_1 + (mid_1 - chord_7), along_7);
    }
    if(!ok_1)
    {
        return false;
    }
    FixedArray<float3 , 4>  q_5;
    float3  x_19 = cross_0(n_1[int(3)], n_1[int(0)]);
    float xx_4 = dot_1(x_19, x_19);
    if(xx_4 > 9.99999968265522539e-21f)
    {
        float _S553 = (F32_rsqrt((xx_4)));
        if((dot_1(x_19, *_S432)) < 0.0f)
        {
            s_4 = -1.0f;
        }
        else
        {
            s_4 = 1.0f;
        }
        mid_1 = x_19 * make_float3 (_S553 * s_4);
    }
    else
    {
        mid_1 = *_S432;
    }
    q_5[int(0)] = mid_1;
    float3  x_20 = cross_0(n_1[int(0)], n_1[int(1)]);
    float xx_5 = dot_1(x_20, x_20);
    if(xx_5 > 9.99999968265522539e-21f)
    {
        float _S554 = (F32_rsqrt((xx_5)));
        if((dot_1(x_20, r_32[int(1)])) < 0.0f)
        {
            s_4 = -1.0f;
        }
        else
        {
            s_4 = 1.0f;
        }
        mid_1 = x_20 * make_float3 (_S554 * s_4);
    }
    else
    {
        mid_1 = r_32[int(1)];
    }
    q_5[int(1)] = mid_1;
    float3  x_21 = cross_0(n_1[int(1)], n_1[int(2)]);
    float xx_6 = dot_1(x_21, x_21);
    if(xx_6 > 9.99999968265522539e-21f)
    {
        float _S555 = (F32_rsqrt((xx_6)));
        if((dot_1(x_21, r_32[int(2)])) < 0.0f)
        {
            s_4 = -1.0f;
        }
        else
        {
            s_4 = 1.0f;
        }
        mid_1 = x_21 * make_float3 (_S555 * s_4);
    }
    else
    {
        mid_1 = r_32[int(2)];
    }
    q_5[int(2)] = mid_1;
    float3  x_22 = cross_0(n_1[int(2)], n_1[int(3)]);
    float xx_7 = dot_1(x_22, x_22);
    if(xx_7 > 9.99999968265522539e-21f)
    {
        float _S556 = (F32_rsqrt((xx_7)));
        if((dot_1(x_22, r_32[int(3)])) < 0.0f)
        {
            s_4 = -1.0f;
        }
        else
        {
            s_4 = 1.0f;
        }
        mid_1 = x_22 * make_float3 (_S556 * s_4);
    }
    else
    {
        mid_1 = r_32[int(3)];
    }
    q_5[int(3)] = mid_1;
    *q0_1 = q_5[int(0)];
    *q1_1 = q_5[int(1)];
    *q2_1 = q_5[int(2)];
    *q3_1 = q_5[int(3)];
    return true;
}

inline __device__ bool pixel_rect_quad_2(int camera_model_6, float4  intrins_10, FixedArray<float, 8>  * dist_coeffs_16, float2  lo_2, float2  hi_2, float3  * q0_2, float3  * q1_2, float3  * q2_2, float3  * q3_2)
{
    bool ok_2;
    float s_5;
    float2  _S557;
    float2  _S558;
    float3  * _S559;
    bool _S560;
    float3  _S561 = make_float3 (0.0f);
    *q0_2 = _S561;
    *q1_2 = _S561;
    *q2_2 = *q0_2;
    *q3_2 = *q0_2;
    float2  _S562 = make_float2 (hi_2.x, lo_2.y);
    float2  _S563 = make_float2 (lo_2.x, hi_2.y);
    FixedArray<float3 , 4>  r_49;
    FixedArray<float3 , 4>  n_2;
    for(;;)
    {
        float2  _S564 = float2 {intrins_10.z, intrins_10.w};
        _S557 = _S564;
        float2  _S565 = lo_2 - _S564;
        float2  _S566 = float2 {intrins_10.x, intrins_10.y};
        _S558 = _S566;
        float2  _S567 = _S565 / _S566;
        _S559 = &r_49[int(0)];
        for(;;)
        {
            bool _S568 = camera_model_6 == int(4);
            _S560 = _S568;
            if(_S568)
            {
                r_49[int(0)] = make_float3 (0.0f, 0.0f, 1.0f);
                ok_2 = true;
                break;
            }
            if(camera_model_6 == int(3))
            {
                float _S569 = _S567.x;
                if((F32_abs((_S569))) > 3.14159274101257324f)
                {
                    ok_2 = true;
                }
                else
                {
                    ok_2 = (F32_abs((_S567.y))) > 1.57079637050628662f;
                }
                if(ok_2)
                {
                    int3  _S570 = make_int3 (int(0));
                    float3  _S571 = make_float3 ((float)_S570.x, (float)_S570.y, (float)_S570.z);
                    r_49[int(0)] = _S571;
                    ok_2 = false;
                    break;
                }
                float lat_19 = _S567.y;
                float cl_19 = (F32_cos((lat_19)));
                r_49[int(0)] = make_float3 (cl_19 * (F32_sin((_S569))), (F32_sin((lat_19))), cl_19 * (F32_cos((_S569))));
                ok_2 = true;
                break;
            }
            float2  uv_u_19;
            bool _S572 = undistort_point_2(_S567, dist_coeffs_16, int(8), &uv_u_19);
            if(!_S572)
            {
                int3  _S573 = make_int3 (int(0));
                float3  _S574 = make_float3 ((float)_S573.x, (float)_S573.y, (float)_S573.z);
                r_49[int(0)] = _S574;
                ok_2 = false;
                break;
            }
            float2  _S575 = uv_u_19;
            if(camera_model_6 == int(1))
            {
                float r_50 = length_0(_S575);
                if(r_50 >= 3.14159274101257324f)
                {
                    int3  _S576 = make_int3 (int(0));
                    float3  _S577 = make_float3 ((float)_S576.x, (float)_S576.y, (float)_S576.z);
                    r_49[int(0)] = _S577;
                    ok_2 = false;
                    break;
                }
                if(r_50 < 0.00100000004749745f)
                {
                    s_5 = 1.0f - r_50 * r_50 / 6.0f;
                }
                else
                {
                    s_5 = (F32_sin((r_50))) / r_50;
                }
                r_49[int(0)] = make_float3 ((_S575 * make_float2 (s_5)).x, (_S575 * make_float2 (s_5)).y, (F32_cos((r_50))));
            }
            else
            {
                if(camera_model_6 == int(2))
                {
                    float r_51 = length_0(_S575);
                    if(r_51 >= 2.0f)
                    {
                        int3  _S578 = make_int3 (int(0));
                        float3  _S579 = make_float3 ((float)_S578.x, (float)_S578.y, (float)_S578.z);
                        r_49[int(0)] = _S579;
                        ok_2 = false;
                        break;
                    }
                    r_49[int(0)] = make_float3 ((_S575 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_51 * r_51)))))))).x, (_S575 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_51 * r_51)))))))).y, 1.0f - 0.5f * r_51 * r_51);
                }
                else
                {
                    r_49[int(0)] = make_float3 (_S575.x, _S575.y, 1.0f);
                }
            }
            r_49[int(0)] = normalize_0(r_49[int(0)]);
            ok_2 = true;
            break;
        }
        if(ok_2)
        {
            float2  _S580 = (_S562 - _S564) / _S566;
            for(;;)
            {
                if(_S560)
                {
                    r_49[int(1)] = make_float3 (0.0f, 0.0f, 1.0f);
                    ok_2 = true;
                    break;
                }
                if(camera_model_6 == int(3))
                {
                    float _S581 = _S580.x;
                    if((F32_abs((_S581))) > 3.14159274101257324f)
                    {
                        ok_2 = true;
                    }
                    else
                    {
                        ok_2 = (F32_abs((_S580.y))) > 1.57079637050628662f;
                    }
                    if(ok_2)
                    {
                        int3  _S582 = make_int3 (int(0));
                        float3  _S583 = make_float3 ((float)_S582.x, (float)_S582.y, (float)_S582.z);
                        r_49[int(1)] = _S583;
                        ok_2 = false;
                        break;
                    }
                    float lat_20 = _S580.y;
                    float cl_20 = (F32_cos((lat_20)));
                    r_49[int(1)] = make_float3 (cl_20 * (F32_sin((_S581))), (F32_sin((lat_20))), cl_20 * (F32_cos((_S581))));
                    ok_2 = true;
                    break;
                }
                float2  uv_u_20;
                bool _S584 = undistort_point_2(_S580, dist_coeffs_16, int(8), &uv_u_20);
                if(!_S584)
                {
                    int3  _S585 = make_int3 (int(0));
                    float3  _S586 = make_float3 ((float)_S585.x, (float)_S585.y, (float)_S585.z);
                    r_49[int(1)] = _S586;
                    ok_2 = false;
                    break;
                }
                float2  _S587 = uv_u_20;
                if(camera_model_6 == int(1))
                {
                    float r_52 = length_0(_S587);
                    if(r_52 >= 3.14159274101257324f)
                    {
                        int3  _S588 = make_int3 (int(0));
                        float3  _S589 = make_float3 ((float)_S588.x, (float)_S588.y, (float)_S588.z);
                        r_49[int(1)] = _S589;
                        ok_2 = false;
                        break;
                    }
                    if(r_52 < 0.00100000004749745f)
                    {
                        s_5 = 1.0f - r_52 * r_52 / 6.0f;
                    }
                    else
                    {
                        s_5 = (F32_sin((r_52))) / r_52;
                    }
                    r_49[int(1)] = make_float3 ((_S587 * make_float2 (s_5)).x, (_S587 * make_float2 (s_5)).y, (F32_cos((r_52))));
                }
                else
                {
                    if(camera_model_6 == int(2))
                    {
                        float r_53 = length_0(_S587);
                        if(r_53 >= 2.0f)
                        {
                            int3  _S590 = make_int3 (int(0));
                            float3  _S591 = make_float3 ((float)_S590.x, (float)_S590.y, (float)_S590.z);
                            r_49[int(1)] = _S591;
                            ok_2 = false;
                            break;
                        }
                        r_49[int(1)] = make_float3 ((_S587 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_53 * r_53)))))))).x, (_S587 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_53 * r_53)))))))).y, 1.0f - 0.5f * r_53 * r_53);
                    }
                    else
                    {
                        r_49[int(1)] = make_float3 (_S587.x, _S587.y, 1.0f);
                    }
                }
                r_49[int(1)] = normalize_0(r_49[int(1)]);
                ok_2 = true;
                break;
            }
        }
        else
        {
            ok_2 = false;
        }
        if(ok_2)
        {
            float2  _S592 = (hi_2 - _S564) / _S566;
            for(;;)
            {
                if(_S560)
                {
                    r_49[int(2)] = make_float3 (0.0f, 0.0f, 1.0f);
                    ok_2 = true;
                    break;
                }
                if(camera_model_6 == int(3))
                {
                    float _S593 = _S592.x;
                    if((F32_abs((_S593))) > 3.14159274101257324f)
                    {
                        ok_2 = true;
                    }
                    else
                    {
                        ok_2 = (F32_abs((_S592.y))) > 1.57079637050628662f;
                    }
                    if(ok_2)
                    {
                        int3  _S594 = make_int3 (int(0));
                        float3  _S595 = make_float3 ((float)_S594.x, (float)_S594.y, (float)_S594.z);
                        r_49[int(2)] = _S595;
                        ok_2 = false;
                        break;
                    }
                    float lat_21 = _S592.y;
                    float cl_21 = (F32_cos((lat_21)));
                    r_49[int(2)] = make_float3 (cl_21 * (F32_sin((_S593))), (F32_sin((lat_21))), cl_21 * (F32_cos((_S593))));
                    ok_2 = true;
                    break;
                }
                float2  uv_u_21;
                bool _S596 = undistort_point_2(_S592, dist_coeffs_16, int(8), &uv_u_21);
                if(!_S596)
                {
                    int3  _S597 = make_int3 (int(0));
                    float3  _S598 = make_float3 ((float)_S597.x, (float)_S597.y, (float)_S597.z);
                    r_49[int(2)] = _S598;
                    ok_2 = false;
                    break;
                }
                float2  _S599 = uv_u_21;
                if(camera_model_6 == int(1))
                {
                    float r_54 = length_0(_S599);
                    if(r_54 >= 3.14159274101257324f)
                    {
                        int3  _S600 = make_int3 (int(0));
                        float3  _S601 = make_float3 ((float)_S600.x, (float)_S600.y, (float)_S600.z);
                        r_49[int(2)] = _S601;
                        ok_2 = false;
                        break;
                    }
                    if(r_54 < 0.00100000004749745f)
                    {
                        s_5 = 1.0f - r_54 * r_54 / 6.0f;
                    }
                    else
                    {
                        s_5 = (F32_sin((r_54))) / r_54;
                    }
                    r_49[int(2)] = make_float3 ((_S599 * make_float2 (s_5)).x, (_S599 * make_float2 (s_5)).y, (F32_cos((r_54))));
                }
                else
                {
                    if(camera_model_6 == int(2))
                    {
                        float r_55 = length_0(_S599);
                        if(r_55 >= 2.0f)
                        {
                            int3  _S602 = make_int3 (int(0));
                            float3  _S603 = make_float3 ((float)_S602.x, (float)_S602.y, (float)_S602.z);
                            r_49[int(2)] = _S603;
                            ok_2 = false;
                            break;
                        }
                        r_49[int(2)] = make_float3 ((_S599 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_55 * r_55)))))))).x, (_S599 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_55 * r_55)))))))).y, 1.0f - 0.5f * r_55 * r_55);
                    }
                    else
                    {
                        r_49[int(2)] = make_float3 (_S599.x, _S599.y, 1.0f);
                    }
                }
                r_49[int(2)] = normalize_0(r_49[int(2)]);
                ok_2 = true;
                break;
            }
        }
        else
        {
            ok_2 = false;
        }
        if(ok_2)
        {
            float2  _S604 = (_S563 - _S564) / _S566;
            for(;;)
            {
                if(_S560)
                {
                    r_49[int(3)] = make_float3 (0.0f, 0.0f, 1.0f);
                    ok_2 = true;
                    break;
                }
                if(camera_model_6 == int(3))
                {
                    float _S605 = _S604.x;
                    if((F32_abs((_S605))) > 3.14159274101257324f)
                    {
                        ok_2 = true;
                    }
                    else
                    {
                        ok_2 = (F32_abs((_S604.y))) > 1.57079637050628662f;
                    }
                    if(ok_2)
                    {
                        int3  _S606 = make_int3 (int(0));
                        float3  _S607 = make_float3 ((float)_S606.x, (float)_S606.y, (float)_S606.z);
                        r_49[int(3)] = _S607;
                        ok_2 = false;
                        break;
                    }
                    float lat_22 = _S604.y;
                    float cl_22 = (F32_cos((lat_22)));
                    r_49[int(3)] = make_float3 (cl_22 * (F32_sin((_S605))), (F32_sin((lat_22))), cl_22 * (F32_cos((_S605))));
                    ok_2 = true;
                    break;
                }
                float2  uv_u_22;
                bool _S608 = undistort_point_2(_S604, dist_coeffs_16, int(8), &uv_u_22);
                if(!_S608)
                {
                    int3  _S609 = make_int3 (int(0));
                    float3  _S610 = make_float3 ((float)_S609.x, (float)_S609.y, (float)_S609.z);
                    r_49[int(3)] = _S610;
                    ok_2 = false;
                    break;
                }
                float2  _S611 = uv_u_22;
                if(camera_model_6 == int(1))
                {
                    float r_56 = length_0(_S611);
                    if(r_56 >= 3.14159274101257324f)
                    {
                        int3  _S612 = make_int3 (int(0));
                        float3  _S613 = make_float3 ((float)_S612.x, (float)_S612.y, (float)_S612.z);
                        r_49[int(3)] = _S613;
                        ok_2 = false;
                        break;
                    }
                    if(r_56 < 0.00100000004749745f)
                    {
                        s_5 = 1.0f - r_56 * r_56 / 6.0f;
                    }
                    else
                    {
                        s_5 = (F32_sin((r_56))) / r_56;
                    }
                    r_49[int(3)] = make_float3 ((_S611 * make_float2 (s_5)).x, (_S611 * make_float2 (s_5)).y, (F32_cos((r_56))));
                }
                else
                {
                    if(camera_model_6 == int(2))
                    {
                        float r_57 = length_0(_S611);
                        if(r_57 >= 2.0f)
                        {
                            int3  _S614 = make_int3 (int(0));
                            float3  _S615 = make_float3 ((float)_S614.x, (float)_S614.y, (float)_S614.z);
                            r_49[int(3)] = _S615;
                            ok_2 = false;
                            break;
                        }
                        r_49[int(3)] = make_float3 ((_S611 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_57 * r_57)))))))).x, (_S611 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_57 * r_57)))))))).y, 1.0f - 0.5f * r_57 * r_57);
                    }
                    else
                    {
                        r_49[int(3)] = make_float3 (_S611.x, _S611.y, 1.0f);
                    }
                }
                r_49[int(3)] = normalize_0(r_49[int(3)]);
                ok_2 = true;
                break;
            }
        }
        else
        {
            ok_2 = false;
        }
        break;
    }
    if(ok_2)
    {
        ok_2 = (dot_1(*_S559, r_49[int(2)])) > 0.5f;
    }
    else
    {
        ok_2 = false;
    }
    if(ok_2)
    {
        ok_2 = (dot_1(r_49[int(1)], r_49[int(3)])) > 0.5f;
    }
    else
    {
        ok_2 = false;
    }
    float3  mid_2;
    if(ok_2)
    {
        float2  _S616 = (make_float2 (0.5f) * (lo_2 + _S562) - _S557) / _S558;
        for(;;)
        {
            if(_S560)
            {
                float3  _S617 = make_float3 (0.0f, 0.0f, 1.0f);
                ok_2 = true;
                mid_2 = _S617;
                break;
            }
            if(camera_model_6 == int(3))
            {
                float _S618 = _S616.x;
                if((F32_abs((_S618))) > 3.14159274101257324f)
                {
                    ok_2 = true;
                }
                else
                {
                    ok_2 = (F32_abs((_S616.y))) > 1.57079637050628662f;
                }
                if(ok_2)
                {
                    int3  _S619 = make_int3 (int(0));
                    float3  _S620 = make_float3 ((float)_S619.x, (float)_S619.y, (float)_S619.z);
                    ok_2 = false;
                    mid_2 = _S620;
                    break;
                }
                float lat_23 = _S616.y;
                float cl_23 = (F32_cos((lat_23)));
                float3  _S621 = make_float3 (cl_23 * (F32_sin((_S618))), (F32_sin((lat_23))), cl_23 * (F32_cos((_S618))));
                ok_2 = true;
                mid_2 = _S621;
                break;
            }
            float2  uv_u_23;
            bool _S622 = undistort_point_2(_S616, dist_coeffs_16, int(8), &uv_u_23);
            if(!_S622)
            {
                int3  _S623 = make_int3 (int(0));
                float3  _S624 = make_float3 ((float)_S623.x, (float)_S623.y, (float)_S623.z);
                ok_2 = false;
                mid_2 = _S624;
                break;
            }
            float2  _S625 = uv_u_23;
            if(camera_model_6 == int(1))
            {
                float r_58 = length_0(_S625);
                if(r_58 >= 3.14159274101257324f)
                {
                    int3  _S626 = make_int3 (int(0));
                    float3  _S627 = make_float3 ((float)_S626.x, (float)_S626.y, (float)_S626.z);
                    ok_2 = false;
                    mid_2 = _S627;
                    break;
                }
                if(r_58 < 0.00100000004749745f)
                {
                    s_5 = 1.0f - r_58 * r_58 / 6.0f;
                }
                else
                {
                    s_5 = (F32_sin((r_58))) / r_58;
                }
                mid_2 = make_float3 ((_S625 * make_float2 (s_5)).x, (_S625 * make_float2 (s_5)).y, (F32_cos((r_58))));
            }
            else
            {
                if(camera_model_6 == int(2))
                {
                    float r_59 = length_0(_S625);
                    if(r_59 >= 2.0f)
                    {
                        int3  _S628 = make_int3 (int(0));
                        float3  _S629 = make_float3 ((float)_S628.x, (float)_S628.y, (float)_S628.z);
                        ok_2 = false;
                        mid_2 = _S629;
                        break;
                    }
                    mid_2 = make_float3 ((_S625 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_59 * r_59)))))))).x, (_S625 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_59 * r_59)))))))).y, 1.0f - 0.5f * r_59 * r_59);
                }
                else
                {
                    mid_2 = make_float3 (_S625.x, _S625.y, 1.0f);
                }
            }
            float3  _S630 = normalize_0(mid_2);
            ok_2 = true;
            mid_2 = _S630;
            break;
        }
    }
    else
    {
        ok_2 = false;
    }
    float3  along_8 = r_49[int(1)] - *_S559;
    float3  _S631 = cross_0(*_S559, along_8);
    n_2[int(0)] = _S631;
    float3  chord_8 = normalize_0(*_S559 + r_49[int(1)]);
    if((dot_1(_S631, mid_2)) < 0.0f)
    {
        n_2[int(0)] = cross_0(mid_2 + (mid_2 - chord_8), along_8);
    }
    if(ok_2)
    {
        float2  _S632 = (make_float2 (0.5f) * (_S562 + hi_2) - _S557) / _S558;
        for(;;)
        {
            if(_S560)
            {
                float3  _S633 = make_float3 (0.0f, 0.0f, 1.0f);
                ok_2 = true;
                mid_2 = _S633;
                break;
            }
            if(camera_model_6 == int(3))
            {
                float _S634 = _S632.x;
                if((F32_abs((_S634))) > 3.14159274101257324f)
                {
                    ok_2 = true;
                }
                else
                {
                    ok_2 = (F32_abs((_S632.y))) > 1.57079637050628662f;
                }
                if(ok_2)
                {
                    int3  _S635 = make_int3 (int(0));
                    float3  _S636 = make_float3 ((float)_S635.x, (float)_S635.y, (float)_S635.z);
                    ok_2 = false;
                    mid_2 = _S636;
                    break;
                }
                float lat_24 = _S632.y;
                float cl_24 = (F32_cos((lat_24)));
                float3  _S637 = make_float3 (cl_24 * (F32_sin((_S634))), (F32_sin((lat_24))), cl_24 * (F32_cos((_S634))));
                ok_2 = true;
                mid_2 = _S637;
                break;
            }
            float2  uv_u_24;
            bool _S638 = undistort_point_2(_S632, dist_coeffs_16, int(8), &uv_u_24);
            if(!_S638)
            {
                int3  _S639 = make_int3 (int(0));
                float3  _S640 = make_float3 ((float)_S639.x, (float)_S639.y, (float)_S639.z);
                ok_2 = false;
                mid_2 = _S640;
                break;
            }
            float2  _S641 = uv_u_24;
            if(camera_model_6 == int(1))
            {
                float r_60 = length_0(_S641);
                if(r_60 >= 3.14159274101257324f)
                {
                    int3  _S642 = make_int3 (int(0));
                    float3  _S643 = make_float3 ((float)_S642.x, (float)_S642.y, (float)_S642.z);
                    ok_2 = false;
                    mid_2 = _S643;
                    break;
                }
                if(r_60 < 0.00100000004749745f)
                {
                    s_5 = 1.0f - r_60 * r_60 / 6.0f;
                }
                else
                {
                    s_5 = (F32_sin((r_60))) / r_60;
                }
                mid_2 = make_float3 ((_S641 * make_float2 (s_5)).x, (_S641 * make_float2 (s_5)).y, (F32_cos((r_60))));
            }
            else
            {
                if(camera_model_6 == int(2))
                {
                    float r_61 = length_0(_S641);
                    if(r_61 >= 2.0f)
                    {
                        int3  _S644 = make_int3 (int(0));
                        float3  _S645 = make_float3 ((float)_S644.x, (float)_S644.y, (float)_S644.z);
                        ok_2 = false;
                        mid_2 = _S645;
                        break;
                    }
                    mid_2 = make_float3 ((_S641 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_61 * r_61)))))))).x, (_S641 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_61 * r_61)))))))).y, 1.0f - 0.5f * r_61 * r_61);
                }
                else
                {
                    mid_2 = make_float3 (_S641.x, _S641.y, 1.0f);
                }
            }
            float3  _S646 = normalize_0(mid_2);
            ok_2 = true;
            mid_2 = _S646;
            break;
        }
    }
    else
    {
        ok_2 = false;
    }
    float3  along_9 = r_49[int(2)] - r_49[int(1)];
    float3  _S647 = cross_0(r_49[int(1)], along_9);
    n_2[int(1)] = _S647;
    float3  chord_9 = normalize_0(r_49[int(1)] + r_49[int(2)]);
    if((dot_1(_S647, mid_2)) < 0.0f)
    {
        n_2[int(1)] = cross_0(mid_2 + (mid_2 - chord_9), along_9);
    }
    if(ok_2)
    {
        float2  _S648 = (make_float2 (0.5f) * (hi_2 + _S563) - _S557) / _S558;
        for(;;)
        {
            if(_S560)
            {
                float3  _S649 = make_float3 (0.0f, 0.0f, 1.0f);
                ok_2 = true;
                mid_2 = _S649;
                break;
            }
            if(camera_model_6 == int(3))
            {
                float _S650 = _S648.x;
                if((F32_abs((_S650))) > 3.14159274101257324f)
                {
                    ok_2 = true;
                }
                else
                {
                    ok_2 = (F32_abs((_S648.y))) > 1.57079637050628662f;
                }
                if(ok_2)
                {
                    int3  _S651 = make_int3 (int(0));
                    float3  _S652 = make_float3 ((float)_S651.x, (float)_S651.y, (float)_S651.z);
                    ok_2 = false;
                    mid_2 = _S652;
                    break;
                }
                float lat_25 = _S648.y;
                float cl_25 = (F32_cos((lat_25)));
                float3  _S653 = make_float3 (cl_25 * (F32_sin((_S650))), (F32_sin((lat_25))), cl_25 * (F32_cos((_S650))));
                ok_2 = true;
                mid_2 = _S653;
                break;
            }
            float2  uv_u_25;
            bool _S654 = undistort_point_2(_S648, dist_coeffs_16, int(8), &uv_u_25);
            if(!_S654)
            {
                int3  _S655 = make_int3 (int(0));
                float3  _S656 = make_float3 ((float)_S655.x, (float)_S655.y, (float)_S655.z);
                ok_2 = false;
                mid_2 = _S656;
                break;
            }
            float2  _S657 = uv_u_25;
            if(camera_model_6 == int(1))
            {
                float r_62 = length_0(_S657);
                if(r_62 >= 3.14159274101257324f)
                {
                    int3  _S658 = make_int3 (int(0));
                    float3  _S659 = make_float3 ((float)_S658.x, (float)_S658.y, (float)_S658.z);
                    ok_2 = false;
                    mid_2 = _S659;
                    break;
                }
                if(r_62 < 0.00100000004749745f)
                {
                    s_5 = 1.0f - r_62 * r_62 / 6.0f;
                }
                else
                {
                    s_5 = (F32_sin((r_62))) / r_62;
                }
                mid_2 = make_float3 ((_S657 * make_float2 (s_5)).x, (_S657 * make_float2 (s_5)).y, (F32_cos((r_62))));
            }
            else
            {
                if(camera_model_6 == int(2))
                {
                    float r_63 = length_0(_S657);
                    if(r_63 >= 2.0f)
                    {
                        int3  _S660 = make_int3 (int(0));
                        float3  _S661 = make_float3 ((float)_S660.x, (float)_S660.y, (float)_S660.z);
                        ok_2 = false;
                        mid_2 = _S661;
                        break;
                    }
                    mid_2 = make_float3 ((_S657 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_63 * r_63)))))))).x, (_S657 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_63 * r_63)))))))).y, 1.0f - 0.5f * r_63 * r_63);
                }
                else
                {
                    mid_2 = make_float3 (_S657.x, _S657.y, 1.0f);
                }
            }
            float3  _S662 = normalize_0(mid_2);
            ok_2 = true;
            mid_2 = _S662;
            break;
        }
    }
    else
    {
        ok_2 = false;
    }
    float3  along_10 = r_49[int(3)] - r_49[int(2)];
    float3  _S663 = cross_0(r_49[int(2)], along_10);
    n_2[int(2)] = _S663;
    float3  chord_10 = normalize_0(r_49[int(2)] + r_49[int(3)]);
    if((dot_1(_S663, mid_2)) < 0.0f)
    {
        n_2[int(2)] = cross_0(mid_2 + (mid_2 - chord_10), along_10);
    }
    if(ok_2)
    {
        float2  _S664 = (make_float2 (0.5f) * (_S563 + lo_2) - _S557) / _S558;
        for(;;)
        {
            if(_S560)
            {
                float3  _S665 = make_float3 (0.0f, 0.0f, 1.0f);
                ok_2 = true;
                mid_2 = _S665;
                break;
            }
            if(camera_model_6 == int(3))
            {
                float _S666 = _S664.x;
                if((F32_abs((_S666))) > 3.14159274101257324f)
                {
                    ok_2 = true;
                }
                else
                {
                    ok_2 = (F32_abs((_S664.y))) > 1.57079637050628662f;
                }
                if(ok_2)
                {
                    int3  _S667 = make_int3 (int(0));
                    float3  _S668 = make_float3 ((float)_S667.x, (float)_S667.y, (float)_S667.z);
                    ok_2 = false;
                    mid_2 = _S668;
                    break;
                }
                float lat_26 = _S664.y;
                float cl_26 = (F32_cos((lat_26)));
                float3  _S669 = make_float3 (cl_26 * (F32_sin((_S666))), (F32_sin((lat_26))), cl_26 * (F32_cos((_S666))));
                ok_2 = true;
                mid_2 = _S669;
                break;
            }
            float2  uv_u_26;
            bool _S670 = undistort_point_2(_S664, dist_coeffs_16, int(8), &uv_u_26);
            if(!_S670)
            {
                int3  _S671 = make_int3 (int(0));
                float3  _S672 = make_float3 ((float)_S671.x, (float)_S671.y, (float)_S671.z);
                ok_2 = false;
                mid_2 = _S672;
                break;
            }
            float2  _S673 = uv_u_26;
            if(camera_model_6 == int(1))
            {
                float r_64 = length_0(_S673);
                if(r_64 >= 3.14159274101257324f)
                {
                    int3  _S674 = make_int3 (int(0));
                    float3  _S675 = make_float3 ((float)_S674.x, (float)_S674.y, (float)_S674.z);
                    ok_2 = false;
                    mid_2 = _S675;
                    break;
                }
                if(r_64 < 0.00100000004749745f)
                {
                    s_5 = 1.0f - r_64 * r_64 / 6.0f;
                }
                else
                {
                    s_5 = (F32_sin((r_64))) / r_64;
                }
                mid_2 = make_float3 ((_S673 * make_float2 (s_5)).x, (_S673 * make_float2 (s_5)).y, (F32_cos((r_64))));
            }
            else
            {
                if(camera_model_6 == int(2))
                {
                    float r_65 = length_0(_S673);
                    if(r_65 >= 2.0f)
                    {
                        int3  _S676 = make_int3 (int(0));
                        float3  _S677 = make_float3 ((float)_S676.x, (float)_S676.y, (float)_S676.z);
                        ok_2 = false;
                        mid_2 = _S677;
                        break;
                    }
                    mid_2 = make_float3 ((_S673 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_65 * r_65)))))))).x, (_S673 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_65 * r_65)))))))).y, 1.0f - 0.5f * r_65 * r_65);
                }
                else
                {
                    mid_2 = make_float3 (_S673.x, _S673.y, 1.0f);
                }
            }
            float3  _S678 = normalize_0(mid_2);
            ok_2 = true;
            mid_2 = _S678;
            break;
        }
    }
    else
    {
        ok_2 = false;
    }
    float3  along_11 = *_S559 - r_49[int(3)];
    float3  _S679 = cross_0(r_49[int(3)], along_11);
    n_2[int(3)] = _S679;
    float3  chord_11 = normalize_0(r_49[int(3)] + *_S559);
    if((dot_1(_S679, mid_2)) < 0.0f)
    {
        n_2[int(3)] = cross_0(mid_2 + (mid_2 - chord_11), along_11);
    }
    if(!ok_2)
    {
        return false;
    }
    FixedArray<float3 , 4>  q_6;
    float3  x_23 = cross_0(n_2[int(3)], n_2[int(0)]);
    float xx_8 = dot_1(x_23, x_23);
    if(xx_8 > 9.99999968265522539e-21f)
    {
        float _S680 = (F32_rsqrt((xx_8)));
        if((dot_1(x_23, *_S559)) < 0.0f)
        {
            s_5 = -1.0f;
        }
        else
        {
            s_5 = 1.0f;
        }
        mid_2 = x_23 * make_float3 (_S680 * s_5);
    }
    else
    {
        mid_2 = *_S559;
    }
    q_6[int(0)] = mid_2;
    float3  x_24 = cross_0(n_2[int(0)], n_2[int(1)]);
    float xx_9 = dot_1(x_24, x_24);
    if(xx_9 > 9.99999968265522539e-21f)
    {
        float _S681 = (F32_rsqrt((xx_9)));
        if((dot_1(x_24, r_49[int(1)])) < 0.0f)
        {
            s_5 = -1.0f;
        }
        else
        {
            s_5 = 1.0f;
        }
        mid_2 = x_24 * make_float3 (_S681 * s_5);
    }
    else
    {
        mid_2 = r_49[int(1)];
    }
    q_6[int(1)] = mid_2;
    float3  x_25 = cross_0(n_2[int(1)], n_2[int(2)]);
    float xx_10 = dot_1(x_25, x_25);
    if(xx_10 > 9.99999968265522539e-21f)
    {
        float _S682 = (F32_rsqrt((xx_10)));
        if((dot_1(x_25, r_49[int(2)])) < 0.0f)
        {
            s_5 = -1.0f;
        }
        else
        {
            s_5 = 1.0f;
        }
        mid_2 = x_25 * make_float3 (_S682 * s_5);
    }
    else
    {
        mid_2 = r_49[int(2)];
    }
    q_6[int(2)] = mid_2;
    float3  x_26 = cross_0(n_2[int(2)], n_2[int(3)]);
    float xx_11 = dot_1(x_26, x_26);
    if(xx_11 > 9.99999968265522539e-21f)
    {
        float _S683 = (F32_rsqrt((xx_11)));
        if((dot_1(x_26, r_49[int(3)])) < 0.0f)
        {
            s_5 = -1.0f;
        }
        else
        {
            s_5 = 1.0f;
        }
        mid_2 = x_26 * make_float3 (_S683 * s_5);
    }
    else
    {
        mid_2 = r_49[int(3)];
    }
    q_6[int(3)] = mid_2;
    *q0_2 = q_6[int(0)];
    *q1_2 = q_6[int(1)];
    *q2_2 = q_6[int(2)];
    *q3_2 = q_6[int(3)];
    return true;
}

inline __device__ bool pixel_rect_quad_none(int camera_model_7, float4  intrins_11, FixedArray<float, 1>  dist_coeffs_17, float2  lo_3, float2  hi_3, float3  * q0_3, float3  * q1_3, float3  * q2_3, float3  * q3_3)
{
    FixedArray<float, 1>  _S684 = dist_coeffs_17;
    bool _S685 = pixel_rect_quad_0(camera_model_7, intrins_11, &_S684, lo_3, hi_3, q0_3, q1_3, q2_3, q3_3);
    return _S685;
}

inline __device__ bool is_valid_distortion_opencv(float2  uv_20, FixedArray<float, 4>  dist_coeffs_18)
{
    float2  _S686 = make_float2 (1.0f, 0.0f);
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S687;
    (&_S687)->primal_0 = uv_20;
    (&_S687)->differential_0 = _S686;
    FixedArray<float, 4>  _S688 = dist_coeffs_18;
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S689 = s_fwd_DistOpenCV_distort_0(&_S687, &_S688);
    float2  _S690 = make_float2 (0.0f, 1.0f);
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S691;
    (&_S691)->primal_0 = uv_20;
    (&_S691)->differential_0 = _S690;
    FixedArray<float, 4>  _S692 = dist_coeffs_18;
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S693 = s_fwd_DistOpenCV_distort_0(&_S691, &_S692);
    Matrix<float, 2, 2>  _S694 = transpose_1(makeMatrix<float, 2, 2> (_S689.differential_0, _S693.differential_0));
    float _S695 = (F32_min((determinant_0(_S694)), ((F32_min((_S694.rows[int(0)].x), (_S694.rows[int(1)].y))))));
    bool _S696;
    if(_S695 > 0.25f)
    {
        _S696 = _S695 < 4.0f;
    }
    else
    {
        _S696 = false;
    }
    if(_S696)
    {
        FixedArray<float, 4>  _S697 = dist_coeffs_18;
        float2  _S698 = DistOpenCV_distort_0(uv_20, &_S697);
        _S696 = (dot_0(uv_20, _S698)) >= 0.0f;
    }
    else
    {
        _S696 = false;
    }
    return _S696;
}

inline __device__ bool persp_proj_nav_opencv(float3  p_view_8, float4  intrins_12, FixedArray<float, 4>  dist_coeffs_19, float2  * uv_21)
{
    bool _S699;
    for(;;)
    {
        float2  _S700 = float2 {p_view_8.x, p_view_8.y};
        float _S701 = p_view_8.z;
        float2  uv0_1 = _S700 / make_float2 (_S701);
        if(_S701 < 0.0f)
        {
            _S699 = true;
        }
        else
        {
            float2  _S702 = make_float2 (1.0f, 0.0f);
            DiffPair_vectorx3Cfloatx2C2x3E_0 _S703;
            (&_S703)->primal_0 = uv0_1;
            (&_S703)->differential_0 = _S702;
            FixedArray<float, 4>  _S704 = dist_coeffs_19;
            DiffPair_vectorx3Cfloatx2C2x3E_0 _S705 = s_fwd_DistOpenCV_distort_0(&_S703, &_S704);
            float2  _S706 = make_float2 (0.0f, 1.0f);
            DiffPair_vectorx3Cfloatx2C2x3E_0 _S707;
            (&_S707)->primal_0 = uv0_1;
            (&_S707)->differential_0 = _S706;
            FixedArray<float, 4>  _S708 = dist_coeffs_19;
            DiffPair_vectorx3Cfloatx2C2x3E_0 _S709 = s_fwd_DistOpenCV_distort_0(&_S707, &_S708);
            Matrix<float, 2, 2>  _S710 = transpose_1(makeMatrix<float, 2, 2> (_S705.differential_0, _S709.differential_0));
            float _S711 = (F32_min((determinant_0(_S710)), ((F32_min((_S710.rows[int(0)].x), (_S710.rows[int(1)].y))))));
            if(_S711 > 0.25f)
            {
                _S699 = _S711 < 4.0f;
            }
            else
            {
                _S699 = false;
            }
            if(_S699)
            {
                FixedArray<float, 4>  _S712 = dist_coeffs_19;
                float2  _S713 = DistOpenCV_distort_0(uv0_1, &_S712);
                _S699 = (dot_0(uv0_1, _S713)) >= 0.0f;
            }
            else
            {
                _S699 = false;
            }
            _S699 = !_S699;
        }
        if(_S699)
        {
            *uv_21 = uv0_1;
            _S699 = false;
            break;
        }
        float2  uv_22 = _S700 / make_float2 (_S701);
        FixedArray<float, 4>  _S714 = dist_coeffs_19;
        float2  _S715 = DistOpenCV_distort_0(uv_22, &_S714);
        *uv_21 = make_float2 (intrins_12.x * _S715.x + intrins_12.z, intrins_12.y * _S715.y + intrins_12.w);
        _S699 = true;
        break;
    }
    return _S699;
}

inline __device__ bool fisheye_proj_nav_opencv(float3  p_view_9, float4  intrins_13, FixedArray<float, 4>  dist_coeffs_20, float2  * uv_23)
{
    bool _S716;
    for(;;)
    {
        float2  _S717 = float2 {p_view_9.x, p_view_9.y};
        float r_66 = length_0(_S717);
        float _S718 = p_view_9.z;
        float theta_4 = (F32_atan2((r_66), (_S718)));
        bool _S719 = theta_4 < 0.00100000004749745f;
        if(_S719)
        {
            _S716 = _S718 > 0.0f;
        }
        else
        {
            _S716 = false;
        }
        float2  uv_24;
        if(_S716)
        {
            uv_24 = _S717 * make_float2 ((1.0f - theta_4 * theta_4 / 3.0f) / _S718);
        }
        else
        {
            if(r_66 <= 1.00000000317107685e-30f)
            {
                uv_24 = make_float2 (3.14159274101257324f, 0.0f);
            }
            else
            {
                uv_24 = _S717 * make_float2 (theta_4 / r_66);
            }
        }
        float2  _S720 = make_float2 (1.0f, 0.0f);
        DiffPair_vectorx3Cfloatx2C2x3E_0 _S721;
        (&_S721)->primal_0 = uv_24;
        (&_S721)->differential_0 = _S720;
        FixedArray<float, 4>  _S722 = dist_coeffs_20;
        DiffPair_vectorx3Cfloatx2C2x3E_0 _S723 = s_fwd_DistOpenCV_distort_0(&_S721, &_S722);
        float2  _S724 = make_float2 (0.0f, 1.0f);
        DiffPair_vectorx3Cfloatx2C2x3E_0 _S725;
        (&_S725)->primal_0 = uv_24;
        (&_S725)->differential_0 = _S724;
        FixedArray<float, 4>  _S726 = dist_coeffs_20;
        DiffPair_vectorx3Cfloatx2C2x3E_0 _S727 = s_fwd_DistOpenCV_distort_0(&_S725, &_S726);
        Matrix<float, 2, 2>  _S728 = transpose_1(makeMatrix<float, 2, 2> (_S723.differential_0, _S727.differential_0));
        float _S729 = (F32_min((determinant_0(_S728)), ((F32_min((_S728.rows[int(0)].x), (_S728.rows[int(1)].y))))));
        if(_S729 > 0.25f)
        {
            _S716 = _S729 < 4.0f;
        }
        else
        {
            _S716 = false;
        }
        if(_S716)
        {
            FixedArray<float, 4>  _S730 = dist_coeffs_20;
            float2  _S731 = DistOpenCV_distort_0(uv_24, &_S730);
            _S716 = (dot_0(uv_24, _S731)) >= 0.0f;
        }
        else
        {
            _S716 = false;
        }
        if(!_S716)
        {
            *uv_23 = uv_24;
            _S716 = false;
            break;
        }
        if(_S719)
        {
            _S716 = _S718 > 0.0f;
        }
        else
        {
            _S716 = false;
        }
        if(_S716)
        {
            uv_24 = _S717 * make_float2 ((1.0f - theta_4 * theta_4 / 3.0f) / _S718);
        }
        else
        {
            if(r_66 <= 1.00000000317107685e-30f)
            {
                uv_24 = make_float2 (3.14159274101257324f, 0.0f);
            }
            else
            {
                uv_24 = _S717 * make_float2 (theta_4 / r_66);
            }
        }
        FixedArray<float, 4>  _S732 = dist_coeffs_20;
        float2  _S733 = DistOpenCV_distort_0(uv_24, &_S732);
        *uv_23 = make_float2 (intrins_13.x * _S733.x + intrins_13.z, intrins_13.y * _S733.y + intrins_13.w);
        _S716 = true;
        break;
    }
    return _S716;
}

inline __device__ bool equisolid_proj_nav_opencv(float3  p_view_10, float4  intrins_14, FixedArray<float, 4>  dist_coeffs_21, float2  * uv_25)
{
    bool _S734;
    for(;;)
    {
        float2  _S735 = float2 {p_view_10.x, p_view_10.y};
        float r_67 = length_0(_S735);
        float _S736 = p_view_10.z;
        float theta_5 = (F32_atan2((r_67), (_S736)));
        bool _S737 = theta_5 < 0.00100000004749745f;
        if(_S737)
        {
            _S734 = _S736 > 0.0f;
        }
        else
        {
            _S734 = false;
        }
        float2  uv_26;
        if(_S734)
        {
            uv_26 = _S735 * make_float2 ((1.0f - 0.375f * theta_5 * theta_5) / _S736);
        }
        else
        {
            if(r_67 <= 1.00000000317107685e-30f)
            {
                uv_26 = make_float2 (2.0f, 0.0f);
            }
            else
            {
                uv_26 = _S735 * make_float2 (2.0f * (F32_sin((0.5f * theta_5))) / r_67);
            }
        }
        float2  _S738 = make_float2 (1.0f, 0.0f);
        DiffPair_vectorx3Cfloatx2C2x3E_0 _S739;
        (&_S739)->primal_0 = uv_26;
        (&_S739)->differential_0 = _S738;
        FixedArray<float, 4>  _S740 = dist_coeffs_21;
        DiffPair_vectorx3Cfloatx2C2x3E_0 _S741 = s_fwd_DistOpenCV_distort_0(&_S739, &_S740);
        float2  _S742 = make_float2 (0.0f, 1.0f);
        DiffPair_vectorx3Cfloatx2C2x3E_0 _S743;
        (&_S743)->primal_0 = uv_26;
        (&_S743)->differential_0 = _S742;
        FixedArray<float, 4>  _S744 = dist_coeffs_21;
        DiffPair_vectorx3Cfloatx2C2x3E_0 _S745 = s_fwd_DistOpenCV_distort_0(&_S743, &_S744);
        Matrix<float, 2, 2>  _S746 = transpose_1(makeMatrix<float, 2, 2> (_S741.differential_0, _S745.differential_0));
        float _S747 = (F32_min((determinant_0(_S746)), ((F32_min((_S746.rows[int(0)].x), (_S746.rows[int(1)].y))))));
        if(_S747 > 0.25f)
        {
            _S734 = _S747 < 4.0f;
        }
        else
        {
            _S734 = false;
        }
        if(_S734)
        {
            FixedArray<float, 4>  _S748 = dist_coeffs_21;
            float2  _S749 = DistOpenCV_distort_0(uv_26, &_S748);
            _S734 = (dot_0(uv_26, _S749)) >= 0.0f;
        }
        else
        {
            _S734 = false;
        }
        if(!_S734)
        {
            *uv_25 = uv_26;
            _S734 = false;
            break;
        }
        if(_S737)
        {
            _S734 = _S736 > 0.0f;
        }
        else
        {
            _S734 = false;
        }
        if(_S734)
        {
            uv_26 = _S735 * make_float2 ((1.0f - 0.375f * theta_5 * theta_5) / _S736);
        }
        else
        {
            if(r_67 <= 1.00000000317107685e-30f)
            {
                uv_26 = make_float2 (2.0f, 0.0f);
            }
            else
            {
                uv_26 = _S735 * make_float2 (2.0f * (F32_sin((0.5f * theta_5))) / r_67);
            }
        }
        FixedArray<float, 4>  _S750 = dist_coeffs_21;
        float2  _S751 = DistOpenCV_distort_0(uv_26, &_S750);
        *uv_25 = make_float2 (intrins_14.x * _S751.x + intrins_14.z, intrins_14.y * _S751.y + intrins_14.w);
        _S734 = true;
        break;
    }
    return _S734;
}

inline __device__ Matrix<float, 2, 3>  persp_proj_jac_opencv(float3  p_view_11, float4  intrins_15, FixedArray<float, 4>  dist_coeffs_22)
{
    float2  _S752 = float2 {p_view_11.x, p_view_11.y};
    float _S753 = p_view_11.z;
    float2  _S754 = _S752 * make_float2 (0.0f);
    float _S755 = _S753 * _S753;
    float2  s_diff_uv_5 = (make_float2 (1.0f, 0.0f) * make_float2 (_S753) - _S754) / make_float2 (_S755);
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S756;
    (&_S756)->primal_0 = _S752 / make_float2 (_S753);
    (&_S756)->differential_0 = s_diff_uv_5;
    FixedArray<float, 4>  _S757 = dist_coeffs_22;
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S758 = s_fwd_DistOpenCV_distort_0(&_S756, &_S757);
    float fx_4 = intrins_15.x;
    float fy_4 = intrins_15.y;
    float _S759 = _S758.differential_0.y * fy_4;
    Matrix<float, 2, 3>  J_4;
    *&(((&J_4)->rows + (int(0)))->x) = _S758.differential_0.x * fx_4;
    *&(((&J_4)->rows + (int(1)))->x) = _S759;
    float2  s_diff_uv_6 = (make_float2 (0.0f, 1.0f) * make_float2 (_S753) - _S754) / make_float2 (_S755);
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S760;
    (&_S760)->primal_0 = _S752 / make_float2 (_S753);
    (&_S760)->differential_0 = s_diff_uv_6;
    FixedArray<float, 4>  _S761 = dist_coeffs_22;
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S762 = s_fwd_DistOpenCV_distort_0(&_S760, &_S761);
    float _S763 = _S762.differential_0.y * fy_4;
    *&(((&J_4)->rows + (int(0)))->y) = _S762.differential_0.x * fx_4;
    *&(((&J_4)->rows + (int(1)))->y) = _S763;
    float2  s_diff_uv_7 = (make_float2 (0.0f, 0.0f) * make_float2 (_S753) - _S752) / make_float2 (_S755);
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S764;
    (&_S764)->primal_0 = _S752 / make_float2 (_S753);
    (&_S764)->differential_0 = s_diff_uv_7;
    FixedArray<float, 4>  _S765 = dist_coeffs_22;
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S766 = s_fwd_DistOpenCV_distort_0(&_S764, &_S765);
    float _S767 = _S766.differential_0.y * fy_4;
    *&(((&J_4)->rows + (int(0)))->z) = _S766.differential_0.x * fx_4;
    *&(((&J_4)->rows + (int(1)))->z) = _S767;
    return J_4;
}

inline __device__ Matrix<float, 2, 3>  fisheye_proj_jac_opencv(float3  p_view_12, float4  intrins_16, FixedArray<float, 4>  dist_coeffs_23)
{
    Matrix<float, 2, 3>  J_5;
    float2  _S768 = float2 {p_view_12.x, p_view_12.y};
    float2  _S769 = make_float2 (1.0f, 0.0f);
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S770;
    (&_S770)->primal_0 = _S768;
    (&_S770)->differential_0 = _S769;
    DiffPair_float_0 _S771 = s_fwd_length_impl_0(&_S770);
    float _S772 = p_view_12.z;
    DiffPair_float_0 _S773;
    (&_S773)->primal_0 = _S771.primal_0;
    (&_S773)->differential_0 = _S771.differential_0;
    DiffPair_float_0 _S774;
    (&_S774)->primal_0 = _S772;
    (&_S774)->differential_0 = 0.0f;
    DiffPair_float_0 _S775 = _d_atan2_0(&_S773, &_S774);
    bool _S776;
    if((_S775.primal_0) < 0.00100000004749745f)
    {
        _S776 = _S772 > 0.0f;
    }
    else
    {
        _S776 = false;
    }
    float2  uv_27;
    float2  s_diff_uv_8;
    if(_S776)
    {
        float _S777 = _S775.differential_0 * _S775.primal_0;
        float _S778 = 1.0f - _S775.primal_0 * _S775.primal_0 / 3.0f;
        float _S779 = _S778 / _S772;
        float2  _S780 = _S769 * make_float2 (_S779) + make_float2 (((0.0f - (_S777 + _S777) * 0.3333333432674408f) * _S772 - _S778 * 0.0f) / (_S772 * _S772)) * _S768;
        uv_27 = _S768 * make_float2 (_S779);
        s_diff_uv_8 = _S780;
    }
    else
    {
        if((_S771.primal_0) <= 1.00000000317107685e-30f)
        {
            float2  _S781 = make_float2 (0.0f, 0.0f);
            uv_27 = make_float2 (3.14159274101257324f, 0.0f);
            s_diff_uv_8 = _S781;
        }
        else
        {
            float _S782 = _S775.primal_0 / _S771.primal_0;
            float2  _S783 = _S769 * make_float2 (_S782) + make_float2 ((_S775.differential_0 * _S771.primal_0 - _S775.primal_0 * _S771.differential_0) / (_S771.primal_0 * _S771.primal_0)) * _S768;
            uv_27 = _S768 * make_float2 (_S782);
            s_diff_uv_8 = _S783;
        }
    }
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S784;
    (&_S784)->primal_0 = uv_27;
    (&_S784)->differential_0 = s_diff_uv_8;
    FixedArray<float, 4>  _S785 = dist_coeffs_23;
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S786 = s_fwd_DistOpenCV_distort_0(&_S784, &_S785);
    float fx_5 = intrins_16.x;
    float fy_5 = intrins_16.y;
    float _S787 = _S786.differential_0.y * fy_5;
    *&(((&J_5)->rows + (int(0)))->x) = _S786.differential_0.x * fx_5;
    *&(((&J_5)->rows + (int(1)))->x) = _S787;
    float2  _S788 = make_float2 (0.0f, 1.0f);
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S789;
    (&_S789)->primal_0 = _S768;
    (&_S789)->differential_0 = _S788;
    DiffPair_float_0 _S790 = s_fwd_length_impl_0(&_S789);
    DiffPair_float_0 _S791;
    (&_S791)->primal_0 = _S790.primal_0;
    (&_S791)->differential_0 = _S790.differential_0;
    DiffPair_float_0 _S792;
    (&_S792)->primal_0 = _S772;
    (&_S792)->differential_0 = 0.0f;
    DiffPair_float_0 _S793 = _d_atan2_0(&_S791, &_S792);
    if((_S793.primal_0) < 0.00100000004749745f)
    {
        _S776 = _S772 > 0.0f;
    }
    else
    {
        _S776 = false;
    }
    if(_S776)
    {
        float _S794 = _S793.differential_0 * _S793.primal_0;
        float _S795 = 1.0f - _S793.primal_0 * _S793.primal_0 / 3.0f;
        float _S796 = _S795 / _S772;
        float2  _S797 = _S788 * make_float2 (_S796) + make_float2 (((0.0f - (_S794 + _S794) * 0.3333333432674408f) * _S772 - _S795 * 0.0f) / (_S772 * _S772)) * _S768;
        uv_27 = _S768 * make_float2 (_S796);
        s_diff_uv_8 = _S797;
    }
    else
    {
        if((_S790.primal_0) <= 1.00000000317107685e-30f)
        {
            float2  _S798 = make_float2 (0.0f, 0.0f);
            uv_27 = make_float2 (3.14159274101257324f, 0.0f);
            s_diff_uv_8 = _S798;
        }
        else
        {
            float _S799 = _S793.primal_0 / _S790.primal_0;
            float2  _S800 = _S788 * make_float2 (_S799) + make_float2 ((_S793.differential_0 * _S790.primal_0 - _S793.primal_0 * _S790.differential_0) / (_S790.primal_0 * _S790.primal_0)) * _S768;
            uv_27 = _S768 * make_float2 (_S799);
            s_diff_uv_8 = _S800;
        }
    }
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S801;
    (&_S801)->primal_0 = uv_27;
    (&_S801)->differential_0 = s_diff_uv_8;
    FixedArray<float, 4>  _S802 = dist_coeffs_23;
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S803 = s_fwd_DistOpenCV_distort_0(&_S801, &_S802);
    float _S804 = _S803.differential_0.y * fy_5;
    *&(((&J_5)->rows + (int(0)))->y) = _S803.differential_0.x * fx_5;
    *&(((&J_5)->rows + (int(1)))->y) = _S804;
    float2  _S805 = make_float2 (0.0f, 0.0f);
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S806;
    (&_S806)->primal_0 = _S768;
    (&_S806)->differential_0 = _S805;
    DiffPair_float_0 _S807 = s_fwd_length_impl_0(&_S806);
    DiffPair_float_0 _S808;
    (&_S808)->primal_0 = _S807.primal_0;
    (&_S808)->differential_0 = _S807.differential_0;
    DiffPair_float_0 _S809;
    (&_S809)->primal_0 = _S772;
    (&_S809)->differential_0 = 1.0f;
    DiffPair_float_0 _S810 = _d_atan2_0(&_S808, &_S809);
    if((_S810.primal_0) < 0.00100000004749745f)
    {
        _S776 = _S772 > 0.0f;
    }
    else
    {
        _S776 = false;
    }
    if(_S776)
    {
        float _S811 = _S810.differential_0 * _S810.primal_0;
        float _S812 = 1.0f - _S810.primal_0 * _S810.primal_0 / 3.0f;
        float _S813 = _S812 / _S772;
        float2  _S814 = _S805 * make_float2 (_S813) + make_float2 (((0.0f - (_S811 + _S811) * 0.3333333432674408f) * _S772 - _S812) / (_S772 * _S772)) * _S768;
        uv_27 = _S768 * make_float2 (_S813);
        s_diff_uv_8 = _S814;
    }
    else
    {
        if((_S807.primal_0) <= 1.00000000317107685e-30f)
        {
            uv_27 = make_float2 (3.14159274101257324f, 0.0f);
            s_diff_uv_8 = _S805;
        }
        else
        {
            float _S815 = _S810.primal_0 / _S807.primal_0;
            float2  _S816 = _S805 * make_float2 (_S815) + make_float2 ((_S810.differential_0 * _S807.primal_0 - _S810.primal_0 * _S807.differential_0) / (_S807.primal_0 * _S807.primal_0)) * _S768;
            uv_27 = _S768 * make_float2 (_S815);
            s_diff_uv_8 = _S816;
        }
    }
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S817;
    (&_S817)->primal_0 = uv_27;
    (&_S817)->differential_0 = s_diff_uv_8;
    FixedArray<float, 4>  _S818 = dist_coeffs_23;
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S819 = s_fwd_DistOpenCV_distort_0(&_S817, &_S818);
    float _S820 = _S819.differential_0.y * fy_5;
    *&(((&J_5)->rows + (int(0)))->z) = _S819.differential_0.x * fx_5;
    *&(((&J_5)->rows + (int(1)))->z) = _S820;
    return J_5;
}

inline __device__ Matrix<float, 2, 3>  equisolid_proj_jac_opencv(float3  p_view_13, float4  intrins_17, FixedArray<float, 4>  dist_coeffs_24)
{
    Matrix<float, 2, 3>  J_6;
    float2  _S821 = float2 {p_view_13.x, p_view_13.y};
    float2  _S822 = make_float2 (1.0f, 0.0f);
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S823;
    (&_S823)->primal_0 = _S821;
    (&_S823)->differential_0 = _S822;
    DiffPair_float_0 _S824 = s_fwd_length_impl_0(&_S823);
    float _S825 = p_view_13.z;
    DiffPair_float_0 _S826;
    (&_S826)->primal_0 = _S824.primal_0;
    (&_S826)->differential_0 = _S824.differential_0;
    DiffPair_float_0 _S827;
    (&_S827)->primal_0 = _S825;
    (&_S827)->differential_0 = 0.0f;
    DiffPair_float_0 _S828 = _d_atan2_0(&_S826, &_S827);
    bool _S829;
    if((_S828.primal_0) < 0.00100000004749745f)
    {
        _S829 = _S825 > 0.0f;
    }
    else
    {
        _S829 = false;
    }
    float2  uv_28;
    float2  s_diff_uv_9;
    if(_S829)
    {
        float _S830 = 0.375f * _S828.primal_0;
        float _S831 = 1.0f - _S830 * _S828.primal_0;
        float _S832 = _S831 / _S825;
        float2  _S833 = _S822 * make_float2 (_S832) + make_float2 (((0.0f - (_S828.differential_0 * 0.375f * _S828.primal_0 + _S828.differential_0 * _S830)) * _S825 - _S831 * 0.0f) / (_S825 * _S825)) * _S821;
        uv_28 = _S821 * make_float2 (_S832);
        s_diff_uv_9 = _S833;
    }
    else
    {
        if((_S824.primal_0) <= 1.00000000317107685e-30f)
        {
            float2  _S834 = make_float2 (0.0f, 0.0f);
            uv_28 = make_float2 (2.0f, 0.0f);
            s_diff_uv_9 = _S834;
        }
        else
        {
            float _S835 = _S828.differential_0 * 0.5f;
            DiffPair_float_0 _S836;
            (&_S836)->primal_0 = 0.5f * _S828.primal_0;
            (&_S836)->differential_0 = _S835;
            DiffPair_float_0 _S837 = _d_sin_0(&_S836);
            float _S838 = 2.0f * _S837.primal_0;
            float _S839 = _S838 / _S824.primal_0;
            float2  _S840 = _S822 * make_float2 (_S839) + make_float2 ((_S837.differential_0 * 2.0f * _S824.primal_0 - _S838 * _S824.differential_0) / (_S824.primal_0 * _S824.primal_0)) * _S821;
            uv_28 = _S821 * make_float2 (_S839);
            s_diff_uv_9 = _S840;
        }
    }
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S841;
    (&_S841)->primal_0 = uv_28;
    (&_S841)->differential_0 = s_diff_uv_9;
    FixedArray<float, 4>  _S842 = dist_coeffs_24;
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S843 = s_fwd_DistOpenCV_distort_0(&_S841, &_S842);
    float fx_6 = intrins_17.x;
    float fy_6 = intrins_17.y;
    float _S844 = _S843.differential_0.y * fy_6;
    *&(((&J_6)->rows + (int(0)))->x) = _S843.differential_0.x * fx_6;
    *&(((&J_6)->rows + (int(1)))->x) = _S844;
    float2  _S845 = make_float2 (0.0f, 1.0f);
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S846;
    (&_S846)->primal_0 = _S821;
    (&_S846)->differential_0 = _S845;
    DiffPair_float_0 _S847 = s_fwd_length_impl_0(&_S846);
    DiffPair_float_0 _S848;
    (&_S848)->primal_0 = _S847.primal_0;
    (&_S848)->differential_0 = _S847.differential_0;
    DiffPair_float_0 _S849;
    (&_S849)->primal_0 = _S825;
    (&_S849)->differential_0 = 0.0f;
    DiffPair_float_0 _S850 = _d_atan2_0(&_S848, &_S849);
    if((_S850.primal_0) < 0.00100000004749745f)
    {
        _S829 = _S825 > 0.0f;
    }
    else
    {
        _S829 = false;
    }
    if(_S829)
    {
        float _S851 = 0.375f * _S850.primal_0;
        float _S852 = 1.0f - _S851 * _S850.primal_0;
        float _S853 = _S852 / _S825;
        float2  _S854 = _S845 * make_float2 (_S853) + make_float2 (((0.0f - (_S850.differential_0 * 0.375f * _S850.primal_0 + _S850.differential_0 * _S851)) * _S825 - _S852 * 0.0f) / (_S825 * _S825)) * _S821;
        uv_28 = _S821 * make_float2 (_S853);
        s_diff_uv_9 = _S854;
    }
    else
    {
        if((_S847.primal_0) <= 1.00000000317107685e-30f)
        {
            float2  _S855 = make_float2 (0.0f, 0.0f);
            uv_28 = make_float2 (2.0f, 0.0f);
            s_diff_uv_9 = _S855;
        }
        else
        {
            float _S856 = _S850.differential_0 * 0.5f;
            DiffPair_float_0 _S857;
            (&_S857)->primal_0 = 0.5f * _S850.primal_0;
            (&_S857)->differential_0 = _S856;
            DiffPair_float_0 _S858 = _d_sin_0(&_S857);
            float _S859 = 2.0f * _S858.primal_0;
            float _S860 = _S859 / _S847.primal_0;
            float2  _S861 = _S845 * make_float2 (_S860) + make_float2 ((_S858.differential_0 * 2.0f * _S847.primal_0 - _S859 * _S847.differential_0) / (_S847.primal_0 * _S847.primal_0)) * _S821;
            uv_28 = _S821 * make_float2 (_S860);
            s_diff_uv_9 = _S861;
        }
    }
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S862;
    (&_S862)->primal_0 = uv_28;
    (&_S862)->differential_0 = s_diff_uv_9;
    FixedArray<float, 4>  _S863 = dist_coeffs_24;
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S864 = s_fwd_DistOpenCV_distort_0(&_S862, &_S863);
    float _S865 = _S864.differential_0.y * fy_6;
    *&(((&J_6)->rows + (int(0)))->y) = _S864.differential_0.x * fx_6;
    *&(((&J_6)->rows + (int(1)))->y) = _S865;
    float2  _S866 = make_float2 (0.0f, 0.0f);
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S867;
    (&_S867)->primal_0 = _S821;
    (&_S867)->differential_0 = _S866;
    DiffPair_float_0 _S868 = s_fwd_length_impl_0(&_S867);
    DiffPair_float_0 _S869;
    (&_S869)->primal_0 = _S868.primal_0;
    (&_S869)->differential_0 = _S868.differential_0;
    DiffPair_float_0 _S870;
    (&_S870)->primal_0 = _S825;
    (&_S870)->differential_0 = 1.0f;
    DiffPair_float_0 _S871 = _d_atan2_0(&_S869, &_S870);
    if((_S871.primal_0) < 0.00100000004749745f)
    {
        _S829 = _S825 > 0.0f;
    }
    else
    {
        _S829 = false;
    }
    if(_S829)
    {
        float _S872 = 0.375f * _S871.primal_0;
        float _S873 = 1.0f - _S872 * _S871.primal_0;
        float _S874 = _S873 / _S825;
        float2  _S875 = _S866 * make_float2 (_S874) + make_float2 (((0.0f - (_S871.differential_0 * 0.375f * _S871.primal_0 + _S871.differential_0 * _S872)) * _S825 - _S873) / (_S825 * _S825)) * _S821;
        uv_28 = _S821 * make_float2 (_S874);
        s_diff_uv_9 = _S875;
    }
    else
    {
        if((_S868.primal_0) <= 1.00000000317107685e-30f)
        {
            uv_28 = make_float2 (2.0f, 0.0f);
            s_diff_uv_9 = _S866;
        }
        else
        {
            float _S876 = _S871.differential_0 * 0.5f;
            DiffPair_float_0 _S877;
            (&_S877)->primal_0 = 0.5f * _S871.primal_0;
            (&_S877)->differential_0 = _S876;
            DiffPair_float_0 _S878 = _d_sin_0(&_S877);
            float _S879 = 2.0f * _S878.primal_0;
            float _S880 = _S879 / _S868.primal_0;
            float2  _S881 = _S866 * make_float2 (_S880) + make_float2 ((_S878.differential_0 * 2.0f * _S868.primal_0 - _S879 * _S868.differential_0) / (_S868.primal_0 * _S868.primal_0)) * _S821;
            uv_28 = _S821 * make_float2 (_S880);
            s_diff_uv_9 = _S881;
        }
    }
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S882;
    (&_S882)->primal_0 = uv_28;
    (&_S882)->differential_0 = s_diff_uv_9;
    FixedArray<float, 4>  _S883 = dist_coeffs_24;
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S884 = s_fwd_DistOpenCV_distort_0(&_S882, &_S883);
    float _S885 = _S884.differential_0.y * fy_6;
    *&(((&J_6)->rows + (int(0)))->z) = _S884.differential_0.x * fx_6;
    *&(((&J_6)->rows + (int(1)))->z) = _S885;
    return J_6;
}

inline __device__ float2  distort_point_opencv(float2  uv_29, int camera_model_8, FixedArray<float, 4>  dist_coeffs_25)
{
    float2  _S886;
    for(;;)
    {
        if(camera_model_8 == int(3))
        {
            _S886 = uv_29;
            break;
        }
        float k_1;
        if(camera_model_8 == int(1))
        {
            float r_68 = length_0(uv_29);
            float theta_6 = (F32_atan((r_68)));
            if(r_68 < 0.00100000004749745f)
            {
                k_1 = 1.0f - theta_6 * theta_6 / 6.0f;
            }
            else
            {
                k_1 = theta_6 / r_68;
            }
            _S886 = uv_29 * make_float2 (k_1);
        }
        else
        {
            if(camera_model_8 == int(2))
            {
                float r_69 = length_0(uv_29);
                float theta_7 = (F32_atan((r_69)));
                if(r_69 < 0.00100000004749745f)
                {
                    k_1 = 1.0f - theta_7 * theta_7 / 24.0f;
                }
                else
                {
                    k_1 = 2.0f * (F32_sin((0.5f * theta_7))) / r_69;
                }
                _S886 = uv_29 * make_float2 (k_1);
            }
            else
            {
                _S886 = uv_29;
            }
        }
        FixedArray<float, 4>  _S887 = dist_coeffs_25;
        float2  _S888 = DistOpenCV_distort_0(_S886, &_S887);
        _S886 = _S888;
        break;
    }
    return _S886;
}

inline __device__ bool undistort_point_opencv(float2  uv_30, int camera_model_9, FixedArray<float, 4>  dist_coeffs_26, float2  * uv_undist_4)
{
    bool _S889;
    for(;;)
    {
        *uv_undist_4 = make_float2 (0.0f);
        if(camera_model_9 == int(3))
        {
            float lon_2 = uv_30.x;
            float lat_27 = uv_30.y;
            float cl_27 = (F32_cos((lat_27)));
            *uv_undist_4 = make_float2 (cl_27 * (F32_sin((lon_2))), (F32_sin((lat_27)))) / make_float2 ((F32_max((cl_27 * (F32_cos((lon_2)))), (9.999999960041972e-13f))));
            _S889 = true;
            break;
        }
        FixedArray<float, 4>  _S890 = dist_coeffs_26;
        float2  uv_u_27;
        bool _S891 = undistort_point_1(uv_30, &_S890, int(8), &uv_u_27);
        if(!_S891)
        {
            _S889 = false;
            break;
        }
        float2  _S892 = uv_u_27;
        float3  raydir_3;
        if(camera_model_9 == int(1))
        {
            float r_70 = length_0(_S892);
            float s_6;
            if(r_70 < 0.00100000004749745f)
            {
                s_6 = 1.0f - r_70 * r_70 / 6.0f;
            }
            else
            {
                s_6 = (F32_sin((r_70))) / r_70;
            }
            raydir_3 = make_float3 ((_S892 * make_float2 (s_6)).x, (_S892 * make_float2 (s_6)).y, (F32_cos((r_70))));
        }
        else
        {
            if(camera_model_9 == int(2))
            {
                float r_71 = length_0(_S892);
                raydir_3 = make_float3 ((_S892 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_71 * r_71)))))))).x, (_S892 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_71 * r_71)))))))).y, 1.0f - 0.5f * r_71 * r_71);
            }
            else
            {
                raydir_3 = make_float3 (_S892.x, _S892.y, 1.0f);
            }
        }
        *uv_undist_4 = float2 {raydir_3.x, raydir_3.y} / make_float2 ((F32_max((raydir_3.z), (9.999999960041972e-13f))));
        _S889 = true;
        break;
    }
    return _S889;
}

inline __device__ bool unproject_point_opencv(float2  uv_31, int camera_model_10, FixedArray<float, 4>  dist_coeffs_27, float3  * raydir_4)
{
    bool _S893;
    for(;;)
    {
        if(camera_model_10 == int(4))
        {
            *raydir_4 = make_float3 (0.0f, 0.0f, 1.0f);
            _S893 = true;
            break;
        }
        int3  _S894 = make_int3 (int(0));
        float3  _S895 = make_float3 ((float)_S894.x, (float)_S894.y, (float)_S894.z);
        *raydir_4 = _S895;
        if(camera_model_10 == int(3))
        {
            float lon_3 = uv_31.x;
            float lat_28 = uv_31.y;
            float cl_28 = (F32_cos((lat_28)));
            *raydir_4 = make_float3 (cl_28 * (F32_sin((lon_3))), (F32_sin((lat_28))), cl_28 * (F32_cos((lon_3))));
            _S893 = true;
            break;
        }
        FixedArray<float, 4>  _S896 = dist_coeffs_27;
        float2  uv_u_28;
        bool _S897 = undistort_point_1(uv_31, &_S896, int(8), &uv_u_28);
        if(!_S897)
        {
            _S893 = false;
            break;
        }
        float2  _S898 = uv_u_28;
        if(camera_model_10 == int(1))
        {
            float r_72 = length_0(_S898);
            float s_7;
            if(r_72 < 0.00100000004749745f)
            {
                s_7 = 1.0f - r_72 * r_72 / 6.0f;
            }
            else
            {
                s_7 = (F32_sin((r_72))) / r_72;
            }
            *raydir_4 = make_float3 ((_S898 * make_float2 (s_7)).x, (_S898 * make_float2 (s_7)).y, (F32_cos((r_72))));
        }
        else
        {
            if(camera_model_10 == int(2))
            {
                float r_73 = length_0(_S898);
                *raydir_4 = make_float3 ((_S898 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_73 * r_73)))))))).x, (_S898 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_73 * r_73)))))))).y, 1.0f - 0.5f * r_73 * r_73);
            }
            else
            {
                *raydir_4 = make_float3 (_S898.x, _S898.y, 1.0f);
            }
        }
        _S893 = true;
        break;
    }
    return _S893;
}

inline __device__ bool generate_ray_opencv(float2  uv_32, int camera_model_11, FixedArray<float, 4>  dist_coeffs_28, float3  * raydir_5)
{
    bool _S899;
    for(;;)
    {
        if(camera_model_11 == int(4))
        {
            *raydir_5 = make_float3 (0.0f, 0.0f, 1.0f);
            _S899 = true;
            break;
        }
        if(camera_model_11 == int(3))
        {
            float _S900 = uv_32.x;
            if((F32_abs((_S900))) > 3.14159274101257324f)
            {
                _S899 = true;
            }
            else
            {
                _S899 = (F32_abs((uv_32.y))) > 1.57079637050628662f;
            }
            if(_S899)
            {
                int3  _S901 = make_int3 (int(0));
                float3  _S902 = make_float3 ((float)_S901.x, (float)_S901.y, (float)_S901.z);
                *raydir_5 = _S902;
                _S899 = false;
                break;
            }
            float lat_29 = uv_32.y;
            float cl_29 = (F32_cos((lat_29)));
            *raydir_5 = make_float3 (cl_29 * (F32_sin((_S900))), (F32_sin((lat_29))), cl_29 * (F32_cos((_S900))));
            _S899 = true;
            break;
        }
        FixedArray<float, 4>  _S903 = dist_coeffs_28;
        float2  uv_u_29;
        bool _S904 = undistort_point_1(uv_32, &_S903, int(8), &uv_u_29);
        if(!_S904)
        {
            int3  _S905 = make_int3 (int(0));
            float3  _S906 = make_float3 ((float)_S905.x, (float)_S905.y, (float)_S905.z);
            *raydir_5 = _S906;
            _S899 = false;
            break;
        }
        float2  _S907 = uv_u_29;
        if(camera_model_11 == int(1))
        {
            float r_74 = length_0(_S907);
            if(r_74 >= 3.14159274101257324f)
            {
                int3  _S908 = make_int3 (int(0));
                float3  _S909 = make_float3 ((float)_S908.x, (float)_S908.y, (float)_S908.z);
                *raydir_5 = _S909;
                _S899 = false;
                break;
            }
            float s_8;
            if(r_74 < 0.00100000004749745f)
            {
                s_8 = 1.0f - r_74 * r_74 / 6.0f;
            }
            else
            {
                s_8 = (F32_sin((r_74))) / r_74;
            }
            *raydir_5 = make_float3 ((_S907 * make_float2 (s_8)).x, (_S907 * make_float2 (s_8)).y, (F32_cos((r_74))));
        }
        else
        {
            if(camera_model_11 == int(2))
            {
                float r_75 = length_0(_S907);
                if(r_75 >= 2.0f)
                {
                    int3  _S910 = make_int3 (int(0));
                    float3  _S911 = make_float3 ((float)_S910.x, (float)_S910.y, (float)_S910.z);
                    *raydir_5 = _S911;
                    _S899 = false;
                    break;
                }
                *raydir_5 = make_float3 ((_S907 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_75 * r_75)))))))).x, (_S907 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_75 * r_75)))))))).y, 1.0f - 0.5f * r_75 * r_75);
            }
            else
            {
                *raydir_5 = make_float3 (_S907.x, _S907.y, 1.0f);
            }
        }
        *raydir_5 = normalize_0(*raydir_5);
        _S899 = true;
        break;
    }
    return _S899;
}

inline __device__ bool pixel_rect_quad_opencv(int camera_model_12, float4  intrins_18, FixedArray<float, 4>  dist_coeffs_29, float2  lo_4, float2  hi_4, float3  * q0_4, float3  * q1_4, float3  * q2_4, float3  * q3_4)
{
    FixedArray<float, 4>  _S912 = dist_coeffs_29;
    bool _S913 = pixel_rect_quad_1(camera_model_12, intrins_18, &_S912, lo_4, hi_4, q0_4, q1_4, q2_4, q3_4);
    return _S913;
}

inline __device__ bool is_valid_distortion_prism(float2  uv_33, FixedArray<float, 8>  dist_coeffs_30)
{
    float2  _S914 = make_float2 (1.0f, 0.0f);
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S915;
    (&_S915)->primal_0 = uv_33;
    (&_S915)->differential_0 = _S914;
    FixedArray<float, 8>  _S916 = dist_coeffs_30;
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S917 = s_fwd_DistThinPrism_distort_0(&_S915, &_S916);
    float2  _S918 = make_float2 (0.0f, 1.0f);
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S919;
    (&_S919)->primal_0 = uv_33;
    (&_S919)->differential_0 = _S918;
    FixedArray<float, 8>  _S920 = dist_coeffs_30;
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S921 = s_fwd_DistThinPrism_distort_0(&_S919, &_S920);
    Matrix<float, 2, 2>  _S922 = transpose_1(makeMatrix<float, 2, 2> (_S917.differential_0, _S921.differential_0));
    float _S923 = (F32_min((determinant_0(_S922)), ((F32_min((_S922.rows[int(0)].x), (_S922.rows[int(1)].y))))));
    bool _S924;
    if(_S923 > 0.25f)
    {
        _S924 = _S923 < 4.0f;
    }
    else
    {
        _S924 = false;
    }
    if(_S924)
    {
        FixedArray<float, 8>  _S925 = dist_coeffs_30;
        float2  _S926 = DistThinPrism_distort_0(uv_33, &_S925);
        _S924 = (dot_0(uv_33, _S926)) >= 0.0f;
    }
    else
    {
        _S924 = false;
    }
    return _S924;
}

inline __device__ bool persp_proj_nav_prism(float3  p_view_14, float4  intrins_19, FixedArray<float, 8>  dist_coeffs_31, float2  * uv_34)
{
    bool _S927;
    for(;;)
    {
        float2  _S928 = float2 {p_view_14.x, p_view_14.y};
        float _S929 = p_view_14.z;
        float2  uv0_2 = _S928 / make_float2 (_S929);
        if(_S929 < 0.0f)
        {
            _S927 = true;
        }
        else
        {
            float2  _S930 = make_float2 (1.0f, 0.0f);
            DiffPair_vectorx3Cfloatx2C2x3E_0 _S931;
            (&_S931)->primal_0 = uv0_2;
            (&_S931)->differential_0 = _S930;
            FixedArray<float, 8>  _S932 = dist_coeffs_31;
            DiffPair_vectorx3Cfloatx2C2x3E_0 _S933 = s_fwd_DistThinPrism_distort_0(&_S931, &_S932);
            float2  _S934 = make_float2 (0.0f, 1.0f);
            DiffPair_vectorx3Cfloatx2C2x3E_0 _S935;
            (&_S935)->primal_0 = uv0_2;
            (&_S935)->differential_0 = _S934;
            FixedArray<float, 8>  _S936 = dist_coeffs_31;
            DiffPair_vectorx3Cfloatx2C2x3E_0 _S937 = s_fwd_DistThinPrism_distort_0(&_S935, &_S936);
            Matrix<float, 2, 2>  _S938 = transpose_1(makeMatrix<float, 2, 2> (_S933.differential_0, _S937.differential_0));
            float _S939 = (F32_min((determinant_0(_S938)), ((F32_min((_S938.rows[int(0)].x), (_S938.rows[int(1)].y))))));
            if(_S939 > 0.25f)
            {
                _S927 = _S939 < 4.0f;
            }
            else
            {
                _S927 = false;
            }
            if(_S927)
            {
                FixedArray<float, 8>  _S940 = dist_coeffs_31;
                float2  _S941 = DistThinPrism_distort_0(uv0_2, &_S940);
                _S927 = (dot_0(uv0_2, _S941)) >= 0.0f;
            }
            else
            {
                _S927 = false;
            }
            _S927 = !_S927;
        }
        if(_S927)
        {
            *uv_34 = uv0_2;
            _S927 = false;
            break;
        }
        float2  uv_35 = _S928 / make_float2 (_S929);
        FixedArray<float, 8>  _S942 = dist_coeffs_31;
        float2  _S943 = DistThinPrism_distort_0(uv_35, &_S942);
        *uv_34 = make_float2 (intrins_19.x * _S943.x + intrins_19.z, intrins_19.y * _S943.y + intrins_19.w);
        _S927 = true;
        break;
    }
    return _S927;
}

inline __device__ bool fisheye_proj_nav_prism(float3  p_view_15, float4  intrins_20, FixedArray<float, 8>  dist_coeffs_32, float2  * uv_36)
{
    bool _S944;
    for(;;)
    {
        float2  _S945 = float2 {p_view_15.x, p_view_15.y};
        float r_76 = length_0(_S945);
        float _S946 = p_view_15.z;
        float theta_8 = (F32_atan2((r_76), (_S946)));
        bool _S947 = theta_8 < 0.00100000004749745f;
        if(_S947)
        {
            _S944 = _S946 > 0.0f;
        }
        else
        {
            _S944 = false;
        }
        float2  uv_37;
        if(_S944)
        {
            uv_37 = _S945 * make_float2 ((1.0f - theta_8 * theta_8 / 3.0f) / _S946);
        }
        else
        {
            if(r_76 <= 1.00000000317107685e-30f)
            {
                uv_37 = make_float2 (3.14159274101257324f, 0.0f);
            }
            else
            {
                uv_37 = _S945 * make_float2 (theta_8 / r_76);
            }
        }
        float2  _S948 = make_float2 (1.0f, 0.0f);
        DiffPair_vectorx3Cfloatx2C2x3E_0 _S949;
        (&_S949)->primal_0 = uv_37;
        (&_S949)->differential_0 = _S948;
        FixedArray<float, 8>  _S950 = dist_coeffs_32;
        DiffPair_vectorx3Cfloatx2C2x3E_0 _S951 = s_fwd_DistThinPrism_distort_0(&_S949, &_S950);
        float2  _S952 = make_float2 (0.0f, 1.0f);
        DiffPair_vectorx3Cfloatx2C2x3E_0 _S953;
        (&_S953)->primal_0 = uv_37;
        (&_S953)->differential_0 = _S952;
        FixedArray<float, 8>  _S954 = dist_coeffs_32;
        DiffPair_vectorx3Cfloatx2C2x3E_0 _S955 = s_fwd_DistThinPrism_distort_0(&_S953, &_S954);
        Matrix<float, 2, 2>  _S956 = transpose_1(makeMatrix<float, 2, 2> (_S951.differential_0, _S955.differential_0));
        float _S957 = (F32_min((determinant_0(_S956)), ((F32_min((_S956.rows[int(0)].x), (_S956.rows[int(1)].y))))));
        if(_S957 > 0.25f)
        {
            _S944 = _S957 < 4.0f;
        }
        else
        {
            _S944 = false;
        }
        if(_S944)
        {
            FixedArray<float, 8>  _S958 = dist_coeffs_32;
            float2  _S959 = DistThinPrism_distort_0(uv_37, &_S958);
            _S944 = (dot_0(uv_37, _S959)) >= 0.0f;
        }
        else
        {
            _S944 = false;
        }
        if(!_S944)
        {
            *uv_36 = uv_37;
            _S944 = false;
            break;
        }
        if(_S947)
        {
            _S944 = _S946 > 0.0f;
        }
        else
        {
            _S944 = false;
        }
        if(_S944)
        {
            uv_37 = _S945 * make_float2 ((1.0f - theta_8 * theta_8 / 3.0f) / _S946);
        }
        else
        {
            if(r_76 <= 1.00000000317107685e-30f)
            {
                uv_37 = make_float2 (3.14159274101257324f, 0.0f);
            }
            else
            {
                uv_37 = _S945 * make_float2 (theta_8 / r_76);
            }
        }
        FixedArray<float, 8>  _S960 = dist_coeffs_32;
        float2  _S961 = DistThinPrism_distort_0(uv_37, &_S960);
        *uv_36 = make_float2 (intrins_20.x * _S961.x + intrins_20.z, intrins_20.y * _S961.y + intrins_20.w);
        _S944 = true;
        break;
    }
    return _S944;
}

inline __device__ bool equisolid_proj_nav_prism(float3  p_view_16, float4  intrins_21, FixedArray<float, 8>  dist_coeffs_33, float2  * uv_38)
{
    bool _S962;
    for(;;)
    {
        float2  _S963 = float2 {p_view_16.x, p_view_16.y};
        float r_77 = length_0(_S963);
        float _S964 = p_view_16.z;
        float theta_9 = (F32_atan2((r_77), (_S964)));
        bool _S965 = theta_9 < 0.00100000004749745f;
        if(_S965)
        {
            _S962 = _S964 > 0.0f;
        }
        else
        {
            _S962 = false;
        }
        float2  uv_39;
        if(_S962)
        {
            uv_39 = _S963 * make_float2 ((1.0f - 0.375f * theta_9 * theta_9) / _S964);
        }
        else
        {
            if(r_77 <= 1.00000000317107685e-30f)
            {
                uv_39 = make_float2 (2.0f, 0.0f);
            }
            else
            {
                uv_39 = _S963 * make_float2 (2.0f * (F32_sin((0.5f * theta_9))) / r_77);
            }
        }
        float2  _S966 = make_float2 (1.0f, 0.0f);
        DiffPair_vectorx3Cfloatx2C2x3E_0 _S967;
        (&_S967)->primal_0 = uv_39;
        (&_S967)->differential_0 = _S966;
        FixedArray<float, 8>  _S968 = dist_coeffs_33;
        DiffPair_vectorx3Cfloatx2C2x3E_0 _S969 = s_fwd_DistThinPrism_distort_0(&_S967, &_S968);
        float2  _S970 = make_float2 (0.0f, 1.0f);
        DiffPair_vectorx3Cfloatx2C2x3E_0 _S971;
        (&_S971)->primal_0 = uv_39;
        (&_S971)->differential_0 = _S970;
        FixedArray<float, 8>  _S972 = dist_coeffs_33;
        DiffPair_vectorx3Cfloatx2C2x3E_0 _S973 = s_fwd_DistThinPrism_distort_0(&_S971, &_S972);
        Matrix<float, 2, 2>  _S974 = transpose_1(makeMatrix<float, 2, 2> (_S969.differential_0, _S973.differential_0));
        float _S975 = (F32_min((determinant_0(_S974)), ((F32_min((_S974.rows[int(0)].x), (_S974.rows[int(1)].y))))));
        if(_S975 > 0.25f)
        {
            _S962 = _S975 < 4.0f;
        }
        else
        {
            _S962 = false;
        }
        if(_S962)
        {
            FixedArray<float, 8>  _S976 = dist_coeffs_33;
            float2  _S977 = DistThinPrism_distort_0(uv_39, &_S976);
            _S962 = (dot_0(uv_39, _S977)) >= 0.0f;
        }
        else
        {
            _S962 = false;
        }
        if(!_S962)
        {
            *uv_38 = uv_39;
            _S962 = false;
            break;
        }
        if(_S965)
        {
            _S962 = _S964 > 0.0f;
        }
        else
        {
            _S962 = false;
        }
        if(_S962)
        {
            uv_39 = _S963 * make_float2 ((1.0f - 0.375f * theta_9 * theta_9) / _S964);
        }
        else
        {
            if(r_77 <= 1.00000000317107685e-30f)
            {
                uv_39 = make_float2 (2.0f, 0.0f);
            }
            else
            {
                uv_39 = _S963 * make_float2 (2.0f * (F32_sin((0.5f * theta_9))) / r_77);
            }
        }
        FixedArray<float, 8>  _S978 = dist_coeffs_33;
        float2  _S979 = DistThinPrism_distort_0(uv_39, &_S978);
        *uv_38 = make_float2 (intrins_21.x * _S979.x + intrins_21.z, intrins_21.y * _S979.y + intrins_21.w);
        _S962 = true;
        break;
    }
    return _S962;
}

inline __device__ Matrix<float, 2, 3>  persp_proj_jac_prism(float3  p_view_17, float4  intrins_22, FixedArray<float, 8>  dist_coeffs_34)
{
    float2  _S980 = float2 {p_view_17.x, p_view_17.y};
    float _S981 = p_view_17.z;
    float2  _S982 = _S980 * make_float2 (0.0f);
    float _S983 = _S981 * _S981;
    float2  s_diff_uv_10 = (make_float2 (1.0f, 0.0f) * make_float2 (_S981) - _S982) / make_float2 (_S983);
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S984;
    (&_S984)->primal_0 = _S980 / make_float2 (_S981);
    (&_S984)->differential_0 = s_diff_uv_10;
    FixedArray<float, 8>  _S985 = dist_coeffs_34;
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S986 = s_fwd_DistThinPrism_distort_0(&_S984, &_S985);
    float fx_7 = intrins_22.x;
    float fy_7 = intrins_22.y;
    float _S987 = _S986.differential_0.y * fy_7;
    Matrix<float, 2, 3>  J_7;
    *&(((&J_7)->rows + (int(0)))->x) = _S986.differential_0.x * fx_7;
    *&(((&J_7)->rows + (int(1)))->x) = _S987;
    float2  s_diff_uv_11 = (make_float2 (0.0f, 1.0f) * make_float2 (_S981) - _S982) / make_float2 (_S983);
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S988;
    (&_S988)->primal_0 = _S980 / make_float2 (_S981);
    (&_S988)->differential_0 = s_diff_uv_11;
    FixedArray<float, 8>  _S989 = dist_coeffs_34;
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S990 = s_fwd_DistThinPrism_distort_0(&_S988, &_S989);
    float _S991 = _S990.differential_0.y * fy_7;
    *&(((&J_7)->rows + (int(0)))->y) = _S990.differential_0.x * fx_7;
    *&(((&J_7)->rows + (int(1)))->y) = _S991;
    float2  s_diff_uv_12 = (make_float2 (0.0f, 0.0f) * make_float2 (_S981) - _S980) / make_float2 (_S983);
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S992;
    (&_S992)->primal_0 = _S980 / make_float2 (_S981);
    (&_S992)->differential_0 = s_diff_uv_12;
    FixedArray<float, 8>  _S993 = dist_coeffs_34;
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S994 = s_fwd_DistThinPrism_distort_0(&_S992, &_S993);
    float _S995 = _S994.differential_0.y * fy_7;
    *&(((&J_7)->rows + (int(0)))->z) = _S994.differential_0.x * fx_7;
    *&(((&J_7)->rows + (int(1)))->z) = _S995;
    return J_7;
}

inline __device__ Matrix<float, 2, 3>  fisheye_proj_jac_prism(float3  p_view_18, float4  intrins_23, FixedArray<float, 8>  dist_coeffs_35)
{
    Matrix<float, 2, 3>  J_8;
    float2  _S996 = float2 {p_view_18.x, p_view_18.y};
    float2  _S997 = make_float2 (1.0f, 0.0f);
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S998;
    (&_S998)->primal_0 = _S996;
    (&_S998)->differential_0 = _S997;
    DiffPair_float_0 _S999 = s_fwd_length_impl_0(&_S998);
    float _S1000 = p_view_18.z;
    DiffPair_float_0 _S1001;
    (&_S1001)->primal_0 = _S999.primal_0;
    (&_S1001)->differential_0 = _S999.differential_0;
    DiffPair_float_0 _S1002;
    (&_S1002)->primal_0 = _S1000;
    (&_S1002)->differential_0 = 0.0f;
    DiffPair_float_0 _S1003 = _d_atan2_0(&_S1001, &_S1002);
    bool _S1004;
    if((_S1003.primal_0) < 0.00100000004749745f)
    {
        _S1004 = _S1000 > 0.0f;
    }
    else
    {
        _S1004 = false;
    }
    float2  uv_40;
    float2  s_diff_uv_13;
    if(_S1004)
    {
        float _S1005 = _S1003.differential_0 * _S1003.primal_0;
        float _S1006 = 1.0f - _S1003.primal_0 * _S1003.primal_0 / 3.0f;
        float _S1007 = _S1006 / _S1000;
        float2  _S1008 = _S997 * make_float2 (_S1007) + make_float2 (((0.0f - (_S1005 + _S1005) * 0.3333333432674408f) * _S1000 - _S1006 * 0.0f) / (_S1000 * _S1000)) * _S996;
        uv_40 = _S996 * make_float2 (_S1007);
        s_diff_uv_13 = _S1008;
    }
    else
    {
        if((_S999.primal_0) <= 1.00000000317107685e-30f)
        {
            float2  _S1009 = make_float2 (0.0f, 0.0f);
            uv_40 = make_float2 (3.14159274101257324f, 0.0f);
            s_diff_uv_13 = _S1009;
        }
        else
        {
            float _S1010 = _S1003.primal_0 / _S999.primal_0;
            float2  _S1011 = _S997 * make_float2 (_S1010) + make_float2 ((_S1003.differential_0 * _S999.primal_0 - _S1003.primal_0 * _S999.differential_0) / (_S999.primal_0 * _S999.primal_0)) * _S996;
            uv_40 = _S996 * make_float2 (_S1010);
            s_diff_uv_13 = _S1011;
        }
    }
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S1012;
    (&_S1012)->primal_0 = uv_40;
    (&_S1012)->differential_0 = s_diff_uv_13;
    FixedArray<float, 8>  _S1013 = dist_coeffs_35;
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S1014 = s_fwd_DistThinPrism_distort_0(&_S1012, &_S1013);
    float fx_8 = intrins_23.x;
    float fy_8 = intrins_23.y;
    float _S1015 = _S1014.differential_0.y * fy_8;
    *&(((&J_8)->rows + (int(0)))->x) = _S1014.differential_0.x * fx_8;
    *&(((&J_8)->rows + (int(1)))->x) = _S1015;
    float2  _S1016 = make_float2 (0.0f, 1.0f);
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S1017;
    (&_S1017)->primal_0 = _S996;
    (&_S1017)->differential_0 = _S1016;
    DiffPair_float_0 _S1018 = s_fwd_length_impl_0(&_S1017);
    DiffPair_float_0 _S1019;
    (&_S1019)->primal_0 = _S1018.primal_0;
    (&_S1019)->differential_0 = _S1018.differential_0;
    DiffPair_float_0 _S1020;
    (&_S1020)->primal_0 = _S1000;
    (&_S1020)->differential_0 = 0.0f;
    DiffPair_float_0 _S1021 = _d_atan2_0(&_S1019, &_S1020);
    if((_S1021.primal_0) < 0.00100000004749745f)
    {
        _S1004 = _S1000 > 0.0f;
    }
    else
    {
        _S1004 = false;
    }
    if(_S1004)
    {
        float _S1022 = _S1021.differential_0 * _S1021.primal_0;
        float _S1023 = 1.0f - _S1021.primal_0 * _S1021.primal_0 / 3.0f;
        float _S1024 = _S1023 / _S1000;
        float2  _S1025 = _S1016 * make_float2 (_S1024) + make_float2 (((0.0f - (_S1022 + _S1022) * 0.3333333432674408f) * _S1000 - _S1023 * 0.0f) / (_S1000 * _S1000)) * _S996;
        uv_40 = _S996 * make_float2 (_S1024);
        s_diff_uv_13 = _S1025;
    }
    else
    {
        if((_S1018.primal_0) <= 1.00000000317107685e-30f)
        {
            float2  _S1026 = make_float2 (0.0f, 0.0f);
            uv_40 = make_float2 (3.14159274101257324f, 0.0f);
            s_diff_uv_13 = _S1026;
        }
        else
        {
            float _S1027 = _S1021.primal_0 / _S1018.primal_0;
            float2  _S1028 = _S1016 * make_float2 (_S1027) + make_float2 ((_S1021.differential_0 * _S1018.primal_0 - _S1021.primal_0 * _S1018.differential_0) / (_S1018.primal_0 * _S1018.primal_0)) * _S996;
            uv_40 = _S996 * make_float2 (_S1027);
            s_diff_uv_13 = _S1028;
        }
    }
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S1029;
    (&_S1029)->primal_0 = uv_40;
    (&_S1029)->differential_0 = s_diff_uv_13;
    FixedArray<float, 8>  _S1030 = dist_coeffs_35;
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S1031 = s_fwd_DistThinPrism_distort_0(&_S1029, &_S1030);
    float _S1032 = _S1031.differential_0.y * fy_8;
    *&(((&J_8)->rows + (int(0)))->y) = _S1031.differential_0.x * fx_8;
    *&(((&J_8)->rows + (int(1)))->y) = _S1032;
    float2  _S1033 = make_float2 (0.0f, 0.0f);
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S1034;
    (&_S1034)->primal_0 = _S996;
    (&_S1034)->differential_0 = _S1033;
    DiffPair_float_0 _S1035 = s_fwd_length_impl_0(&_S1034);
    DiffPair_float_0 _S1036;
    (&_S1036)->primal_0 = _S1035.primal_0;
    (&_S1036)->differential_0 = _S1035.differential_0;
    DiffPair_float_0 _S1037;
    (&_S1037)->primal_0 = _S1000;
    (&_S1037)->differential_0 = 1.0f;
    DiffPair_float_0 _S1038 = _d_atan2_0(&_S1036, &_S1037);
    if((_S1038.primal_0) < 0.00100000004749745f)
    {
        _S1004 = _S1000 > 0.0f;
    }
    else
    {
        _S1004 = false;
    }
    if(_S1004)
    {
        float _S1039 = _S1038.differential_0 * _S1038.primal_0;
        float _S1040 = 1.0f - _S1038.primal_0 * _S1038.primal_0 / 3.0f;
        float _S1041 = _S1040 / _S1000;
        float2  _S1042 = _S1033 * make_float2 (_S1041) + make_float2 (((0.0f - (_S1039 + _S1039) * 0.3333333432674408f) * _S1000 - _S1040) / (_S1000 * _S1000)) * _S996;
        uv_40 = _S996 * make_float2 (_S1041);
        s_diff_uv_13 = _S1042;
    }
    else
    {
        if((_S1035.primal_0) <= 1.00000000317107685e-30f)
        {
            uv_40 = make_float2 (3.14159274101257324f, 0.0f);
            s_diff_uv_13 = _S1033;
        }
        else
        {
            float _S1043 = _S1038.primal_0 / _S1035.primal_0;
            float2  _S1044 = _S1033 * make_float2 (_S1043) + make_float2 ((_S1038.differential_0 * _S1035.primal_0 - _S1038.primal_0 * _S1035.differential_0) / (_S1035.primal_0 * _S1035.primal_0)) * _S996;
            uv_40 = _S996 * make_float2 (_S1043);
            s_diff_uv_13 = _S1044;
        }
    }
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S1045;
    (&_S1045)->primal_0 = uv_40;
    (&_S1045)->differential_0 = s_diff_uv_13;
    FixedArray<float, 8>  _S1046 = dist_coeffs_35;
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S1047 = s_fwd_DistThinPrism_distort_0(&_S1045, &_S1046);
    float _S1048 = _S1047.differential_0.y * fy_8;
    *&(((&J_8)->rows + (int(0)))->z) = _S1047.differential_0.x * fx_8;
    *&(((&J_8)->rows + (int(1)))->z) = _S1048;
    return J_8;
}

inline __device__ Matrix<float, 2, 3>  equisolid_proj_jac_prism(float3  p_view_19, float4  intrins_24, FixedArray<float, 8>  dist_coeffs_36)
{
    Matrix<float, 2, 3>  J_9;
    float2  _S1049 = float2 {p_view_19.x, p_view_19.y};
    float2  _S1050 = make_float2 (1.0f, 0.0f);
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S1051;
    (&_S1051)->primal_0 = _S1049;
    (&_S1051)->differential_0 = _S1050;
    DiffPair_float_0 _S1052 = s_fwd_length_impl_0(&_S1051);
    float _S1053 = p_view_19.z;
    DiffPair_float_0 _S1054;
    (&_S1054)->primal_0 = _S1052.primal_0;
    (&_S1054)->differential_0 = _S1052.differential_0;
    DiffPair_float_0 _S1055;
    (&_S1055)->primal_0 = _S1053;
    (&_S1055)->differential_0 = 0.0f;
    DiffPair_float_0 _S1056 = _d_atan2_0(&_S1054, &_S1055);
    bool _S1057;
    if((_S1056.primal_0) < 0.00100000004749745f)
    {
        _S1057 = _S1053 > 0.0f;
    }
    else
    {
        _S1057 = false;
    }
    float2  uv_41;
    float2  s_diff_uv_14;
    if(_S1057)
    {
        float _S1058 = 0.375f * _S1056.primal_0;
        float _S1059 = 1.0f - _S1058 * _S1056.primal_0;
        float _S1060 = _S1059 / _S1053;
        float2  _S1061 = _S1050 * make_float2 (_S1060) + make_float2 (((0.0f - (_S1056.differential_0 * 0.375f * _S1056.primal_0 + _S1056.differential_0 * _S1058)) * _S1053 - _S1059 * 0.0f) / (_S1053 * _S1053)) * _S1049;
        uv_41 = _S1049 * make_float2 (_S1060);
        s_diff_uv_14 = _S1061;
    }
    else
    {
        if((_S1052.primal_0) <= 1.00000000317107685e-30f)
        {
            float2  _S1062 = make_float2 (0.0f, 0.0f);
            uv_41 = make_float2 (2.0f, 0.0f);
            s_diff_uv_14 = _S1062;
        }
        else
        {
            float _S1063 = _S1056.differential_0 * 0.5f;
            DiffPair_float_0 _S1064;
            (&_S1064)->primal_0 = 0.5f * _S1056.primal_0;
            (&_S1064)->differential_0 = _S1063;
            DiffPair_float_0 _S1065 = _d_sin_0(&_S1064);
            float _S1066 = 2.0f * _S1065.primal_0;
            float _S1067 = _S1066 / _S1052.primal_0;
            float2  _S1068 = _S1050 * make_float2 (_S1067) + make_float2 ((_S1065.differential_0 * 2.0f * _S1052.primal_0 - _S1066 * _S1052.differential_0) / (_S1052.primal_0 * _S1052.primal_0)) * _S1049;
            uv_41 = _S1049 * make_float2 (_S1067);
            s_diff_uv_14 = _S1068;
        }
    }
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S1069;
    (&_S1069)->primal_0 = uv_41;
    (&_S1069)->differential_0 = s_diff_uv_14;
    FixedArray<float, 8>  _S1070 = dist_coeffs_36;
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S1071 = s_fwd_DistThinPrism_distort_0(&_S1069, &_S1070);
    float fx_9 = intrins_24.x;
    float fy_9 = intrins_24.y;
    float _S1072 = _S1071.differential_0.y * fy_9;
    *&(((&J_9)->rows + (int(0)))->x) = _S1071.differential_0.x * fx_9;
    *&(((&J_9)->rows + (int(1)))->x) = _S1072;
    float2  _S1073 = make_float2 (0.0f, 1.0f);
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S1074;
    (&_S1074)->primal_0 = _S1049;
    (&_S1074)->differential_0 = _S1073;
    DiffPair_float_0 _S1075 = s_fwd_length_impl_0(&_S1074);
    DiffPair_float_0 _S1076;
    (&_S1076)->primal_0 = _S1075.primal_0;
    (&_S1076)->differential_0 = _S1075.differential_0;
    DiffPair_float_0 _S1077;
    (&_S1077)->primal_0 = _S1053;
    (&_S1077)->differential_0 = 0.0f;
    DiffPair_float_0 _S1078 = _d_atan2_0(&_S1076, &_S1077);
    if((_S1078.primal_0) < 0.00100000004749745f)
    {
        _S1057 = _S1053 > 0.0f;
    }
    else
    {
        _S1057 = false;
    }
    if(_S1057)
    {
        float _S1079 = 0.375f * _S1078.primal_0;
        float _S1080 = 1.0f - _S1079 * _S1078.primal_0;
        float _S1081 = _S1080 / _S1053;
        float2  _S1082 = _S1073 * make_float2 (_S1081) + make_float2 (((0.0f - (_S1078.differential_0 * 0.375f * _S1078.primal_0 + _S1078.differential_0 * _S1079)) * _S1053 - _S1080 * 0.0f) / (_S1053 * _S1053)) * _S1049;
        uv_41 = _S1049 * make_float2 (_S1081);
        s_diff_uv_14 = _S1082;
    }
    else
    {
        if((_S1075.primal_0) <= 1.00000000317107685e-30f)
        {
            float2  _S1083 = make_float2 (0.0f, 0.0f);
            uv_41 = make_float2 (2.0f, 0.0f);
            s_diff_uv_14 = _S1083;
        }
        else
        {
            float _S1084 = _S1078.differential_0 * 0.5f;
            DiffPair_float_0 _S1085;
            (&_S1085)->primal_0 = 0.5f * _S1078.primal_0;
            (&_S1085)->differential_0 = _S1084;
            DiffPair_float_0 _S1086 = _d_sin_0(&_S1085);
            float _S1087 = 2.0f * _S1086.primal_0;
            float _S1088 = _S1087 / _S1075.primal_0;
            float2  _S1089 = _S1073 * make_float2 (_S1088) + make_float2 ((_S1086.differential_0 * 2.0f * _S1075.primal_0 - _S1087 * _S1075.differential_0) / (_S1075.primal_0 * _S1075.primal_0)) * _S1049;
            uv_41 = _S1049 * make_float2 (_S1088);
            s_diff_uv_14 = _S1089;
        }
    }
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S1090;
    (&_S1090)->primal_0 = uv_41;
    (&_S1090)->differential_0 = s_diff_uv_14;
    FixedArray<float, 8>  _S1091 = dist_coeffs_36;
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S1092 = s_fwd_DistThinPrism_distort_0(&_S1090, &_S1091);
    float _S1093 = _S1092.differential_0.y * fy_9;
    *&(((&J_9)->rows + (int(0)))->y) = _S1092.differential_0.x * fx_9;
    *&(((&J_9)->rows + (int(1)))->y) = _S1093;
    float2  _S1094 = make_float2 (0.0f, 0.0f);
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S1095;
    (&_S1095)->primal_0 = _S1049;
    (&_S1095)->differential_0 = _S1094;
    DiffPair_float_0 _S1096 = s_fwd_length_impl_0(&_S1095);
    DiffPair_float_0 _S1097;
    (&_S1097)->primal_0 = _S1096.primal_0;
    (&_S1097)->differential_0 = _S1096.differential_0;
    DiffPair_float_0 _S1098;
    (&_S1098)->primal_0 = _S1053;
    (&_S1098)->differential_0 = 1.0f;
    DiffPair_float_0 _S1099 = _d_atan2_0(&_S1097, &_S1098);
    if((_S1099.primal_0) < 0.00100000004749745f)
    {
        _S1057 = _S1053 > 0.0f;
    }
    else
    {
        _S1057 = false;
    }
    if(_S1057)
    {
        float _S1100 = 0.375f * _S1099.primal_0;
        float _S1101 = 1.0f - _S1100 * _S1099.primal_0;
        float _S1102 = _S1101 / _S1053;
        float2  _S1103 = _S1094 * make_float2 (_S1102) + make_float2 (((0.0f - (_S1099.differential_0 * 0.375f * _S1099.primal_0 + _S1099.differential_0 * _S1100)) * _S1053 - _S1101) / (_S1053 * _S1053)) * _S1049;
        uv_41 = _S1049 * make_float2 (_S1102);
        s_diff_uv_14 = _S1103;
    }
    else
    {
        if((_S1096.primal_0) <= 1.00000000317107685e-30f)
        {
            uv_41 = make_float2 (2.0f, 0.0f);
            s_diff_uv_14 = _S1094;
        }
        else
        {
            float _S1104 = _S1099.differential_0 * 0.5f;
            DiffPair_float_0 _S1105;
            (&_S1105)->primal_0 = 0.5f * _S1099.primal_0;
            (&_S1105)->differential_0 = _S1104;
            DiffPair_float_0 _S1106 = _d_sin_0(&_S1105);
            float _S1107 = 2.0f * _S1106.primal_0;
            float _S1108 = _S1107 / _S1096.primal_0;
            float2  _S1109 = _S1094 * make_float2 (_S1108) + make_float2 ((_S1106.differential_0 * 2.0f * _S1096.primal_0 - _S1107 * _S1096.differential_0) / (_S1096.primal_0 * _S1096.primal_0)) * _S1049;
            uv_41 = _S1049 * make_float2 (_S1108);
            s_diff_uv_14 = _S1109;
        }
    }
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S1110;
    (&_S1110)->primal_0 = uv_41;
    (&_S1110)->differential_0 = s_diff_uv_14;
    FixedArray<float, 8>  _S1111 = dist_coeffs_36;
    DiffPair_vectorx3Cfloatx2C2x3E_0 _S1112 = s_fwd_DistThinPrism_distort_0(&_S1110, &_S1111);
    float _S1113 = _S1112.differential_0.y * fy_9;
    *&(((&J_9)->rows + (int(0)))->z) = _S1112.differential_0.x * fx_9;
    *&(((&J_9)->rows + (int(1)))->z) = _S1113;
    return J_9;
}

inline __device__ float2  distort_point_prism(float2  uv_42, int camera_model_13, FixedArray<float, 8>  dist_coeffs_37)
{
    float2  _S1114;
    for(;;)
    {
        if(camera_model_13 == int(3))
        {
            _S1114 = uv_42;
            break;
        }
        float k_2;
        if(camera_model_13 == int(1))
        {
            float r_78 = length_0(uv_42);
            float theta_10 = (F32_atan((r_78)));
            if(r_78 < 0.00100000004749745f)
            {
                k_2 = 1.0f - theta_10 * theta_10 / 6.0f;
            }
            else
            {
                k_2 = theta_10 / r_78;
            }
            _S1114 = uv_42 * make_float2 (k_2);
        }
        else
        {
            if(camera_model_13 == int(2))
            {
                float r_79 = length_0(uv_42);
                float theta_11 = (F32_atan((r_79)));
                if(r_79 < 0.00100000004749745f)
                {
                    k_2 = 1.0f - theta_11 * theta_11 / 24.0f;
                }
                else
                {
                    k_2 = 2.0f * (F32_sin((0.5f * theta_11))) / r_79;
                }
                _S1114 = uv_42 * make_float2 (k_2);
            }
            else
            {
                _S1114 = uv_42;
            }
        }
        FixedArray<float, 8>  _S1115 = dist_coeffs_37;
        float2  _S1116 = DistThinPrism_distort_0(_S1114, &_S1115);
        _S1114 = _S1116;
        break;
    }
    return _S1114;
}

inline __device__ bool undistort_point_prism(float2  uv_43, int camera_model_14, FixedArray<float, 8>  dist_coeffs_38, float2  * uv_undist_5)
{
    bool _S1117;
    for(;;)
    {
        *uv_undist_5 = make_float2 (0.0f);
        if(camera_model_14 == int(3))
        {
            float lon_4 = uv_43.x;
            float lat_30 = uv_43.y;
            float cl_30 = (F32_cos((lat_30)));
            *uv_undist_5 = make_float2 (cl_30 * (F32_sin((lon_4))), (F32_sin((lat_30)))) / make_float2 ((F32_max((cl_30 * (F32_cos((lon_4)))), (9.999999960041972e-13f))));
            _S1117 = true;
            break;
        }
        FixedArray<float, 8>  _S1118 = dist_coeffs_38;
        float2  uv_u_30;
        bool _S1119 = undistort_point_2(uv_43, &_S1118, int(8), &uv_u_30);
        if(!_S1119)
        {
            _S1117 = false;
            break;
        }
        float2  _S1120 = uv_u_30;
        float3  raydir_6;
        if(camera_model_14 == int(1))
        {
            float r_80 = length_0(_S1120);
            float s_9;
            if(r_80 < 0.00100000004749745f)
            {
                s_9 = 1.0f - r_80 * r_80 / 6.0f;
            }
            else
            {
                s_9 = (F32_sin((r_80))) / r_80;
            }
            raydir_6 = make_float3 ((_S1120 * make_float2 (s_9)).x, (_S1120 * make_float2 (s_9)).y, (F32_cos((r_80))));
        }
        else
        {
            if(camera_model_14 == int(2))
            {
                float r_81 = length_0(_S1120);
                raydir_6 = make_float3 ((_S1120 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_81 * r_81)))))))).x, (_S1120 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_81 * r_81)))))))).y, 1.0f - 0.5f * r_81 * r_81);
            }
            else
            {
                raydir_6 = make_float3 (_S1120.x, _S1120.y, 1.0f);
            }
        }
        *uv_undist_5 = float2 {raydir_6.x, raydir_6.y} / make_float2 ((F32_max((raydir_6.z), (9.999999960041972e-13f))));
        _S1117 = true;
        break;
    }
    return _S1117;
}

inline __device__ bool unproject_point_prism(float2  uv_44, int camera_model_15, FixedArray<float, 8>  dist_coeffs_39, float3  * raydir_7)
{
    bool _S1121;
    for(;;)
    {
        if(camera_model_15 == int(4))
        {
            *raydir_7 = make_float3 (0.0f, 0.0f, 1.0f);
            _S1121 = true;
            break;
        }
        int3  _S1122 = make_int3 (int(0));
        float3  _S1123 = make_float3 ((float)_S1122.x, (float)_S1122.y, (float)_S1122.z);
        *raydir_7 = _S1123;
        if(camera_model_15 == int(3))
        {
            float lon_5 = uv_44.x;
            float lat_31 = uv_44.y;
            float cl_31 = (F32_cos((lat_31)));
            *raydir_7 = make_float3 (cl_31 * (F32_sin((lon_5))), (F32_sin((lat_31))), cl_31 * (F32_cos((lon_5))));
            _S1121 = true;
            break;
        }
        FixedArray<float, 8>  _S1124 = dist_coeffs_39;
        float2  uv_u_31;
        bool _S1125 = undistort_point_2(uv_44, &_S1124, int(8), &uv_u_31);
        if(!_S1125)
        {
            _S1121 = false;
            break;
        }
        float2  _S1126 = uv_u_31;
        if(camera_model_15 == int(1))
        {
            float r_82 = length_0(_S1126);
            float s_10;
            if(r_82 < 0.00100000004749745f)
            {
                s_10 = 1.0f - r_82 * r_82 / 6.0f;
            }
            else
            {
                s_10 = (F32_sin((r_82))) / r_82;
            }
            *raydir_7 = make_float3 ((_S1126 * make_float2 (s_10)).x, (_S1126 * make_float2 (s_10)).y, (F32_cos((r_82))));
        }
        else
        {
            if(camera_model_15 == int(2))
            {
                float r_83 = length_0(_S1126);
                *raydir_7 = make_float3 ((_S1126 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_83 * r_83)))))))).x, (_S1126 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_83 * r_83)))))))).y, 1.0f - 0.5f * r_83 * r_83);
            }
            else
            {
                *raydir_7 = make_float3 (_S1126.x, _S1126.y, 1.0f);
            }
        }
        _S1121 = true;
        break;
    }
    return _S1121;
}

inline __device__ bool generate_ray_prism(float2  uv_45, int camera_model_16, FixedArray<float, 8>  dist_coeffs_40, float3  * raydir_8)
{
    bool _S1127;
    for(;;)
    {
        if(camera_model_16 == int(4))
        {
            *raydir_8 = make_float3 (0.0f, 0.0f, 1.0f);
            _S1127 = true;
            break;
        }
        if(camera_model_16 == int(3))
        {
            float _S1128 = uv_45.x;
            if((F32_abs((_S1128))) > 3.14159274101257324f)
            {
                _S1127 = true;
            }
            else
            {
                _S1127 = (F32_abs((uv_45.y))) > 1.57079637050628662f;
            }
            if(_S1127)
            {
                int3  _S1129 = make_int3 (int(0));
                float3  _S1130 = make_float3 ((float)_S1129.x, (float)_S1129.y, (float)_S1129.z);
                *raydir_8 = _S1130;
                _S1127 = false;
                break;
            }
            float lat_32 = uv_45.y;
            float cl_32 = (F32_cos((lat_32)));
            *raydir_8 = make_float3 (cl_32 * (F32_sin((_S1128))), (F32_sin((lat_32))), cl_32 * (F32_cos((_S1128))));
            _S1127 = true;
            break;
        }
        FixedArray<float, 8>  _S1131 = dist_coeffs_40;
        float2  uv_u_32;
        bool _S1132 = undistort_point_2(uv_45, &_S1131, int(8), &uv_u_32);
        if(!_S1132)
        {
            int3  _S1133 = make_int3 (int(0));
            float3  _S1134 = make_float3 ((float)_S1133.x, (float)_S1133.y, (float)_S1133.z);
            *raydir_8 = _S1134;
            _S1127 = false;
            break;
        }
        float2  _S1135 = uv_u_32;
        if(camera_model_16 == int(1))
        {
            float r_84 = length_0(_S1135);
            if(r_84 >= 3.14159274101257324f)
            {
                int3  _S1136 = make_int3 (int(0));
                float3  _S1137 = make_float3 ((float)_S1136.x, (float)_S1136.y, (float)_S1136.z);
                *raydir_8 = _S1137;
                _S1127 = false;
                break;
            }
            float s_11;
            if(r_84 < 0.00100000004749745f)
            {
                s_11 = 1.0f - r_84 * r_84 / 6.0f;
            }
            else
            {
                s_11 = (F32_sin((r_84))) / r_84;
            }
            *raydir_8 = make_float3 ((_S1135 * make_float2 (s_11)).x, (_S1135 * make_float2 (s_11)).y, (F32_cos((r_84))));
        }
        else
        {
            if(camera_model_16 == int(2))
            {
                float r_85 = length_0(_S1135);
                if(r_85 >= 2.0f)
                {
                    int3  _S1138 = make_int3 (int(0));
                    float3  _S1139 = make_float3 ((float)_S1138.x, (float)_S1138.y, (float)_S1138.z);
                    *raydir_8 = _S1139;
                    _S1127 = false;
                    break;
                }
                *raydir_8 = make_float3 ((_S1135 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_85 * r_85)))))))).x, (_S1135 * make_float2 ((F32_sqrt(((F32_max((0.0f), (1.0f - 0.25f * r_85 * r_85)))))))).y, 1.0f - 0.5f * r_85 * r_85);
            }
            else
            {
                *raydir_8 = make_float3 (_S1135.x, _S1135.y, 1.0f);
            }
        }
        *raydir_8 = normalize_0(*raydir_8);
        _S1127 = true;
        break;
    }
    return _S1127;
}

inline __device__ bool pixel_rect_quad_prism(int camera_model_17, float4  intrins_25, FixedArray<float, 8>  dist_coeffs_41, float2  lo_5, float2  hi_5, float3  * q0_5, float3  * q1_5, float3  * q2_5, float3  * q3_5)
{
    FixedArray<float, 8>  _S1140 = dist_coeffs_41;
    bool _S1141 = pixel_rect_quad_2(camera_model_17, intrins_25, &_S1140, lo_5, hi_5, q0_5, q1_5, q2_5, q3_5);
    return _S1141;
}

inline __device__ void _d_mul_1(DiffPair_vectorx3Cfloatx2C3x3E_0 * left_5, DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 * right_5, float3  dOut_6)
{
    float _S1142 = (*right_5).primal_0.rows[int(0)].x * dOut_6.x;
    Matrix<float, 3, 3>  right_d_result_2;
    *&(((&right_d_result_2)->rows + (int(0)))->x) = (*left_5).primal_0.x * dOut_6.x;
    float sum_10 = _S1142 + (*right_5).primal_0.rows[int(0)].y * dOut_6.y;
    *&(((&right_d_result_2)->rows + (int(0)))->y) = (*left_5).primal_0.x * dOut_6.y;
    float sum_11 = sum_10 + (*right_5).primal_0.rows[int(0)].z * dOut_6.z;
    *&(((&right_d_result_2)->rows + (int(0)))->z) = (*left_5).primal_0.x * dOut_6.z;
    float3  left_d_result_2;
    *&((&left_d_result_2)->x) = sum_11;
    float _S1143 = (*right_5).primal_0.rows[int(1)].x * dOut_6.x;
    *&(((&right_d_result_2)->rows + (int(1)))->x) = (*left_5).primal_0.y * dOut_6.x;
    float sum_12 = _S1143 + (*right_5).primal_0.rows[int(1)].y * dOut_6.y;
    *&(((&right_d_result_2)->rows + (int(1)))->y) = (*left_5).primal_0.y * dOut_6.y;
    float sum_13 = sum_12 + (*right_5).primal_0.rows[int(1)].z * dOut_6.z;
    *&(((&right_d_result_2)->rows + (int(1)))->z) = (*left_5).primal_0.y * dOut_6.z;
    *&((&left_d_result_2)->y) = sum_13;
    float _S1144 = (*right_5).primal_0.rows[int(2)].x * dOut_6.x;
    *&(((&right_d_result_2)->rows + (int(2)))->x) = (*left_5).primal_0.z * dOut_6.x;
    float sum_14 = _S1144 + (*right_5).primal_0.rows[int(2)].y * dOut_6.y;
    *&(((&right_d_result_2)->rows + (int(2)))->y) = (*left_5).primal_0.z * dOut_6.y;
    float sum_15 = sum_14 + (*right_5).primal_0.rows[int(2)].z * dOut_6.z;
    *&(((&right_d_result_2)->rows + (int(2)))->z) = (*left_5).primal_0.z * dOut_6.z;
    *&((&left_d_result_2)->z) = sum_15;
    left_5->primal_0 = (*left_5).primal_0;
    left_5->differential_0 = left_d_result_2;
    right_5->primal_0 = (*right_5).primal_0;
    right_5->differential_0 = right_d_result_2;
    return;
}

inline __device__ float3  mul_3(float3  left_6, Matrix<float, 3, 3>  right_6)
{
    float3  result_12;
    int j_1 = int(0);
    for(;;)
    {
        if(j_1 < int(3))
        {
        }
        else
        {
            break;
        }
        int i_7 = int(0);
        float sum_16 = 0.0f;
        for(;;)
        {
            if(i_7 < int(3))
            {
            }
            else
            {
                break;
            }
            float sum_17 = sum_16 + _slang_vector_get_element(left_6, i_7) * _slang_vector_get_element(right_6.rows[i_7], j_1);
            i_7 = i_7 + int(1);
            sum_16 = sum_17;
        }
        *_slang_vector_get_element_ptr(&result_12, j_1) = sum_16;
        j_1 = j_1 + int(1);
    }
    return result_12;
}

inline __device__ float3  transform_ray_o(Matrix<float, 3, 3>  R_0, float3  t_0)
{
    return - mul_3(t_0, R_0);
}

inline __device__ float3  transform_ray_d(Matrix<float, 3, 3>  R_1, float3  raydir_9)
{
    return mul_3(raydir_9, R_1);
}

inline __device__ float3  undo_transform_ray_d(Matrix<float, 3, 3>  R_2, float3  raydir_10)
{
    return mul_3(raydir_10, transpose_0(R_2));
}

inline __device__ void s_bwd_prop_mul_0(DiffPair_vectorx3Cfloatx2C3x3E_0 * _S1145, DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 * _S1146, float3  _S1147)
{
    _d_mul_1(_S1145, _S1146, _S1147);
    return;
}

inline __device__ void s_bwd_prop_transform_ray_o_0(DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 * dpR_0, DiffPair_vectorx3Cfloatx2C3x3E_0 * dpt_0, float3  _s_dOut_0)
{
    float3  _S1148 = - _s_dOut_0;
    float3  _S1149 = make_float3 (0.0f);
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S1150;
    (&_S1150)->primal_0 = (*dpt_0).primal_0;
    (&_S1150)->differential_0 = _S1149;
    Matrix<float, 3, 3>  _S1151 = makeMatrix<float, 3, 3> (0.0f);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S1152;
    (&_S1152)->primal_0 = (*dpR_0).primal_0;
    (&_S1152)->differential_0 = _S1151;
    s_bwd_prop_mul_0(&_S1150, &_S1152, _S1148);
    dpt_0->primal_0 = (*dpt_0).primal_0;
    dpt_0->differential_0 = _S1150.differential_0;
    dpR_0->primal_0 = (*dpR_0).primal_0;
    dpR_0->differential_0 = _S1152.differential_0;
    return;
}

inline __device__ void s_bwd_transform_ray_o_0(DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 * _S1153, DiffPair_vectorx3Cfloatx2C3x3E_0 * _S1154, float3  _S1155)
{
    s_bwd_prop_transform_ray_o_0(_S1153, _S1154, _S1155);
    return;
}

inline __device__ void transform_ray_o_vjp(Matrix<float, 3, 3>  R_3, float3  t_1, float3  v_ray_o_0, Matrix<float, 3, 3>  * v_R_0, float3  * v_t_0)
{
    Matrix<float, 3, 3>  _S1156 = makeMatrix<float, 3, 3> (0.0f);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 dp_R_0;
    (&dp_R_0)->primal_0 = R_3;
    (&dp_R_0)->differential_0 = _S1156;
    float3  _S1157 = make_float3 (0.0f);
    DiffPair_vectorx3Cfloatx2C3x3E_0 dp_t_0;
    (&dp_t_0)->primal_0 = t_1;
    (&dp_t_0)->differential_0 = _S1157;
    s_bwd_transform_ray_o_0(&dp_R_0, &dp_t_0, v_ray_o_0);
    *v_R_0 = dp_R_0.differential_0;
    *v_t_0 = dp_t_0.differential_0;
    return;
}

inline __device__ void s_bwd_prop_transform_ray_d_0(DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 * dpR_1, DiffPair_vectorx3Cfloatx2C3x3E_0 * dpraydir_0, float3  _s_dOut_1)
{
    float3  _S1158 = make_float3 (0.0f);
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S1159;
    (&_S1159)->primal_0 = (*dpraydir_0).primal_0;
    (&_S1159)->differential_0 = _S1158;
    Matrix<float, 3, 3>  _S1160 = makeMatrix<float, 3, 3> (0.0f);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S1161;
    (&_S1161)->primal_0 = (*dpR_1).primal_0;
    (&_S1161)->differential_0 = _S1160;
    s_bwd_prop_mul_0(&_S1159, &_S1161, _s_dOut_1);
    dpraydir_0->primal_0 = (*dpraydir_0).primal_0;
    dpraydir_0->differential_0 = _S1159.differential_0;
    dpR_1->primal_0 = (*dpR_1).primal_0;
    dpR_1->differential_0 = _S1161.differential_0;
    return;
}

inline __device__ void s_bwd_transform_ray_d_0(DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 * _S1162, DiffPair_vectorx3Cfloatx2C3x3E_0 * _S1163, float3  _S1164)
{
    s_bwd_prop_transform_ray_d_0(_S1162, _S1163, _S1164);
    return;
}

inline __device__ void transform_ray_d_vjp(Matrix<float, 3, 3>  R_4, float3  raydir_11, float3  v_ray_d_0, Matrix<float, 3, 3>  * v_R_1, float3  * v_raydir_0)
{
    Matrix<float, 3, 3>  _S1165 = makeMatrix<float, 3, 3> (0.0f);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 dp_R_1;
    (&dp_R_1)->primal_0 = R_4;
    (&dp_R_1)->differential_0 = _S1165;
    float3  _S1166 = make_float3 (0.0f);
    DiffPair_vectorx3Cfloatx2C3x3E_0 dp_raydir_0;
    (&dp_raydir_0)->primal_0 = raydir_11;
    (&dp_raydir_0)->differential_0 = _S1166;
    s_bwd_transform_ray_d_0(&dp_R_1, &dp_raydir_0, v_ray_d_0);
    *v_R_1 = dp_R_1.differential_0;
    *v_raydir_0 = dp_raydir_0.differential_0;
    return;
}

inline __device__ void _d_exp_0(DiffPair_float_0 * dpx_7, float dOut_7)
{
    float _S1167 = (F32_exp(((*dpx_7).primal_0))) * dOut_7;
    dpx_7->primal_0 = (*dpx_7).primal_0;
    dpx_7->differential_0 = _S1167;
    return;
}

inline __device__ float3  exp_0(float3  x_27)
{
    float3  result_13;
    int i_8 = int(0);
    for(;;)
    {
        if(i_8 < int(3))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_13, i_8) = (F32_exp((_slang_vector_get_element(x_27, i_8))));
        i_8 = i_8 + int(1);
    }
    return result_13;
}

inline __device__ void _d_exp_vector_0(DiffPair_vectorx3Cfloatx2C3x3E_0 * dpx_8, float3  dOut_8)
{
    float3  _S1168 = exp_0((*dpx_8).primal_0) * dOut_8;
    dpx_8->primal_0 = (*dpx_8).primal_0;
    dpx_8->differential_0 = _S1168;
    return;
}

inline __device__ Matrix<float, 3, 3>  compute_3dgut_iscl_rot(float4  quat_5, float3  scale_4)
{
    float x_28 = quat_5.y;
    float x2_5 = x_28 * x_28;
    float y2_5 = quat_5.z * quat_5.z;
    float z2_5 = quat_5.w * quat_5.w;
    float xy_5 = quat_5.y * quat_5.z;
    float xz_5 = quat_5.y * quat_5.w;
    float yz_5 = quat_5.z * quat_5.w;
    float wx_5 = quat_5.x * quat_5.y;
    float wy_5 = quat_5.x * quat_5.z;
    float wz_5 = quat_5.x * quat_5.w;
    float3  _S1169 = exp_0(- scale_4);
    return mul_1(makeMatrix<float, 3, 3> (_S1169.x, 0.0f, 0.0f, 0.0f, _S1169.y, 0.0f, 0.0f, 0.0f, _S1169.z), transpose_0(transpose_0(makeMatrix<float, 3, 3> (1.0f - 2.0f * (y2_5 + z2_5), 2.0f * (xy_5 + wz_5), 2.0f * (xz_5 - wy_5), 2.0f * (xy_5 - wz_5), 1.0f - 2.0f * (x2_5 + z2_5), 2.0f * (yz_5 + wx_5), 2.0f * (xz_5 + wy_5), 2.0f * (yz_5 - wx_5), 1.0f - 2.0f * (x2_5 + y2_5)))));
}

struct DiffPair_vectorx3Cfloatx2C4x3E_0
{
    float4  primal_0;
    float4  differential_0;
};

inline __device__ float3  s_primal_ctx_exp_0(float3  _S1170)
{
    return exp_0(_S1170);
}

inline __device__ void s_bwd_prop_mul_1(DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 * _S1171, DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 * _S1172, Matrix<float, 3, 3>  _S1173)
{
    mul_0(_S1171, _S1172, _S1173);
    return;
}

inline __device__ void s_bwd_prop_exp_0(DiffPair_vectorx3Cfloatx2C3x3E_0 * _S1174, float3  _S1175)
{
    _d_exp_vector_0(_S1174, _S1175);
    return;
}

inline __device__ void s_bwd_prop_compute_3dgut_iscl_rot_0(DiffPair_vectorx3Cfloatx2C4x3E_0 * dpquat_0, DiffPair_vectorx3Cfloatx2C3x3E_0 * dpscale_0, Matrix<float, 3, 3>  _s_dOut_2)
{
    float _S1176 = (*dpquat_0).primal_0.y;
    float x2_6 = _S1176 * _S1176;
    float y2_6 = (*dpquat_0).primal_0.z * (*dpquat_0).primal_0.z;
    float z2_6 = (*dpquat_0).primal_0.w * (*dpquat_0).primal_0.w;
    float xy_6 = (*dpquat_0).primal_0.y * (*dpquat_0).primal_0.z;
    float xz_6 = (*dpquat_0).primal_0.y * (*dpquat_0).primal_0.w;
    float yz_6 = (*dpquat_0).primal_0.z * (*dpquat_0).primal_0.w;
    float wx_6 = (*dpquat_0).primal_0.x * (*dpquat_0).primal_0.y;
    float wy_6 = (*dpquat_0).primal_0.x * (*dpquat_0).primal_0.z;
    float wz_6 = (*dpquat_0).primal_0.x * (*dpquat_0).primal_0.w;
    float3  _S1177 = - (*dpscale_0).primal_0;
    float3  _S1178 = s_primal_ctx_exp_0(_S1177);
    Matrix<float, 3, 3>  _S1179 = transpose_0(transpose_0(makeMatrix<float, 3, 3> (1.0f - 2.0f * (y2_6 + z2_6), 2.0f * (xy_6 + wz_6), 2.0f * (xz_6 - wy_6), 2.0f * (xy_6 - wz_6), 1.0f - 2.0f * (x2_6 + z2_6), 2.0f * (yz_6 + wx_6), 2.0f * (xz_6 + wy_6), 2.0f * (yz_6 - wx_6), 1.0f - 2.0f * (x2_6 + y2_6))));
    Matrix<float, 3, 3>  _S1180 = makeMatrix<float, 3, 3> (0.0f);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S1181;
    (&_S1181)->primal_0 = makeMatrix<float, 3, 3> (_S1178.x, 0.0f, 0.0f, 0.0f, _S1178.y, 0.0f, 0.0f, 0.0f, _S1178.z);
    (&_S1181)->differential_0 = _S1180;
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S1182;
    (&_S1182)->primal_0 = _S1179;
    (&_S1182)->differential_0 = _S1180;
    s_bwd_prop_mul_1(&_S1181, &_S1182, _s_dOut_2);
    Matrix<float, 3, 3>  _S1183 = transpose_0(_S1182.differential_0);
    float3  _S1184 = make_float3 (_S1181.differential_0.rows[int(0)].x, _S1181.differential_0.rows[int(1)].y, _S1181.differential_0.rows[int(2)].z);
    float3  _S1185 = make_float3 (0.0f);
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S1186;
    (&_S1186)->primal_0 = _S1177;
    (&_S1186)->differential_0 = _S1185;
    s_bwd_prop_exp_0(&_S1186, _S1184);
    float3  _S1187 = - _S1186.differential_0;
    Matrix<float, 3, 3>  _S1188 = transpose_0(_S1183);
    float _S1189 = 2.0f * - _S1188.rows[int(2)].z;
    float _S1190 = 2.0f * _S1188.rows[int(2)].y;
    float _S1191 = 2.0f * _S1188.rows[int(2)].x;
    float _S1192 = 2.0f * _S1188.rows[int(1)].z;
    float _S1193 = 2.0f * - _S1188.rows[int(1)].y;
    float _S1194 = 2.0f * _S1188.rows[int(1)].x;
    float _S1195 = 2.0f * _S1188.rows[int(0)].z;
    float _S1196 = 2.0f * _S1188.rows[int(0)].y;
    float _S1197 = 2.0f * - _S1188.rows[int(0)].x;
    float _S1198 = - _S1194 + _S1196;
    float _S1199 = _S1191 + - _S1195;
    float _S1200 = - _S1190 + _S1192;
    float _S1201 = _S1190 + _S1192;
    float _S1202 = _S1191 + _S1195;
    float _S1203 = _S1194 + _S1196;
    float _S1204 = (*dpquat_0).primal_0.w * (_S1193 + _S1197);
    float _S1205 = (*dpquat_0).primal_0.z * (_S1189 + _S1197);
    float _S1206 = (*dpquat_0).primal_0.y * (_S1189 + _S1193);
    float _S1207 = (*dpquat_0).primal_0.x * _S1198 + (*dpquat_0).primal_0.z * _S1201 + (*dpquat_0).primal_0.y * _S1202 + _S1204 + _S1204;
    float _S1208 = (*dpquat_0).primal_0.x * _S1199 + (*dpquat_0).primal_0.w * _S1201 + (*dpquat_0).primal_0.y * _S1203 + _S1205 + _S1205;
    float _S1209 = (*dpquat_0).primal_0.x * _S1200 + (*dpquat_0).primal_0.w * _S1202 + (*dpquat_0).primal_0.z * _S1203 + _S1206 + _S1206;
    float _S1210 = (*dpquat_0).primal_0.w * _S1198 + (*dpquat_0).primal_0.z * _S1199 + (*dpquat_0).primal_0.y * _S1200;
    dpscale_0->primal_0 = (*dpscale_0).primal_0;
    dpscale_0->differential_0 = _S1187;
    float4  _S1211 = make_float4 (0.0f);
    *&((&_S1211)->w) = _S1207;
    *&((&_S1211)->z) = _S1208;
    *&((&_S1211)->y) = _S1209;
    *&((&_S1211)->x) = _S1210;
    dpquat_0->primal_0 = (*dpquat_0).primal_0;
    dpquat_0->differential_0 = _S1211;
    return;
}

inline __device__ void s_bwd_compute_3dgut_iscl_rot_0(DiffPair_vectorx3Cfloatx2C4x3E_0 * _S1212, DiffPair_vectorx3Cfloatx2C3x3E_0 * _S1213, Matrix<float, 3, 3>  _S1214)
{
    s_bwd_prop_compute_3dgut_iscl_rot_0(_S1212, _S1213, _S1214);
    return;
}

inline __device__ void compute_3dgut_iscl_rot_vjp(float4  quat_6, float3  scale_5, Matrix<float, 3, 3>  v_iscl_rot_0, float4  * v_quat_0, float3  * v_scale_0)
{
    float4  _S1215 = make_float4 (0.0f);
    DiffPair_vectorx3Cfloatx2C4x3E_0 dp_quat_0;
    (&dp_quat_0)->primal_0 = quat_6;
    (&dp_quat_0)->differential_0 = _S1215;
    float3  _S1216 = make_float3 (0.0f);
    DiffPair_vectorx3Cfloatx2C3x3E_0 dp_scale_0;
    (&dp_scale_0)->primal_0 = scale_5;
    (&dp_scale_0)->differential_0 = _S1216;
    s_bwd_compute_3dgut_iscl_rot_0(&dp_quat_0, &dp_scale_0, v_iscl_rot_0);
    *v_quat_0 = dp_quat_0.differential_0;
    *v_scale_0 = dp_scale_0.differential_0;
    return;
}

inline __device__ float evaluate_alpha_3dgs(float3  mean_0, Matrix<float, 3, 3>  iscl_rot_0, float opacity_0, float3  ray_o_0, float3  ray_d_0)
{
    float3  grd_0 = mul_2(iscl_rot_0, ray_d_0);
    float3  gcrod_0 = cross_0(grd_0, mul_2(iscl_rot_0, ray_o_0 - mean_0));
    return opacity_0 * (F32_exp((-0.5f * dot_1(gcrod_0, gcrod_0) / dot_1(grd_0, grd_0))));
}

inline __device__ float3  s_primal_ctx_mul_0(Matrix<float, 3, 3>  _S1217, float3  _S1218)
{
    return mul_2(_S1217, _S1218);
}

inline __device__ float3  s_primal_ctx_cross_0(float3  _S1219, float3  _S1220)
{
    return cross_0(_S1219, _S1220);
}

inline __device__ float s_primal_ctx_dot_0(float3  _S1221, float3  _S1222)
{
    return dot_1(_S1221, _S1222);
}

inline __device__ float s_primal_ctx_exp_1(float _S1223)
{
    return (F32_exp((_S1223)));
}

inline __device__ void s_bwd_prop_exp_1(DiffPair_float_0 * _S1224, float _S1225)
{
    _d_exp_0(_S1224, _S1225);
    return;
}

inline __device__ void s_bwd_prop_dot_0(DiffPair_vectorx3Cfloatx2C3x3E_0 * _S1226, DiffPair_vectorx3Cfloatx2C3x3E_0 * _S1227, float _S1228)
{
    _d_dot_1(_S1226, _S1227, _S1228);
    return;
}

inline __device__ void s_bwd_prop_cross_0(DiffPair_vectorx3Cfloatx2C3x3E_0 * _S1229, DiffPair_vectorx3Cfloatx2C3x3E_0 * _S1230, float3  _S1231)
{
    _d_cross_0(_S1229, _S1230, _S1231);
    return;
}

inline __device__ void s_bwd_prop_mul_2(DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 * _S1232, DiffPair_vectorx3Cfloatx2C3x3E_0 * _S1233, float3  _S1234)
{
    _d_mul_0(_S1232, _S1233, _S1234);
    return;
}

inline __device__ void s_bwd_prop_evaluate_alpha_3dgs_0(DiffPair_vectorx3Cfloatx2C3x3E_0 * dpmean_0, DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 * dpiscl_rot_0, DiffPair_float_0 * dpopacity_0, DiffPair_vectorx3Cfloatx2C3x3E_0 * dpray_o_0, DiffPair_vectorx3Cfloatx2C3x3E_0 * dpray_d_0, float _s_dOut_3)
{
    float3  _S1235 = (*dpray_o_0).primal_0 - (*dpmean_0).primal_0;
    float3  _S1236 = s_primal_ctx_mul_0((*dpiscl_rot_0).primal_0, _S1235);
    float3  _S1237 = s_primal_ctx_mul_0((*dpiscl_rot_0).primal_0, (*dpray_d_0).primal_0);
    float3  _S1238 = s_primal_ctx_cross_0(_S1237, _S1236);
    float _S1239 = -0.5f * s_primal_ctx_dot_0(_S1238, _S1238);
    float _S1240 = s_primal_ctx_dot_0(_S1237, _S1237);
    float _S1241 = _S1239 / _S1240;
    float _S1242 = _S1240 * _S1240;
    float _S1243 = (*dpopacity_0).primal_0 * _s_dOut_3;
    float _S1244 = s_primal_ctx_exp_1(_S1241) * _s_dOut_3;
    DiffPair_float_0 _S1245;
    (&_S1245)->primal_0 = _S1241;
    (&_S1245)->differential_0 = 0.0f;
    s_bwd_prop_exp_1(&_S1245, _S1243);
    float _S1246 = _S1245.differential_0 / _S1242;
    float _S1247 = _S1239 * - _S1246;
    float _S1248 = _S1240 * _S1246;
    float3  _S1249 = make_float3 (0.0f);
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S1250;
    (&_S1250)->primal_0 = _S1237;
    (&_S1250)->differential_0 = _S1249;
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S1251;
    (&_S1251)->primal_0 = _S1237;
    (&_S1251)->differential_0 = _S1249;
    s_bwd_prop_dot_0(&_S1250, &_S1251, _S1247);
    float _S1252 = -0.5f * _S1248;
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S1253;
    (&_S1253)->primal_0 = _S1238;
    (&_S1253)->differential_0 = _S1249;
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S1254;
    (&_S1254)->primal_0 = _S1238;
    (&_S1254)->differential_0 = _S1249;
    s_bwd_prop_dot_0(&_S1253, &_S1254, _S1252);
    float3  _S1255 = _S1254.differential_0 + _S1253.differential_0;
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S1256;
    (&_S1256)->primal_0 = _S1237;
    (&_S1256)->differential_0 = _S1249;
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S1257;
    (&_S1257)->primal_0 = _S1236;
    (&_S1257)->differential_0 = _S1249;
    s_bwd_prop_cross_0(&_S1256, &_S1257, _S1255);
    float3  _S1258 = _S1251.differential_0 + _S1250.differential_0 + _S1256.differential_0;
    Matrix<float, 3, 3>  _S1259 = makeMatrix<float, 3, 3> (0.0f);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S1260;
    (&_S1260)->primal_0 = (*dpiscl_rot_0).primal_0;
    (&_S1260)->differential_0 = _S1259;
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S1261;
    (&_S1261)->primal_0 = (*dpray_d_0).primal_0;
    (&_S1261)->differential_0 = _S1249;
    s_bwd_prop_mul_2(&_S1260, &_S1261, _S1258);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S1262;
    (&_S1262)->primal_0 = (*dpiscl_rot_0).primal_0;
    (&_S1262)->differential_0 = _S1259;
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S1263;
    (&_S1263)->primal_0 = _S1235;
    (&_S1263)->differential_0 = _S1249;
    s_bwd_prop_mul_2(&_S1262, &_S1263, _S1257.differential_0);
    float3  _S1264 = - _S1263.differential_0;
    dpray_d_0->primal_0 = (*dpray_d_0).primal_0;
    dpray_d_0->differential_0 = _S1261.differential_0;
    dpray_o_0->primal_0 = (*dpray_o_0).primal_0;
    dpray_o_0->differential_0 = _S1263.differential_0;
    dpopacity_0->primal_0 = (*dpopacity_0).primal_0;
    dpopacity_0->differential_0 = _S1244;
    Matrix<float, 3, 3>  _S1265 = _S1260.differential_0 + _S1262.differential_0;
    dpiscl_rot_0->primal_0 = (*dpiscl_rot_0).primal_0;
    dpiscl_rot_0->differential_0 = _S1265;
    dpmean_0->primal_0 = (*dpmean_0).primal_0;
    dpmean_0->differential_0 = _S1264;
    return;
}

inline __device__ void s_bwd_evaluate_alpha_3dgs_0(DiffPair_vectorx3Cfloatx2C3x3E_0 * _S1266, DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 * _S1267, DiffPair_float_0 * _S1268, DiffPair_vectorx3Cfloatx2C3x3E_0 * _S1269, DiffPair_vectorx3Cfloatx2C3x3E_0 * _S1270, float _S1271)
{
    s_bwd_prop_evaluate_alpha_3dgs_0(_S1266, _S1267, _S1268, _S1269, _S1270, _S1271);
    return;
}

inline __device__ void evaluate_alpha_3dgs_vjp(float3  mean_1, Matrix<float, 3, 3>  iscl_rot_1, float opacity_1, float3  ray_o_1, float3  ray_d_1, float v_alpha_0, float3  * v_mean_0, Matrix<float, 3, 3>  * v_iscl_rot_1, float * v_opacity_0, float3  * v_ray_o_1, float3  * v_ray_d_1)
{
    float3  _S1272 = make_float3 (0.0f);
    DiffPair_vectorx3Cfloatx2C3x3E_0 dp_mean_0;
    (&dp_mean_0)->primal_0 = mean_1;
    (&dp_mean_0)->differential_0 = _S1272;
    Matrix<float, 3, 3>  _S1273 = makeMatrix<float, 3, 3> (0.0f);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 dp_iscl_rot_0;
    (&dp_iscl_rot_0)->primal_0 = iscl_rot_1;
    (&dp_iscl_rot_0)->differential_0 = _S1273;
    DiffPair_float_0 dp_opacity_0;
    (&dp_opacity_0)->primal_0 = opacity_1;
    (&dp_opacity_0)->differential_0 = 0.0f;
    DiffPair_vectorx3Cfloatx2C3x3E_0 dp_ray_o_0;
    (&dp_ray_o_0)->primal_0 = ray_o_1;
    (&dp_ray_o_0)->differential_0 = _S1272;
    DiffPair_vectorx3Cfloatx2C3x3E_0 dp_ray_d_0;
    (&dp_ray_d_0)->primal_0 = ray_d_1;
    (&dp_ray_d_0)->differential_0 = _S1272;
    s_bwd_evaluate_alpha_3dgs_0(&dp_mean_0, &dp_iscl_rot_0, &dp_opacity_0, &dp_ray_o_0, &dp_ray_d_0, v_alpha_0);
    *v_mean_0 = dp_mean_0.differential_0;
    *v_iscl_rot_1 = dp_iscl_rot_0.differential_0;
    *v_opacity_0 = dp_opacity_0.differential_0;
    *v_ray_o_1 = dp_ray_o_0.differential_0;
    *v_ray_d_1 = dp_ray_d_0.differential_0;
    return;
}

inline __device__ void evaluate_color_3dgs(float3  mean_2, Matrix<float, 3, 3>  iscl_rot_2, float opacity_2, float3  rgb_0, float3  ray_o_2, float3  ray_d_2, float3  * out_rgb_0, float * depth_0)
{
    *out_rgb_0 = rgb_0;
    float3  grd_1 = mul_2(iscl_rot_2, ray_d_2);
    *depth_0 = - dot_1(mul_2(iscl_rot_2, ray_o_2 - mean_2), grd_1) / dot_1(grd_1, grd_1);
    return;
}

inline __device__ void s_bwd_prop_evaluate_color_3dgs_0(DiffPair_vectorx3Cfloatx2C3x3E_0 * dpmean_1, DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 * dpiscl_rot_1, DiffPair_float_0 * dpopacity_1, DiffPair_vectorx3Cfloatx2C3x3E_0 * dprgb_0, DiffPair_vectorx3Cfloatx2C3x3E_0 * dpray_o_1, DiffPair_vectorx3Cfloatx2C3x3E_0 * dpray_d_1, float3  dpout_rgb_0, float dpdepth_0)
{
    float3  _S1274 = (*dpray_o_1).primal_0 - (*dpmean_1).primal_0;
    float3  _S1275 = s_primal_ctx_mul_0((*dpiscl_rot_1).primal_0, _S1274);
    float3  _S1276 = s_primal_ctx_mul_0((*dpiscl_rot_1).primal_0, (*dpray_d_1).primal_0);
    float _S1277 = s_primal_ctx_dot_0(_S1276, _S1276);
    float _S1278 = dpdepth_0 / (_S1277 * _S1277);
    float _S1279 = - s_primal_ctx_dot_0(_S1275, _S1276) * - _S1278;
    float _S1280 = _S1277 * _S1278;
    float3  _S1281 = make_float3 (0.0f);
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S1282;
    (&_S1282)->primal_0 = _S1276;
    (&_S1282)->differential_0 = _S1281;
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S1283;
    (&_S1283)->primal_0 = _S1276;
    (&_S1283)->differential_0 = _S1281;
    s_bwd_prop_dot_0(&_S1282, &_S1283, _S1279);
    float _S1284 = - _S1280;
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S1285;
    (&_S1285)->primal_0 = _S1275;
    (&_S1285)->differential_0 = _S1281;
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S1286;
    (&_S1286)->primal_0 = _S1276;
    (&_S1286)->differential_0 = _S1281;
    s_bwd_prop_dot_0(&_S1285, &_S1286, _S1284);
    float3  _S1287 = _S1283.differential_0 + _S1282.differential_0 + _S1286.differential_0;
    Matrix<float, 3, 3>  _S1288 = makeMatrix<float, 3, 3> (0.0f);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S1289;
    (&_S1289)->primal_0 = (*dpiscl_rot_1).primal_0;
    (&_S1289)->differential_0 = _S1288;
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S1290;
    (&_S1290)->primal_0 = (*dpray_d_1).primal_0;
    (&_S1290)->differential_0 = _S1281;
    s_bwd_prop_mul_2(&_S1289, &_S1290, _S1287);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S1291;
    (&_S1291)->primal_0 = (*dpiscl_rot_1).primal_0;
    (&_S1291)->differential_0 = _S1288;
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S1292;
    (&_S1292)->primal_0 = _S1274;
    (&_S1292)->differential_0 = _S1281;
    s_bwd_prop_mul_2(&_S1291, &_S1292, _S1285.differential_0);
    float3  _S1293 = - _S1292.differential_0;
    dpray_d_1->primal_0 = (*dpray_d_1).primal_0;
    dpray_d_1->differential_0 = _S1290.differential_0;
    dpray_o_1->primal_0 = (*dpray_o_1).primal_0;
    dpray_o_1->differential_0 = _S1292.differential_0;
    dprgb_0->primal_0 = (*dprgb_0).primal_0;
    dprgb_0->differential_0 = dpout_rgb_0;
    dpopacity_1->primal_0 = (*dpopacity_1).primal_0;
    dpopacity_1->differential_0 = 0.0f;
    Matrix<float, 3, 3>  _S1294 = _S1289.differential_0 + _S1291.differential_0;
    dpiscl_rot_1->primal_0 = (*dpiscl_rot_1).primal_0;
    dpiscl_rot_1->differential_0 = _S1294;
    dpmean_1->primal_0 = (*dpmean_1).primal_0;
    dpmean_1->differential_0 = _S1293;
    return;
}

inline __device__ void s_bwd_evaluate_color_3dgs_0(DiffPair_vectorx3Cfloatx2C3x3E_0 * _S1295, DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 * _S1296, DiffPair_float_0 * _S1297, DiffPair_vectorx3Cfloatx2C3x3E_0 * _S1298, DiffPair_vectorx3Cfloatx2C3x3E_0 * _S1299, DiffPair_vectorx3Cfloatx2C3x3E_0 * _S1300, float3  _S1301, float _S1302)
{
    s_bwd_prop_evaluate_color_3dgs_0(_S1295, _S1296, _S1297, _S1298, _S1299, _S1300, _S1301, _S1302);
    return;
}

inline __device__ void evaluate_color_3dgs_vjp(float3  mean_3, Matrix<float, 3, 3>  iscl_rot_3, float opacity_3, float3  rgb_1, float3  ray_o_3, float3  ray_d_3, float3  v_out_rgb_0, float v_depth_0, float3  * v_mean_1, Matrix<float, 3, 3>  * v_iscl_rot_2, float * v_opacity_1, float3  * v_rgb_0, float3  * v_ray_o_2, float3  * v_ray_d_2)
{
    float3  _S1303 = make_float3 (0.0f);
    DiffPair_vectorx3Cfloatx2C3x3E_0 dp_mean_1;
    (&dp_mean_1)->primal_0 = mean_3;
    (&dp_mean_1)->differential_0 = _S1303;
    Matrix<float, 3, 3>  _S1304 = makeMatrix<float, 3, 3> (0.0f);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 dp_iscl_rot_1;
    (&dp_iscl_rot_1)->primal_0 = iscl_rot_3;
    (&dp_iscl_rot_1)->differential_0 = _S1304;
    DiffPair_float_0 dp_opacity_1;
    (&dp_opacity_1)->primal_0 = opacity_3;
    (&dp_opacity_1)->differential_0 = 0.0f;
    DiffPair_vectorx3Cfloatx2C3x3E_0 dp_rgb_0;
    (&dp_rgb_0)->primal_0 = rgb_1;
    (&dp_rgb_0)->differential_0 = _S1303;
    DiffPair_vectorx3Cfloatx2C3x3E_0 dp_ray_o_1;
    (&dp_ray_o_1)->primal_0 = ray_o_3;
    (&dp_ray_o_1)->differential_0 = _S1303;
    DiffPair_vectorx3Cfloatx2C3x3E_0 dp_ray_d_1;
    (&dp_ray_d_1)->primal_0 = ray_d_3;
    (&dp_ray_d_1)->differential_0 = _S1303;
    s_bwd_evaluate_color_3dgs_0(&dp_mean_1, &dp_iscl_rot_1, &dp_opacity_1, &dp_rgb_0, &dp_ray_o_1, &dp_ray_d_1, v_out_rgb_0, v_depth_0);
    *v_mean_1 = dp_mean_1.differential_0;
    *v_iscl_rot_2 = dp_iscl_rot_1.differential_0;
    *v_opacity_1 = dp_opacity_1.differential_0;
    *v_rgb_0 = dp_rgb_0.differential_0;
    *v_ray_o_2 = dp_ray_o_1.differential_0;
    *v_ray_d_2 = dp_ray_d_1.differential_0;
    return;
}

inline __device__ void evaluate_color_3dgs_normal(float3  mean_4, Matrix<float, 3, 3>  iscl_rot_4, float opacity_4, float3  rgb_2, float3  ray_o_4, float3  ray_d_4, float3  * out_rgb_1, float * depth_1, float3  * normal_0)
{
    *out_rgb_1 = rgb_2;
    float3  gro_0 = mul_2(iscl_rot_4, ray_o_4 - mean_4);
    float3  grd_2 = mul_2(iscl_rot_4, ray_d_4);
    float _S1305 = - dot_1(gro_0, grd_2) / dot_1(grd_2, grd_2);
    *depth_1 = _S1305;
    float3  n_3 = mul_3(gro_0 + make_float3 (2.0f * _S1305) * grd_2, iscl_rot_4);
    *normal_0 = - n_3 * make_float3 ((F32_rsqrt((dot_1(n_3, n_3)))));
    return;
}

inline __device__ float3  s_primal_ctx_mul_1(float3  _S1306, Matrix<float, 3, 3>  _S1307)
{
    return mul_3(_S1306, _S1307);
}

inline __device__ float s_primal_ctx_rsqrt_0(float _S1308)
{
    return (F32_rsqrt((_S1308)));
}

inline __device__ void s_bwd_prop_rsqrt_0(DiffPair_float_0 * _S1309, float _S1310)
{
    _d_rsqrt_0(_S1309, _S1310);
    return;
}

inline __device__ void s_bwd_prop_evaluate_color_3dgs_normal_0(DiffPair_vectorx3Cfloatx2C3x3E_0 * dpmean_2, DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 * dpiscl_rot_2, DiffPair_float_0 * dpopacity_2, DiffPair_vectorx3Cfloatx2C3x3E_0 * dprgb_1, DiffPair_vectorx3Cfloatx2C3x3E_0 * dpray_o_2, DiffPair_vectorx3Cfloatx2C3x3E_0 * dpray_d_2, float3  dpout_rgb_1, float dpdepth_1, float3  dpnormal_0)
{
    float3  _S1311 = (*dpray_o_2).primal_0 - (*dpmean_2).primal_0;
    float3  _S1312 = s_primal_ctx_mul_0((*dpiscl_rot_2).primal_0, _S1311);
    float3  _S1313 = s_primal_ctx_mul_0((*dpiscl_rot_2).primal_0, (*dpray_d_2).primal_0);
    float _S1314 = s_primal_ctx_dot_0(_S1313, _S1313);
    float _S1315 = - s_primal_ctx_dot_0(_S1312, _S1313);
    float _S1316 = _S1314 * _S1314;
    float _S1317 = 2.0f * (_S1315 / _S1314);
    float3  _S1318 = make_float3 (_S1317);
    float3  _S1319 = _S1312 + make_float3 (_S1317) * _S1313;
    float3  _S1320 = s_primal_ctx_mul_1(_S1319, (*dpiscl_rot_2).primal_0);
    float _S1321 = s_primal_ctx_dot_0(_S1320, _S1320);
    float3  _S1322 = - _S1320 * dpnormal_0;
    float3  _S1323 = make_float3 (s_primal_ctx_rsqrt_0(_S1321)) * dpnormal_0;
    float _S1324 = _S1322.x + _S1322.y + _S1322.z;
    DiffPair_float_0 _S1325;
    (&_S1325)->primal_0 = _S1321;
    (&_S1325)->differential_0 = 0.0f;
    s_bwd_prop_rsqrt_0(&_S1325, _S1324);
    float3  _S1326 = make_float3 (0.0f);
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S1327;
    (&_S1327)->primal_0 = _S1320;
    (&_S1327)->differential_0 = _S1326;
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S1328;
    (&_S1328)->primal_0 = _S1320;
    (&_S1328)->differential_0 = _S1326;
    s_bwd_prop_dot_0(&_S1327, &_S1328, _S1325.differential_0);
    float3  _S1329 = _S1328.differential_0 + _S1327.differential_0 + - _S1323;
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S1330;
    (&_S1330)->primal_0 = _S1319;
    (&_S1330)->differential_0 = _S1326;
    Matrix<float, 3, 3>  _S1331 = makeMatrix<float, 3, 3> (0.0f);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S1332;
    (&_S1332)->primal_0 = (*dpiscl_rot_2).primal_0;
    (&_S1332)->differential_0 = _S1331;
    s_bwd_prop_mul_0(&_S1330, &_S1332, _S1329);
    float3  _S1333 = _S1318 * _S1330.differential_0;
    float3  _S1334 = _S1313 * _S1330.differential_0;
    float _S1335 = (dpdepth_1 + 2.0f * (_S1334.x + _S1334.y + _S1334.z)) / _S1316;
    float _S1336 = _S1315 * - _S1335;
    float _S1337 = - (_S1314 * _S1335);
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S1338;
    (&_S1338)->primal_0 = _S1312;
    (&_S1338)->differential_0 = _S1326;
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S1339;
    (&_S1339)->primal_0 = _S1313;
    (&_S1339)->differential_0 = _S1326;
    s_bwd_prop_dot_0(&_S1338, &_S1339, _S1337);
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S1340;
    (&_S1340)->primal_0 = _S1313;
    (&_S1340)->differential_0 = _S1326;
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S1341;
    (&_S1341)->primal_0 = _S1313;
    (&_S1341)->differential_0 = _S1326;
    s_bwd_prop_dot_0(&_S1340, &_S1341, _S1336);
    float3  _S1342 = _S1333 + _S1339.differential_0 + _S1341.differential_0 + _S1340.differential_0;
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S1343;
    (&_S1343)->primal_0 = (*dpiscl_rot_2).primal_0;
    (&_S1343)->differential_0 = _S1331;
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S1344;
    (&_S1344)->primal_0 = (*dpray_d_2).primal_0;
    (&_S1344)->differential_0 = _S1326;
    s_bwd_prop_mul_2(&_S1343, &_S1344, _S1342);
    float3  _S1345 = _S1330.differential_0 + _S1338.differential_0;
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S1346;
    (&_S1346)->primal_0 = (*dpiscl_rot_2).primal_0;
    (&_S1346)->differential_0 = _S1331;
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S1347;
    (&_S1347)->primal_0 = _S1311;
    (&_S1347)->differential_0 = _S1326;
    s_bwd_prop_mul_2(&_S1346, &_S1347, _S1345);
    float3  _S1348 = - _S1347.differential_0;
    dpray_d_2->primal_0 = (*dpray_d_2).primal_0;
    dpray_d_2->differential_0 = _S1344.differential_0;
    dpray_o_2->primal_0 = (*dpray_o_2).primal_0;
    dpray_o_2->differential_0 = _S1347.differential_0;
    dprgb_1->primal_0 = (*dprgb_1).primal_0;
    dprgb_1->differential_0 = dpout_rgb_1;
    dpopacity_2->primal_0 = (*dpopacity_2).primal_0;
    dpopacity_2->differential_0 = 0.0f;
    Matrix<float, 3, 3>  _S1349 = _S1332.differential_0 + _S1343.differential_0 + _S1346.differential_0;
    dpiscl_rot_2->primal_0 = (*dpiscl_rot_2).primal_0;
    dpiscl_rot_2->differential_0 = _S1349;
    dpmean_2->primal_0 = (*dpmean_2).primal_0;
    dpmean_2->differential_0 = _S1348;
    return;
}

inline __device__ void s_bwd_evaluate_color_3dgs_normal_0(DiffPair_vectorx3Cfloatx2C3x3E_0 * _S1350, DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 * _S1351, DiffPair_float_0 * _S1352, DiffPair_vectorx3Cfloatx2C3x3E_0 * _S1353, DiffPair_vectorx3Cfloatx2C3x3E_0 * _S1354, DiffPair_vectorx3Cfloatx2C3x3E_0 * _S1355, float3  _S1356, float _S1357, float3  _S1358)
{
    s_bwd_prop_evaluate_color_3dgs_normal_0(_S1350, _S1351, _S1352, _S1353, _S1354, _S1355, _S1356, _S1357, _S1358);
    return;
}

inline __device__ void evaluate_color_3dgs_normal_vjp(float3  mean_5, Matrix<float, 3, 3>  iscl_rot_5, float opacity_5, float3  rgb_3, float3  ray_o_5, float3  ray_d_5, float3  v_out_rgb_1, float v_depth_1, float3  v_normal_0, float3  * v_mean_2, Matrix<float, 3, 3>  * v_iscl_rot_3, float * v_opacity_2, float3  * v_rgb_1, float3  * v_ray_o_3, float3  * v_ray_d_3)
{
    float3  _S1359 = make_float3 (0.0f);
    DiffPair_vectorx3Cfloatx2C3x3E_0 dp_mean_2;
    (&dp_mean_2)->primal_0 = mean_5;
    (&dp_mean_2)->differential_0 = _S1359;
    Matrix<float, 3, 3>  _S1360 = makeMatrix<float, 3, 3> (0.0f);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 dp_iscl_rot_2;
    (&dp_iscl_rot_2)->primal_0 = iscl_rot_5;
    (&dp_iscl_rot_2)->differential_0 = _S1360;
    DiffPair_float_0 dp_opacity_2;
    (&dp_opacity_2)->primal_0 = opacity_5;
    (&dp_opacity_2)->differential_0 = 0.0f;
    DiffPair_vectorx3Cfloatx2C3x3E_0 dp_rgb_1;
    (&dp_rgb_1)->primal_0 = rgb_3;
    (&dp_rgb_1)->differential_0 = _S1359;
    DiffPair_vectorx3Cfloatx2C3x3E_0 dp_ray_o_2;
    (&dp_ray_o_2)->primal_0 = ray_o_5;
    (&dp_ray_o_2)->differential_0 = _S1359;
    DiffPair_vectorx3Cfloatx2C3x3E_0 dp_ray_d_2;
    (&dp_ray_d_2)->primal_0 = ray_d_5;
    (&dp_ray_d_2)->differential_0 = _S1359;
    s_bwd_evaluate_color_3dgs_normal_0(&dp_mean_2, &dp_iscl_rot_2, &dp_opacity_2, &dp_rgb_1, &dp_ray_o_2, &dp_ray_d_2, v_out_rgb_1, v_depth_1, v_normal_0);
    *v_mean_2 = dp_mean_2.differential_0;
    *v_iscl_rot_3 = dp_iscl_rot_2.differential_0;
    *v_opacity_2 = dp_opacity_2.differential_0;
    *v_rgb_1 = dp_rgb_1.differential_0;
    *v_ray_o_3 = dp_ray_o_2.differential_0;
    *v_ray_d_3 = dp_ray_d_2.differential_0;
    return;
}

inline __device__ Matrix<float, 3, 3>  compute_2dgs_iscl_rot(float4  quat_7, float3  scale_6)
{
    float x_29 = quat_7.y;
    float x2_7 = x_29 * x_29;
    float y2_7 = quat_7.z * quat_7.z;
    float z2_7 = quat_7.w * quat_7.w;
    float xy_7 = quat_7.y * quat_7.z;
    float xz_7 = quat_7.y * quat_7.w;
    float yz_7 = quat_7.z * quat_7.w;
    float wx_7 = quat_7.x * quat_7.y;
    float wy_7 = quat_7.x * quat_7.z;
    float wz_7 = quat_7.x * quat_7.w;
    return mul_1(makeMatrix<float, 3, 3> ((F32_exp((- scale_6.x))), 0.0f, 0.0f, 0.0f, (F32_exp((- scale_6.y))), 0.0f, 0.0f, 0.0f, 1.0f), transpose_0(transpose_0(makeMatrix<float, 3, 3> (1.0f - 2.0f * (y2_7 + z2_7), 2.0f * (xy_7 + wz_7), 2.0f * (xz_7 - wy_7), 2.0f * (xy_7 - wz_7), 1.0f - 2.0f * (x2_7 + z2_7), 2.0f * (yz_7 + wx_7), 2.0f * (xz_7 + wy_7), 2.0f * (yz_7 - wx_7), 1.0f - 2.0f * (x2_7 + y2_7)))));
}

inline __device__ void s_bwd_prop_compute_2dgs_iscl_rot_0(DiffPair_vectorx3Cfloatx2C4x3E_0 * dpquat_1, DiffPair_vectorx3Cfloatx2C3x3E_0 * dpscale_1, Matrix<float, 3, 3>  _s_dOut_4)
{
    float _S1361 = (*dpquat_1).primal_0.y;
    float x2_8 = _S1361 * _S1361;
    float y2_8 = (*dpquat_1).primal_0.z * (*dpquat_1).primal_0.z;
    float z2_8 = (*dpquat_1).primal_0.w * (*dpquat_1).primal_0.w;
    float xy_8 = (*dpquat_1).primal_0.y * (*dpquat_1).primal_0.z;
    float xz_8 = (*dpquat_1).primal_0.y * (*dpquat_1).primal_0.w;
    float yz_8 = (*dpquat_1).primal_0.z * (*dpquat_1).primal_0.w;
    float wx_8 = (*dpquat_1).primal_0.x * (*dpquat_1).primal_0.y;
    float wy_8 = (*dpquat_1).primal_0.x * (*dpquat_1).primal_0.z;
    float wz_8 = (*dpquat_1).primal_0.x * (*dpquat_1).primal_0.w;
    float _S1362 = - (*dpscale_1).primal_0.x;
    float _S1363 = - (*dpscale_1).primal_0.y;
    Matrix<float, 3, 3>  _S1364 = transpose_0(transpose_0(makeMatrix<float, 3, 3> (1.0f - 2.0f * (y2_8 + z2_8), 2.0f * (xy_8 + wz_8), 2.0f * (xz_8 - wy_8), 2.0f * (xy_8 - wz_8), 1.0f - 2.0f * (x2_8 + z2_8), 2.0f * (yz_8 + wx_8), 2.0f * (xz_8 + wy_8), 2.0f * (yz_8 - wx_8), 1.0f - 2.0f * (x2_8 + y2_8))));
    Matrix<float, 3, 3>  _S1365 = makeMatrix<float, 3, 3> (0.0f);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S1366;
    (&_S1366)->primal_0 = makeMatrix<float, 3, 3> (s_primal_ctx_exp_1(_S1362), 0.0f, 0.0f, 0.0f, s_primal_ctx_exp_1(_S1363), 0.0f, 0.0f, 0.0f, 1.0f);
    (&_S1366)->differential_0 = _S1365;
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S1367;
    (&_S1367)->primal_0 = _S1364;
    (&_S1367)->differential_0 = _S1365;
    s_bwd_prop_mul_1(&_S1366, &_S1367, _s_dOut_4);
    Matrix<float, 3, 3>  _S1368 = transpose_0(_S1367.differential_0);
    DiffPair_float_0 _S1369;
    (&_S1369)->primal_0 = _S1363;
    (&_S1369)->differential_0 = 0.0f;
    s_bwd_prop_exp_1(&_S1369, _S1366.differential_0.rows[int(1)].y);
    float _S1370 = - _S1369.differential_0;
    DiffPair_float_0 _S1371;
    (&_S1371)->primal_0 = _S1362;
    (&_S1371)->differential_0 = 0.0f;
    s_bwd_prop_exp_1(&_S1371, _S1366.differential_0.rows[int(0)].x);
    Matrix<float, 3, 3>  _S1372 = transpose_0(_S1368);
    float _S1373 = 2.0f * - _S1372.rows[int(2)].z;
    float _S1374 = 2.0f * _S1372.rows[int(2)].y;
    float _S1375 = 2.0f * _S1372.rows[int(2)].x;
    float _S1376 = 2.0f * _S1372.rows[int(1)].z;
    float _S1377 = 2.0f * - _S1372.rows[int(1)].y;
    float _S1378 = 2.0f * _S1372.rows[int(1)].x;
    float _S1379 = 2.0f * _S1372.rows[int(0)].z;
    float _S1380 = 2.0f * _S1372.rows[int(0)].y;
    float _S1381 = 2.0f * - _S1372.rows[int(0)].x;
    float _S1382 = - _S1378 + _S1380;
    float _S1383 = _S1375 + - _S1379;
    float _S1384 = - _S1374 + _S1376;
    float _S1385 = _S1374 + _S1376;
    float _S1386 = _S1375 + _S1379;
    float _S1387 = _S1378 + _S1380;
    float _S1388 = (*dpquat_1).primal_0.w * (_S1377 + _S1381);
    float _S1389 = (*dpquat_1).primal_0.z * (_S1373 + _S1381);
    float _S1390 = (*dpquat_1).primal_0.y * (_S1373 + _S1377);
    float _S1391 = (*dpquat_1).primal_0.x * _S1382 + (*dpquat_1).primal_0.z * _S1385 + (*dpquat_1).primal_0.y * _S1386 + _S1388 + _S1388;
    float _S1392 = (*dpquat_1).primal_0.x * _S1383 + (*dpquat_1).primal_0.w * _S1385 + (*dpquat_1).primal_0.y * _S1387 + _S1389 + _S1389;
    float _S1393 = (*dpquat_1).primal_0.x * _S1384 + (*dpquat_1).primal_0.w * _S1386 + (*dpquat_1).primal_0.z * _S1387 + _S1390 + _S1390;
    float _S1394 = (*dpquat_1).primal_0.w * _S1382 + (*dpquat_1).primal_0.z * _S1383 + (*dpquat_1).primal_0.y * _S1384;
    float3  _S1395 = make_float3 (- _S1371.differential_0, _S1370, 0.0f);
    dpscale_1->primal_0 = (*dpscale_1).primal_0;
    dpscale_1->differential_0 = _S1395;
    float4  _S1396 = make_float4 (0.0f);
    *&((&_S1396)->w) = _S1391;
    *&((&_S1396)->z) = _S1392;
    *&((&_S1396)->y) = _S1393;
    *&((&_S1396)->x) = _S1394;
    dpquat_1->primal_0 = (*dpquat_1).primal_0;
    dpquat_1->differential_0 = _S1396;
    return;
}

inline __device__ void s_bwd_compute_2dgs_iscl_rot_0(DiffPair_vectorx3Cfloatx2C4x3E_0 * _S1397, DiffPair_vectorx3Cfloatx2C3x3E_0 * _S1398, Matrix<float, 3, 3>  _S1399)
{
    s_bwd_prop_compute_2dgs_iscl_rot_0(_S1397, _S1398, _S1399);
    return;
}

inline __device__ void compute_2dgs_iscl_rot_vjp(float4  quat_8, float3  scale_7, Matrix<float, 3, 3>  v_iscl_rot_4, float4  * v_quat_1, float3  * v_scale_1)
{
    float4  _S1400 = make_float4 (0.0f);
    DiffPair_vectorx3Cfloatx2C4x3E_0 dp_quat_1;
    (&dp_quat_1)->primal_0 = quat_8;
    (&dp_quat_1)->differential_0 = _S1400;
    float3  _S1401 = make_float3 (0.0f);
    DiffPair_vectorx3Cfloatx2C3x3E_0 dp_scale_1;
    (&dp_scale_1)->primal_0 = scale_7;
    (&dp_scale_1)->differential_0 = _S1401;
    s_bwd_compute_2dgs_iscl_rot_0(&dp_quat_1, &dp_scale_1, v_iscl_rot_4);
    *v_quat_1 = dp_quat_1.differential_0;
    *v_scale_1 = dp_scale_1.differential_0;
    return;
}

inline __device__ float evaluate_alpha_2dgs(float3  mean_6, Matrix<float, 3, 3>  iscl_rot_6, float opacity_6, float3  ray_o_6, float3  ray_d_6)
{
    SurfelHit_0 h_0;
    float3  gro_1 = mul_2(iscl_rot_6, ray_o_6 - mean_6);
    float3  grd_3 = mul_2(iscl_rot_6, ray_d_6);
    float _S1402 = grd_3.z;
    if((_S1402 * _S1402) > (9.99999997475242708e-07f * dot_1(ray_d_6, ray_d_6)))
    {
        float _S1403 = - gro_1.z / _S1402;
        (&h_0)->t_hit_0 = _S1403;
        float2  uv_46 = float2 {gro_1.x, gro_1.y} + make_float2 (_S1403) * float2 {grd_3.x, grd_3.y};
        (&h_0)->g_0 = (F32_exp((-0.5f * dot_0(uv_46, uv_46))));
    }
    else
    {
        (&h_0)->t_hit_0 = 0.0f;
        (&h_0)->g_0 = 0.0f;
    }
    SurfelHit_0 _S1404 = h_0;
    return opacity_6 * _S1404.g_0;
}

inline __device__ float evaluate_2dgs(float3  mean_7, Matrix<float, 3, 3>  iscl_rot_7, float opacity_7, float3  rgb_4, float3  ray_o_7, float3  ray_d_7, float3  * out_rgb_2, float * depth_2, float3  * normal_1)
{
    *out_rgb_2 = rgb_4;
    SurfelHit_0 h_1;
    float3  gro_2 = mul_2(iscl_rot_7, ray_o_7 - mean_7);
    float3  grd_4 = mul_2(iscl_rot_7, ray_d_7);
    float _S1405 = grd_4.z;
    if((_S1405 * _S1405) > (9.99999997475242708e-07f * dot_1(ray_d_7, ray_d_7)))
    {
        float _S1406 = - gro_2.z / _S1405;
        (&h_1)->t_hit_0 = _S1406;
        float2  uv_47 = float2 {gro_2.x, gro_2.y} + make_float2 (_S1406) * float2 {grd_4.x, grd_4.y};
        (&h_1)->g_0 = (F32_exp((-0.5f * dot_0(uv_47, uv_47))));
    }
    else
    {
        (&h_1)->t_hit_0 = 0.0f;
        (&h_1)->g_0 = 0.0f;
    }
    SurfelHit_0 _S1407 = h_1;
    *depth_2 = _S1407.t_hit_0;
    float3  n_4 = make_float3 (iscl_rot_7.rows[int(2)].x, iscl_rot_7.rows[int(2)].y, iscl_rot_7.rows[int(2)].z);
    float3  _S1408;
    if((dot_1(n_4, ray_d_7)) > 0.0f)
    {
        _S1408 = - n_4;
    }
    else
    {
        _S1408 = n_4;
    }
    *normal_1 = _S1408;
    return opacity_7 * _S1407.g_0;
}

inline __device__ void evaluate_color_2dgs(float3  mean_8, Matrix<float, 3, 3>  iscl_rot_8, float opacity_8, float3  rgb_5, float3  ray_o_8, float3  ray_d_8, float3  * out_rgb_3, float * depth_3, float3  * normal_2)
{
    float _S1409 = evaluate_2dgs(mean_8, iscl_rot_8, opacity_8, rgb_5, ray_o_8, ray_d_8, out_rgb_3, depth_3, normal_2);
    return;
}

inline __device__ float s_primal_ctx_dot_1(float2  _S1410, float2  _S1411)
{
    return dot_0(_S1410, _S1411);
}

inline __device__ void s_bwd_prop_dot_1(DiffPair_vectorx3Cfloatx2C2x3E_0 * _S1412, DiffPair_vectorx3Cfloatx2C2x3E_0 * _S1413, float _S1414)
{
    _d_dot_0(_S1412, _S1413, _S1414);
    return;
}

inline __device__ void s_bwd_prop_evaluate_2dgs_0(DiffPair_vectorx3Cfloatx2C3x3E_0 * dpmean_3, DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 * dpiscl_rot_3, DiffPair_float_0 * dpopacity_3, DiffPair_vectorx3Cfloatx2C3x3E_0 * dprgb_2, DiffPair_vectorx3Cfloatx2C3x3E_0 * dpray_o_3, DiffPair_vectorx3Cfloatx2C3x3E_0 * dpray_d_3, float3  dpout_rgb_2, float dpdepth_2, float3  dpnormal_1, float _s_dOut_5)
{
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S1415 = *dpiscl_rot_3;
    DiffPair_float_0 _S1416 = *dpopacity_3;
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S1417 = *dpray_d_3;
    float2  _S1418 = make_float2 (0.0f);
    float3  _S1419 = (*dpray_o_3).primal_0 - (*dpmean_3).primal_0;
    float3  _S1420 = s_primal_ctx_mul_0((*dpiscl_rot_3).primal_0, _S1419);
    float3  _S1421 = s_primal_ctx_mul_0((*dpiscl_rot_3).primal_0, (*dpray_d_3).primal_0);
    float _S1422 = _S1421.z;
    float _S1423 = _S1422 * _S1422;
    bool _S1424 = _S1423 > (9.99999997475242708e-07f * s_primal_ctx_dot_0((*dpray_d_3).primal_0, (*dpray_d_3).primal_0));
    SurfelHit_0 h_2;
    float _S1425;
    float _S1426;
    float _S1427;
    float2  _S1428;
    float2  _S1429;
    float2  _S1430;
    if(_S1424)
    {
        float _S1431 = - _S1420.z;
        float _S1432 = _S1431 / _S1422;
        float2  _S1433 = make_float2 (_S1432);
        float2  _S1434 = float2 {_S1421.x, _S1421.y};
        float2  uv_48 = float2 {_S1420.x, _S1420.y} + make_float2 (_S1432) * _S1434;
        float _S1435 = -0.5f * s_primal_ctx_dot_1(uv_48, uv_48);
        (&h_2)->g_0 = s_primal_ctx_exp_1(_S1435);
        (&h_2)->t_hit_0 = _S1432;
        _S1425 = _S1435;
        _S1428 = uv_48;
        _S1429 = _S1433;
        _S1430 = _S1434;
        _S1426 = _S1423;
        _S1427 = _S1431;
    }
    else
    {
        (&h_2)->g_0 = 0.0f;
        (&h_2)->t_hit_0 = 0.0f;
        _S1425 = 0.0f;
        _S1428 = _S1418;
        _S1429 = _S1418;
        _S1430 = _S1418;
        _S1426 = 0.0f;
        _S1427 = 0.0f;
    }
    float3  n_5 = make_float3 (_S1415.primal_0.rows[int(2)].x, _S1415.primal_0.rows[int(2)].y, _S1415.primal_0.rows[int(2)].z);
    bool _S1436 = (s_primal_ctx_dot_0(n_5, _S1417.primal_0)) > 0.0f;
    float3  _S1437 = make_float3 (0.0f);
    SurfelHit_0 _S1438 = SurfelHit_x24_syn_dzero_0();
    float _S1439 = _S1416.primal_0 * _s_dOut_5;
    float _S1440 = h_2.g_0 * _s_dOut_5;
    SurfelHit_0 _S1441 = _S1438;
    (&_S1441)->g_0 = _S1439;
    SurfelHit_0 _S1442 = _S1438;
    SurfelHit_0 _S1443 = _S1441;
    SurfelHit_0 _S1444 = SurfelHit_x24_syn_dadd_0(&_S1442, &_S1443);
    float3  _S1445;
    if(_S1436)
    {
        _S1445 = - dpnormal_1;
    }
    else
    {
        _S1445 = dpnormal_1;
    }
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S1446;
    (&_S1446)->primal_0 = n_5;
    (&_S1446)->differential_0 = _S1437;
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S1447;
    (&_S1447)->primal_0 = _S1417.primal_0;
    (&_S1447)->differential_0 = _S1437;
    s_bwd_prop_dot_0(&_S1446, &_S1447, 0.0f);
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S1448 = _S1447;
    float3  _S1449 = _S1446.differential_0 + _S1445;
    float3  _S1450 = _S1437;
    *&((&_S1450)->z) = _S1449.z;
    *&((&_S1450)->y) = _S1449.y;
    *&((&_S1450)->x) = _S1449.x;
    Matrix<float, 3, 3>  _S1451 = makeMatrix<float, 3, 3> (0.0f);
    Matrix<float, 3, 3>  _S1452 = _S1451;
    _S1452[int(2)] = _S1450;
    Matrix<float, 3, 3>  _S1453 = _S1452;
    SurfelHit_0 _S1454 = _S1438;
    (&_S1454)->t_hit_0 = dpdepth_2;
    SurfelHit_0 _S1455 = _S1444;
    SurfelHit_0 _S1456 = _S1454;
    SurfelHit_0 _S1457 = SurfelHit_x24_syn_dadd_0(&_S1455, &_S1456);
    float3  _S1458;
    if(_S1424)
    {
        DiffPair_float_0 _S1459;
        (&_S1459)->primal_0 = _S1425;
        (&_S1459)->differential_0 = 0.0f;
        s_bwd_prop_exp_1(&_S1459, _S1457.g_0);
        float _S1460 = -0.5f * _S1459.differential_0;
        DiffPair_vectorx3Cfloatx2C2x3E_0 _S1461;
        (&_S1461)->primal_0 = _S1428;
        (&_S1461)->differential_0 = _S1418;
        DiffPair_vectorx3Cfloatx2C2x3E_0 _S1462;
        (&_S1462)->primal_0 = _S1428;
        (&_S1462)->differential_0 = _S1418;
        s_bwd_prop_dot_1(&_S1461, &_S1462, _S1460);
        float2  _S1463 = _S1462.differential_0 + _S1461.differential_0;
        float2  _S1464 = _S1429 * _S1463;
        float2  _S1465 = _S1430 * _S1463;
        float _S1466 = (_S1457.t_hit_0 + _S1465.x + _S1465.y) / _S1426;
        float3  _S1467 = make_float3 (_S1463.x, _S1463.y, - (_S1422 * _S1466));
        float3  _S1468 = make_float3 (_S1464.x, _S1464.y, 0.0f);
        _S1425 = _S1427 * - _S1466;
        _S1445 = _S1468;
        _S1458 = _S1467;
    }
    else
    {
        _S1425 = 0.0f;
        _S1445 = _S1437;
        _S1458 = _S1437;
    }
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S1469;
    (&_S1469)->primal_0 = _S1417.primal_0;
    (&_S1469)->differential_0 = _S1437;
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S1470;
    (&_S1470)->primal_0 = _S1417.primal_0;
    (&_S1470)->differential_0 = _S1437;
    s_bwd_prop_dot_0(&_S1469, &_S1470, 0.0f);
    float3  _S1471 = _S1445 + make_float3 (0.0f, 0.0f, _S1425);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S1472;
    (&_S1472)->primal_0 = _S1415.primal_0;
    (&_S1472)->differential_0 = _S1451;
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S1473;
    (&_S1473)->primal_0 = _S1417.primal_0;
    (&_S1473)->differential_0 = _S1437;
    s_bwd_prop_mul_2(&_S1472, &_S1473, _S1471);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 _S1474;
    (&_S1474)->primal_0 = _S1415.primal_0;
    (&_S1474)->differential_0 = _S1451;
    DiffPair_vectorx3Cfloatx2C3x3E_0 _S1475;
    (&_S1475)->primal_0 = _S1419;
    (&_S1475)->differential_0 = _S1437;
    s_bwd_prop_mul_2(&_S1474, &_S1475, _S1458);
    float3  _S1476 = - _S1475.differential_0;
    float3  _S1477 = _S1470.differential_0 + _S1469.differential_0 + _S1473.differential_0 + _S1448.differential_0;
    dpray_d_3->primal_0 = (*dpray_d_3).primal_0;
    dpray_d_3->differential_0 = _S1477;
    dpray_o_3->primal_0 = (*dpray_o_3).primal_0;
    dpray_o_3->differential_0 = _S1475.differential_0;
    dprgb_2->primal_0 = (*dprgb_2).primal_0;
    dprgb_2->differential_0 = dpout_rgb_2;
    dpopacity_3->primal_0 = (*dpopacity_3).primal_0;
    dpopacity_3->differential_0 = _S1440;
    Matrix<float, 3, 3>  _S1478 = _S1472.differential_0 + _S1474.differential_0 + _S1453;
    dpiscl_rot_3->primal_0 = (*dpiscl_rot_3).primal_0;
    dpiscl_rot_3->differential_0 = _S1478;
    dpmean_3->primal_0 = (*dpmean_3).primal_0;
    dpmean_3->differential_0 = _S1476;
    return;
}

inline __device__ void s_bwd_evaluate_2dgs_0(DiffPair_vectorx3Cfloatx2C3x3E_0 * _S1479, DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 * _S1480, DiffPair_float_0 * _S1481, DiffPair_vectorx3Cfloatx2C3x3E_0 * _S1482, DiffPair_vectorx3Cfloatx2C3x3E_0 * _S1483, DiffPair_vectorx3Cfloatx2C3x3E_0 * _S1484, float3  _S1485, float _S1486, float3  _S1487, float _S1488)
{
    s_bwd_prop_evaluate_2dgs_0(_S1479, _S1480, _S1481, _S1482, _S1483, _S1484, _S1485, _S1486, _S1487, _S1488);
    return;
}

inline __device__ void evaluate_2dgs_vjp(float3  mean_9, Matrix<float, 3, 3>  iscl_rot_9, float opacity_9, float3  rgb_6, float3  ray_o_9, float3  ray_d_9, float v_alpha_1, float3  v_out_rgb_2, float v_depth_2, float3  v_normal_1, float3  * v_mean_3, Matrix<float, 3, 3>  * v_iscl_rot_5, float * v_opacity_3, float3  * v_rgb_2, float3  * v_ray_o_4, float3  * v_ray_d_4)
{
    float3  _S1489 = make_float3 (0.0f);
    DiffPair_vectorx3Cfloatx2C3x3E_0 dp_mean_3;
    (&dp_mean_3)->primal_0 = mean_9;
    (&dp_mean_3)->differential_0 = _S1489;
    Matrix<float, 3, 3>  _S1490 = makeMatrix<float, 3, 3> (0.0f);
    DiffPair_matrixx3Cfloatx2C3x2C3x3E_0 dp_iscl_rot_3;
    (&dp_iscl_rot_3)->primal_0 = iscl_rot_9;
    (&dp_iscl_rot_3)->differential_0 = _S1490;
    DiffPair_float_0 dp_opacity_3;
    (&dp_opacity_3)->primal_0 = opacity_9;
    (&dp_opacity_3)->differential_0 = 0.0f;
    DiffPair_vectorx3Cfloatx2C3x3E_0 dp_rgb_2;
    (&dp_rgb_2)->primal_0 = rgb_6;
    (&dp_rgb_2)->differential_0 = _S1489;
    DiffPair_vectorx3Cfloatx2C3x3E_0 dp_ray_o_3;
    (&dp_ray_o_3)->primal_0 = ray_o_9;
    (&dp_ray_o_3)->differential_0 = _S1489;
    DiffPair_vectorx3Cfloatx2C3x3E_0 dp_ray_d_3;
    (&dp_ray_d_3)->primal_0 = ray_d_9;
    (&dp_ray_d_3)->differential_0 = _S1489;
    s_bwd_evaluate_2dgs_0(&dp_mean_3, &dp_iscl_rot_3, &dp_opacity_3, &dp_rgb_2, &dp_ray_o_3, &dp_ray_d_3, v_out_rgb_2, v_depth_2, v_normal_1, v_alpha_1);
    *v_mean_3 = dp_mean_3.differential_0;
    *v_iscl_rot_5 = dp_iscl_rot_3.differential_0;
    *v_opacity_3 = dp_opacity_3.differential_0;
    *v_rgb_2 = dp_rgb_2.differential_0;
    *v_ray_o_4 = dp_ray_o_3.differential_0;
    *v_ray_d_4 = dp_ray_d_3.differential_0;
    return;
}

inline __device__ uint stochastic_hash(uint pixel_0, uint splat_0, uint frame_0)
{
    uint state_0 = frame_0 * 747796405U + 2891336453U;
    uint word_0 = ((state_0 >> ((state_0 >> 28U) + 4U)) ^ state_0) * 277803737U;
    uint state_1 = (splat_0 ^ ((word_0 >> 22U) ^ word_0)) * 747796405U + 2891336453U;
    uint word_1 = ((state_1 >> ((state_1 >> 28U) + 4U)) ^ state_1) * 277803737U;
    uint state_2 = (pixel_0 ^ ((word_1 >> 22U) ^ word_1)) * 747796405U + 2891336453U;
    uint word_2 = ((state_2 >> ((state_2 >> 28U) + 4U)) ^ state_2) * 277803737U;
    return (word_2 >> 22U) ^ word_2;
}

inline __device__ float stochastic_uniform(uint h_3, uint sample_0)
{
    uint state_3 = (h_3 + sample_0) * 747796405U + 2891336453U;
    uint word_3 = ((state_3 >> ((state_3 >> 28U) + 4U)) ^ state_3) * 277803737U;
    return float(((word_3 >> 22U) ^ word_3) >> 8U) * 5.9604644775390625e-08f;
}

inline __device__ float3  max_0(float3  x_30, float3  y_3)
{
    float3  result_14;
    int i_9 = int(0);
    for(;;)
    {
        if(i_9 < int(3))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_14, i_9) = (F32_max((_slang_vector_get_element(x_30, i_9)), (_slang_vector_get_element(y_3, i_9))));
        i_9 = i_9 + int(1);
    }
    return result_14;
}

struct FootprintDisc_0
{
    float3  c0_0;
    float3  a_1;
    float3  b_1;
    bool inside_0;
};

inline __device__ bool footprint_planar_cov(float3  mean_10, float4  quat_9, float3  log_scale_0, float opacity_10, Matrix<float, 3, 3>  R_5, float3  t_2, float4  intrins_26, bool surfel_0, int planar_0, float2  * centre_0, float3  * cov_0)
{
    bool ok_3;
    if(planar_0 == int(2))
    {
        float3  scale_8 = exp_0(log_scale_0);
        if(surfel_0)
        {
            *&((&scale_8)->z) = 0.0f;
        }
        float4  _S1491 = normalize_1(quat_9);
        float x_31 = _S1491.y;
        float x2_9 = x_31 * x_31;
        float y2_9 = _S1491.z * _S1491.z;
        float z2_9 = _S1491.w * _S1491.w;
        float xy_9 = _S1491.y * _S1491.z;
        float xz_9 = _S1491.y * _S1491.w;
        float yz_9 = _S1491.z * _S1491.w;
        float wx_9 = _S1491.x * _S1491.y;
        float wy_9 = _S1491.x * _S1491.z;
        float wz_9 = _S1491.x * _S1491.w;
        Matrix<float, 3, 3>  M_3 = mul_1(transpose_0(makeMatrix<float, 3, 3> (1.0f - 2.0f * (y2_9 + z2_9), 2.0f * (xy_9 + wz_9), 2.0f * (xz_9 - wy_9), 2.0f * (xy_9 - wz_9), 1.0f - 2.0f * (x2_9 + z2_9), 2.0f * (yz_9 + wx_9), 2.0f * (xz_9 + wy_9), 2.0f * (yz_9 - wx_9), 1.0f - 2.0f * (x2_9 + y2_9))), makeMatrix<float, 3, 3> (scale_8.x, 0.0f, 0.0f, 0.0f, scale_8.y, 0.0f, 0.0f, 0.0f, scale_8.z));
        Matrix<float, 3, 3>  covar_c_0 = mul_1(mul_1(R_5, mul_1(M_3, transpose_0(M_3))), transpose_0(R_5));
        float3  mean_c_0 = mul_2(R_5, mean_10) + t_2;
        float r2_4 = 2.0f * (F32_log((opacity_10 / 0.00392156885936856f)));
        float fx_10 = intrins_26.x;
        float fy_10 = intrins_26.y;
        *centre_0 = make_float2 (fx_10 * mean_c_0.x + intrins_26.z, fy_10 * mean_c_0.y + intrins_26.w);
        *cov_0 = make_float3 (r2_4) * make_float3 (fx_10 * fx_10 * covar_c_0.rows[int(0)].x, fx_10 * fy_10 * covar_c_0.rows[int(0)].y, fy_10 * fy_10 * covar_c_0.rows[int(1)].y);
        ok_3 = true;
    }
    else
    {
        FootprintDisc_0 _S1492;
        for(;;)
        {
            float4  _S1493 = normalize_1(quat_9);
            float x_32 = _S1493.y;
            float x2_10 = x_32 * x_32;
            float y2_10 = _S1493.z * _S1493.z;
            float z2_10 = _S1493.w * _S1493.w;
            float xy_10 = _S1493.y * _S1493.z;
            float xz_10 = _S1493.y * _S1493.w;
            float yz_10 = _S1493.z * _S1493.w;
            float wx_10 = _S1493.x * _S1493.y;
            float wy_10 = _S1493.x * _S1493.z;
            float wz_10 = _S1493.x * _S1493.w;
            Matrix<float, 3, 3>  axes_0 = transpose_0(mul_1(R_5, transpose_0(makeMatrix<float, 3, 3> (1.0f - 2.0f * (y2_10 + z2_10), 2.0f * (xy_10 + wz_10), 2.0f * (xz_10 - wy_10), 2.0f * (xy_10 - wz_10), 1.0f - 2.0f * (x2_10 + z2_10), 2.0f * (yz_10 + wx_10), 2.0f * (xz_10 + wy_10), 2.0f * (yz_10 - wx_10), 1.0f - 2.0f * (x2_10 + y2_10)))));
            float3  _S1494 = mul_2(R_5, mean_10) + t_2;
            float3  _S1495 = exp_0(log_scale_0);
            float _S1496 = 2.0f * (F32_log((opacity_10 / 0.00392156885936856f)));
            for(;;)
            {
                FootprintDisc_0 d_0;
                (&d_0)->inside_0 = false;
                if(surfel_0)
                {
                    float r_86 = (F32_sqrt((_S1496)));
                    (&d_0)->c0_0 = _S1494;
                    (&d_0)->a_1 = make_float3 (r_86 * _S1495.x) * axes_0.rows[int(0)];
                    (&d_0)->b_1 = make_float3 (r_86 * _S1495.y) * axes_0.rows[int(1)];
                    _S1492 = d_0;
                    break;
                }
                float3  _S1497 = max_0(_S1495, make_float3 (0.00100000004749745f * (F32_max((_S1495.x), ((F32_max((_S1495.y), (_S1495.z))))))));
                float3  h_4 = mul_2(axes_0, _S1494) / _S1497;
                float hh_0 = dot_1(h_4, h_4);
                if(!(hh_0 > (1.0010000467300415f * _S1496)))
                {
                    (&d_0)->inside_0 = true;
                    (&d_0)->c0_0 = _S1494;
                    float3  _S1498 = make_float3 (0.0f);
                    (&d_0)->a_1 = _S1498;
                    (&d_0)->b_1 = _S1498;
                    _S1492 = d_0;
                    break;
                }
                float _S1499 = 1.0f - _S1496 / hh_0;
                float rho_0 = (F32_sqrt((_S1496 * _S1499)));
                float3  h_5 = h_4 * make_float3 ((F32_rsqrt((hh_0))));
                float _S1500 = h_5.z;
                float sg_0;
                if(_S1500 >= 0.0f)
                {
                    sg_0 = 1.0f;
                }
                else
                {
                    sg_0 = -1.0f;
                }
                float p_0 = -1.0f / (sg_0 + _S1500);
                float _S1501 = h_5.x;
                float _S1502 = h_5.y;
                float o_0 = _S1501 * _S1502 * p_0;
                float3  _S1503 = make_float3 (rho_0) * _S1497;
                float3  u1_0 = _S1503 * make_float3 (1.0f + sg_0 * _S1501 * _S1501 * p_0, sg_0 * o_0, - sg_0 * _S1501);
                float3  u2_0 = _S1503 * make_float3 (o_0, sg_0 + _S1502 * _S1502 * p_0, - _S1502);
                (&d_0)->c0_0 = _S1494 * make_float3 (_S1499);
                (&d_0)->a_1 = mul_3(u1_0, axes_0);
                (&d_0)->b_1 = mul_3(u2_0, axes_0);
                _S1492 = d_0;
                break;
            }
            break;
        }
        for(;;)
        {
            *centre_0 = make_float2 (0.0f);
            *cov_0 = make_float3 (0.0f);
            FootprintDisc_0 _S1504 = _S1492;
            float _S1505 = _S1492.c0_0.z;
            FootprintDisc_0 _S1506 = _S1492;
            float _S1507 = _S1492.a_1.z;
            FootprintDisc_0 _S1508 = _S1492;
            float _S1509 = _S1492.b_1.z;
            float den_0 = _S1505 * _S1505 - _S1507 * _S1507 - _S1509 * _S1509;
            if(_S1492.inside_0)
            {
                ok_3 = true;
            }
            else
            {
                if(_S1505 > 0.0f)
                {
                    ok_3 = den_0 > (9.99999997475242708e-07f * _S1505 * _S1505);
                }
                else
                {
                    ok_3 = false;
                }
                ok_3 = !ok_3;
            }
            if(ok_3)
            {
                break;
            }
            float inv_0 = 1.0f / den_0;
            float _S1510 = _S1504.c0_0.x;
            float _S1511 = _S1506.a_1.x;
            float _S1512 = _S1508.b_1.x;
            float _S1513 = _S1504.c0_0.y;
            float _S1514 = _S1506.a_1.y;
            float _S1515 = _S1508.b_1.y;
            float2  ctr_0 = make_float2 (_S1510 * _S1505 - _S1511 * _S1507 - _S1512 * _S1509, _S1513 * _S1505 - _S1514 * _S1507 - _S1515 * _S1509) * make_float2 (inv_0);
            float ab_x_0 = _S1511 * _S1509 - _S1507 * _S1512;
            float ab_y_0 = _S1514 * _S1509 - _S1507 * _S1515;
            float ca_x_0 = _S1510 * _S1507 - _S1505 * _S1511;
            float cb_x_0 = _S1510 * _S1509 - _S1505 * _S1512;
            float ca_y_0 = _S1513 * _S1507 - _S1505 * _S1514;
            float cb_y_0 = _S1513 * _S1509 - _S1505 * _S1515;
            float fx_11 = intrins_26.x;
            float fy_11 = intrins_26.y;
            *centre_0 = make_float2 (fx_11 * ctr_0.x + intrins_26.z, fy_11 * ctr_0.y + intrins_26.w);
            *cov_0 = make_float3 (fx_11 * fx_11 * (F32_max((ca_x_0 * ca_x_0 + cb_x_0 * cb_x_0 - ab_x_0 * ab_x_0), (0.0f))) * inv_0 * inv_0, fx_11 * fy_11 * (ca_x_0 * ca_y_0 + cb_x_0 * cb_y_0 - ab_x_0 * ab_y_0) * inv_0 * inv_0, fy_11 * fy_11 * (F32_max((ca_y_0 * ca_y_0 + cb_y_0 * cb_y_0 - ab_y_0 * ab_y_0), (0.0f))) * inv_0 * inv_0);
            break;
        }
        ok_3 = !ok_3;
    }
    *&(cov_0->x) = *&(cov_0->x) + 0.00999999977648258f;
    *&(cov_0->z) = *&(cov_0->z) + 0.00999999977648258f;
    return ok_3;
}

struct FootprintRay_0
{
    float3  c_3;
    float3  w_0;
    float f_0;
};

inline __device__ int footprint_rays_coverage(float3  mean_11, Matrix<float, 3, 3>  M_4, float opacity_11, bool surfel_1, float3  o_1, float3  d0_0, float3  d1_0, float3  d2_0, float3  d3_0)
{
    bool _S1516;
    if((dot_1(d0_0, d0_0)) == 0.0f)
    {
        _S1516 = true;
    }
    else
    {
        _S1516 = (dot_1(d1_0, d1_0)) == 0.0f;
    }
    if(_S1516)
    {
        _S1516 = true;
    }
    else
    {
        _S1516 = (dot_1(d2_0, d2_0)) == 0.0f;
    }
    if(_S1516)
    {
        _S1516 = true;
    }
    else
    {
        _S1516 = (dot_1(d3_0, d3_0)) == 0.0f;
    }
    if(_S1516)
    {
        return int(1);
    }
    int _S1517;
    float3  _S1518 = mul_2(M_4, o_1 - mean_11);
    float3  _S1519 = mul_2(M_4, d0_0);
    float3  _S1520 = mul_2(M_4, d1_0);
    float3  _S1521 = mul_2(M_4, d2_0);
    float3  _S1522 = mul_2(M_4, d3_0);
    float _S1523 = 2.0f * (F32_log((opacity_11 / 0.00392156885936856f)));
    for(;;)
    {
        float3  _S1524 = _S1519 * make_float3 ((F32_rsqrt(((F32_max((dot_1(_S1519, _S1519)), (9.99999991097578965e-38f)))))));
        FootprintRay_0 k_3;
        if(surfel_1)
        {
            float _S1525 = _S1524.z;
            float _S1526 = _S1518.z;
            (&k_3)->c_3 = make_float3 (_S1518.x * _S1525 - _S1526 * _S1524.x, _S1518.y * _S1525 - _S1526 * _S1524.y, 0.0f);
            (&k_3)->w_0 = make_float3 (_S1525, 0.0f, 0.0f);
            (&k_3)->f_0 = - _S1526 * _S1525;
        }
        else
        {
            (&k_3)->c_3 = cross_0(_S1518, _S1524);
            (&k_3)->w_0 = _S1524;
            (&k_3)->f_0 = - dot_1(_S1518, _S1524);
        }
        FootprintRay_0 _S1527 = k_3;
        float3  _S1528 = _S1520 * make_float3 ((F32_rsqrt(((F32_max((dot_1(_S1520, _S1520)), (9.99999991097578965e-38f)))))));
        FootprintRay_0 k_4;
        if(surfel_1)
        {
            float _S1529 = _S1528.z;
            float _S1530 = _S1518.z;
            (&k_4)->c_3 = make_float3 (_S1518.x * _S1529 - _S1530 * _S1528.x, _S1518.y * _S1529 - _S1530 * _S1528.y, 0.0f);
            (&k_4)->w_0 = make_float3 (_S1529, 0.0f, 0.0f);
            (&k_4)->f_0 = - _S1530 * _S1529;
        }
        else
        {
            (&k_4)->c_3 = cross_0(_S1518, _S1528);
            (&k_4)->w_0 = _S1528;
            (&k_4)->f_0 = - dot_1(_S1518, _S1528);
        }
        FootprintRay_0 _S1531 = k_4;
        float3  _S1532 = _S1521 * make_float3 ((F32_rsqrt(((F32_max((dot_1(_S1521, _S1521)), (9.99999991097578965e-38f)))))));
        FootprintRay_0 k_5;
        if(surfel_1)
        {
            float _S1533 = _S1532.z;
            float _S1534 = _S1518.z;
            (&k_5)->c_3 = make_float3 (_S1518.x * _S1533 - _S1534 * _S1532.x, _S1518.y * _S1533 - _S1534 * _S1532.y, 0.0f);
            (&k_5)->w_0 = make_float3 (_S1533, 0.0f, 0.0f);
            (&k_5)->f_0 = - _S1534 * _S1533;
        }
        else
        {
            (&k_5)->c_3 = cross_0(_S1518, _S1532);
            (&k_5)->w_0 = _S1532;
            (&k_5)->f_0 = - dot_1(_S1518, _S1532);
        }
        FootprintRay_0 _S1535 = k_5;
        float3  _S1536 = _S1522 * make_float3 ((F32_rsqrt(((F32_max((dot_1(_S1522, _S1522)), (9.99999991097578965e-38f)))))));
        FootprintRay_0 k_6;
        if(surfel_1)
        {
            float _S1537 = _S1536.z;
            float _S1538 = _S1518.z;
            (&k_6)->c_3 = make_float3 (_S1518.x * _S1537 - _S1538 * _S1536.x, _S1518.y * _S1537 - _S1538 * _S1536.y, 0.0f);
            (&k_6)->w_0 = make_float3 (_S1537, 0.0f, 0.0f);
            (&k_6)->f_0 = - _S1538 * _S1537;
        }
        else
        {
            (&k_6)->c_3 = cross_0(_S1518, _S1536);
            (&k_6)->w_0 = _S1536;
            (&k_6)->f_0 = - dot_1(_S1518, _S1536);
        }
        FootprintRay_0 _S1539 = k_6;
        float3  _S1540 = _S1527.c_3;
        float3  _S1541 = _S1527.w_0;
        float3  _S1542 = _S1531.c_3;
        float3  _S1543 = _S1531.w_0;
        float _S1544 = dot_1(_S1542, _S1542) - _S1523 * dot_1(_S1543, _S1543);
        float3  _S1545 = _S1535.c_3;
        float3  _S1546 = _S1535.w_0;
        float _S1547 = dot_1(_S1545, _S1545) - _S1523 * dot_1(_S1546, _S1546);
        float3  _S1548 = _S1539.c_3;
        float3  _S1549 = _S1539.w_0;
        float _S1550 = dot_1(_S1548, _S1548) - _S1523 * dot_1(_S1549, _S1549);
        if((dot_1(_S1540, _S1540) - _S1523 * dot_1(_S1541, _S1541)) <= 0.0f)
        {
            _S1516 = (_S1527.f_0) > 0.0f;
        }
        else
        {
            _S1516 = false;
        }
        int _S1551 = int(_S1516);
        if(_S1544 <= 0.0f)
        {
            _S1516 = (_S1531.f_0) > 0.0f;
        }
        else
        {
            _S1516 = false;
        }
        int _S1552 = _S1551 + int(_S1516);
        if(_S1547 <= 0.0f)
        {
            _S1516 = (_S1535.f_0) > 0.0f;
        }
        else
        {
            _S1516 = false;
        }
        int _S1553 = _S1552 + int(_S1516);
        if(_S1550 <= 0.0f)
        {
            _S1516 = (_S1539.f_0) > 0.0f;
        }
        else
        {
            _S1516 = false;
        }
        int inside_1 = _S1553 + int(_S1516);
        if(inside_1 != int(0))
        {
            if(inside_1 == int(4))
            {
                _S1517 = int(2);
            }
            else
            {
                _S1517 = int(1);
            }
            break;
        }
        for(;;)
        {
            float3  dc_0 = _S1531.c_3 - _S1527.c_3;
            float3  dw_0 = _S1531.w_0 - _S1527.w_0;
            float lin_0 = dot_1(_S1527.c_3, dc_0) - _S1523 * dot_1(_S1527.w_0, dw_0);
            float quad_0 = dot_1(dc_0, dc_0) - _S1523 * dot_1(dw_0, dw_0);
            if(lin_0 < 0.0f)
            {
                _S1516 = (- lin_0) < quad_0;
            }
            else
            {
                _S1516 = false;
            }
            if(!_S1516)
            {
                _S1516 = false;
                break;
            }
            float s_12 = - lin_0 / quad_0;
            float3  c_4 = _S1527.c_3 + make_float3 (s_12) * dc_0;
            float3  w_1 = _S1527.w_0 + make_float3 (s_12) * dw_0;
            if((dot_1(c_4, c_4) - _S1523 * dot_1(w_1, w_1)) <= 0.0f)
            {
                _S1516 = (_S1527.f_0 + s_12 * (_S1531.f_0 - _S1527.f_0)) > 0.0f;
            }
            else
            {
                _S1516 = false;
            }
            break;
        }
        if(_S1516)
        {
            _S1516 = true;
        }
        else
        {
            for(;;)
            {
                float3  dc_1 = _S1535.c_3 - _S1531.c_3;
                float3  dw_1 = _S1535.w_0 - _S1531.w_0;
                float lin_1 = dot_1(_S1531.c_3, dc_1) - _S1523 * dot_1(_S1531.w_0, dw_1);
                float quad_1 = dot_1(dc_1, dc_1) - _S1523 * dot_1(dw_1, dw_1);
                if(lin_1 < 0.0f)
                {
                    _S1516 = (- lin_1) < quad_1;
                }
                else
                {
                    _S1516 = false;
                }
                if(!_S1516)
                {
                    _S1516 = false;
                    break;
                }
                float s_13 = - lin_1 / quad_1;
                float3  c_5 = _S1531.c_3 + make_float3 (s_13) * dc_1;
                float3  w_2 = _S1531.w_0 + make_float3 (s_13) * dw_1;
                if((dot_1(c_5, c_5) - _S1523 * dot_1(w_2, w_2)) <= 0.0f)
                {
                    _S1516 = (_S1531.f_0 + s_13 * (_S1535.f_0 - _S1531.f_0)) > 0.0f;
                }
                else
                {
                    _S1516 = false;
                }
                break;
            }
        }
        if(_S1516)
        {
            _S1516 = true;
        }
        else
        {
            for(;;)
            {
                float3  dc_2 = _S1539.c_3 - _S1535.c_3;
                float3  dw_2 = _S1539.w_0 - _S1535.w_0;
                float lin_2 = dot_1(_S1535.c_3, dc_2) - _S1523 * dot_1(_S1535.w_0, dw_2);
                float quad_2 = dot_1(dc_2, dc_2) - _S1523 * dot_1(dw_2, dw_2);
                if(lin_2 < 0.0f)
                {
                    _S1516 = (- lin_2) < quad_2;
                }
                else
                {
                    _S1516 = false;
                }
                if(!_S1516)
                {
                    _S1516 = false;
                    break;
                }
                float s_14 = - lin_2 / quad_2;
                float3  c_6 = _S1535.c_3 + make_float3 (s_14) * dc_2;
                float3  w_3 = _S1535.w_0 + make_float3 (s_14) * dw_2;
                if((dot_1(c_6, c_6) - _S1523 * dot_1(w_3, w_3)) <= 0.0f)
                {
                    _S1516 = (_S1535.f_0 + s_14 * (_S1539.f_0 - _S1535.f_0)) > 0.0f;
                }
                else
                {
                    _S1516 = false;
                }
                break;
            }
        }
        if(_S1516)
        {
            _S1516 = true;
        }
        else
        {
            for(;;)
            {
                float3  dc_3 = _S1527.c_3 - _S1539.c_3;
                float3  dw_3 = _S1527.w_0 - _S1539.w_0;
                float lin_3 = dot_1(_S1539.c_3, dc_3) - _S1523 * dot_1(_S1539.w_0, dw_3);
                float quad_3 = dot_1(dc_3, dc_3) - _S1523 * dot_1(dw_3, dw_3);
                if(lin_3 < 0.0f)
                {
                    _S1516 = (- lin_3) < quad_3;
                }
                else
                {
                    _S1516 = false;
                }
                if(!_S1516)
                {
                    _S1516 = false;
                    break;
                }
                float s_15 = - lin_3 / quad_3;
                float3  c_7 = _S1539.c_3 + make_float3 (s_15) * dc_3;
                float3  w_4 = _S1539.w_0 + make_float3 (s_15) * dw_3;
                if((dot_1(c_7, c_7) - _S1523 * dot_1(w_4, w_4)) <= 0.0f)
                {
                    _S1516 = (_S1539.f_0 + s_15 * (_S1527.f_0 - _S1539.f_0)) > 0.0f;
                }
                else
                {
                    _S1516 = false;
                }
                break;
            }
        }
        if(_S1516)
        {
            _S1517 = int(1);
            break;
        }
        if((dot_1(cross_0(_S1519, _S1520), _S1518)) <= 0.0f)
        {
            _S1516 = (dot_1(cross_0(_S1520, _S1521), _S1518)) <= 0.0f;
        }
        else
        {
            _S1516 = false;
        }
        if(_S1516)
        {
            _S1516 = (dot_1(cross_0(_S1521, _S1522), _S1518)) <= 0.0f;
        }
        else
        {
            _S1516 = false;
        }
        if(_S1516)
        {
            _S1516 = (dot_1(cross_0(_S1522, _S1519), _S1518)) <= 0.0f;
        }
        else
        {
            _S1516 = false;
        }
        _S1517 = int(_S1516);
        break;
    }
    return _S1517;
}

inline __device__ bool aabb_reaches_micro_tile(float4  aabb_0, float bx0_0, float by0_0, float size_0)
{
    bool _S1554;
    if((aabb_0.x) <= (bx0_0 + size_0 - 0.5f))
    {
        _S1554 = (aabb_0.z) >= (bx0_0 + 0.5f);
    }
    else
    {
        _S1554 = false;
    }
    if(_S1554)
    {
        _S1554 = (aabb_0.y) <= (by0_0 + size_0 - 0.5f);
    }
    else
    {
        _S1554 = false;
    }
    if(_S1554)
    {
        _S1554 = (aabb_0.w) >= (by0_0 + 0.5f);
    }
    else
    {
        _S1554 = false;
    }
    return _S1554;
}

inline __device__ float2  abs_0(float2  x_33)
{
    float2  result_15;
    int i_10 = int(0);
    for(;;)
    {
        if(i_10 < int(2))
        {
        }
        else
        {
            break;
        }
        *_slang_vector_get_element_ptr(&result_15, i_10) = (F32_abs((_slang_vector_get_element(x_33, i_10))));
        i_10 = i_10 + int(1);
    }
    return result_15;
}

inline __device__ bool slab_misses_box(float3  slab_0, float2  centre_1, float2  half_extent_0)
{
    float2  _S1555 = float2 {slab_0.x, slab_0.y};
    return (F32_abs((dot_0(_S1555, centre_1) - slab_0.z))) > (1.0f + dot_0(abs_0(_S1555), half_extent_0));
}

inline __device__ float view_radius_3dgs(float3  mean_12, float3  log_scale_1, float logit_opacity_0, float3  campos_0)
{
    float radius_0 = (F32_exp(((F32_max((log_scale_1.x), ((F32_max((log_scale_1.y), (log_scale_1.z))))))))) * (F32_sqrt((2.0f * (F32_log(((F32_max((255.0f / (1.0f + (F32_exp((- logit_opacity_0))))), (1.0f)))))))));
    float dist_0 = length_1(mean_12 - campos_0);
    return radius_0 / ((F32_max((dist_0), (radius_0))) + (F32_sqrt(((F32_max((dist_0 * dist_0 - radius_0 * radius_0), (0.0f)))))));
}

