#include "kernels/bilagrid/BilagridPpispUniformSampleFwd_kernel.cuh"
#include "kernels/bilagrid/BilagridPpispUniformSampleBwdV1_kernel.cuh"
#include "kernels/bilagrid/BilagridPpispUniformSampleBwdV2_kernel.cuh"  // templated, non-PATCHED
#include "kernels/bilagrid/BilagridTileBwd.cuh"

#define PATCHED
#include "kernels/bilagrid/BilagridPpispUniformSampleFwd_kernel.cuh"
#include "kernels/bilagrid/BilagridPpispUniformSampleBwdV1_kernel.cuh"

// Fused 16x16 tile-reduced PPISP backward: coalesced pixel reads, shared grid
// corner cache, and one atomic per (tile, cell) instead of per pixel.
template <bool NEEDS_IMAGE_GRAD, int kF = -1>
__global__ void bilagrid_ppisp_uniform_sample_backward_tile_kernel(
    BilagridReader bilagrid,
    PixelPtr rgb_in,
    const float* __restrict__ v_rgb_out,
    float* __restrict__ v_bilagrid,
    float* __restrict__ v_rgb_in,
    int L, int H, int W,
    int h, int w,
    const int* __restrict__ grid_indices
) {
    if constexpr (kF >= 0) rgb_in.f = (PixelFormat)kF;
    const int tid = (int)threadIdx.x;
    const int wi = (int)blockIdx.x * kBilagridTileBwd + (tid & (kBilagridTileBwd - 1));
    const int hi = (int)blockIdx.y * kBilagridTileBwd + (tid / kBilagridTileBwd);
    const int ni = (int)blockIdx.z;
    const bool inside = (wi < w && hi < h);

    int g_off = 0;
    float dr = 0.0f, dg = 0.0f, db = 0.0f;
    bool has_grad = false;
    if (inside) {
        g_off = ((ni * h + hi) * w + wi) * 3;
        dr = v_rgb_out[g_off + 0];
        dg = v_rgb_out[g_off + 1];
        db = v_rgb_out[g_off + 2];
        has_grad = (dr != 0.0f || dg != 0.0f || db != 0.0f);
        if (!has_grad && NEEDS_IMAGE_GRAD && v_rgb_in != nullptr && v_rgb_in != v_rgb_out) {
            v_rgb_in[g_off + 0] = 0.0f;
            v_rgb_in[g_off + 1] = 0.0f;
            v_rgb_in[g_off + 2] = 0.0f;
        }
    }
    if (!__syncthreads_or(has_grad)) return;

    const int g_id = grid_indices ? grid_indices[ni] : ni;
    const int64_t grid_base = (int64_t)g_id * L * H * W * 9;
    const int wx0 = (int)blockIdx.x * kBilagridTileBwd;
    const int wy0 = (int)blockIdx.y * kBilagridTileBwd;
    const int wx1 = min(wx0 + kBilagridTileBwd - 1, w - 1);
    const int wy1 = min(wy0 + kBilagridTileBwd - 1, h - 1);
    const int tx0 = max(min((int)floorf((float)wx0 / (float)(w - 1) * (float)(W - 1)), W - 1), 0);
    const int ty0 = max(min((int)floorf((float)wy0 / (float)(h - 1) * (float)(H - 1)), H - 1), 0);
    const int tx1 = min((int)floorf((float)wx1 / (float)(w - 1) * (float)(W - 1)) + 1, W - 1);
    const int ty1 = min((int)floorf((float)wy1 / (float)(h - 1) * (float)(H - 1)) + 1, H - 1);
    const int nx = min(tx1 - tx0 + 1, 3);
    const int ny = min(ty1 - ty0 + 1, 3);

    __shared__ float sh_grid[kBilagridTileBwdMaxL][3][3][9];
    const int n_cells = L * ny * nx;
    for (int idx = tid; idx < n_cells * 9; idx += kBilagridTileBwdThreads) {
        const int ci = idx % 9;
        int c = idx / 9;
        const int lx = c % nx; c /= nx;
        const int ly = c % ny;
        const int lz = c / ny;
        const int64_t g_idx = grid_base + (int64_t)(((lz * H + (ty0 + ly)) * W + (tx0 + lx)) * 9 + ci);
        sh_grid[lz][ly][lx][ci] = bilagrid[g_idx];
    }
    __syncthreads();

    int x0 = 0, x1 = 0, y0 = 0, y1 = 0, z0 = 0, z1 = 0;
    float fx = 0.0f, fy = 0.0f, fz = 0.0f;
    float grad_weight[9] = {0.f, 0.f, 0.f, 0.f, 0.f, 0.f, 0.f, 0.f, 0.f};

    if (has_grad) {
        const float sr = rgb_in[g_off + 0];
        const float sg = rgb_in[g_off + 1];
        const float sb = rgb_in[g_off + 2];

        const float x = (float)wi / (float)(w - 1) * (float)(W - 1);
        const float y = (float)hi / (float)(h - 1) * (float)(H - 1);
        const float gz_raw = kC2G_r * sr + kC2G_g * sg + kC2G_b * sb;
        const float gz = fminf(fmaxf(gz_raw, 0.0f), 1.0f);
        const bool gz_in_range = (gz_raw >= 0.0f && gz_raw <= 1.0f);
        const float z = gz * (float)(L - 1);

        x0 = (int)floorf(x); y0 = (int)floorf(y); z0 = (int)floorf(z);
        x1 = min(x0 + 1, W - 1);
        y1 = min(y0 + 1, H - 1);
        z1 = min(z0 + 1, L - 1);
        fx = x - (float)x0; fy = y - (float)y0; fz = z - (float)z0;

        const int lx0 = max(min(x0 - tx0, nx - 1), 0);
        const int lx1 = max(min(x1 - tx0, nx - 1), 0);
        const int ly0 = max(min(y0 - ty0, ny - 1), 0);
        const int ly1 = max(min(y1 - ty0, ny - 1), 0);
        const float omx = 1.0f - fx, omy = 1.0f - fy, omz = 1.0f - fz;

        float exposure_param = 0.0f;
        ColorPPISPParams color_params;
        float c0_ch[9], c1_ch[9];
        #pragma unroll
        for (int ci = 0; ci < 9; ci++) {
            const float c00 = sh_grid[z0][ly0][lx0][ci] * omx + sh_grid[z0][ly0][lx1][ci] * fx;
            const float c01 = sh_grid[z0][ly1][lx0][ci] * omx + sh_grid[z0][ly1][lx1][ci] * fx;
            const float c10 = sh_grid[z1][ly0][lx0][ci] * omx + sh_grid[z1][ly0][lx1][ci] * fx;
            const float c11 = sh_grid[z1][ly1][lx0][ci] * omx + sh_grid[z1][ly1][lx1][ci] * fx;
            const float c0 = c00 * omy + c01 * fy;
            const float c1 = c10 * omy + c11 * fy;
            c0_ch[ci] = c0;
            c1_ch[ci] = c1;
            const float val = c0 * omz + c1 * fz;
            (ci == 0 ? exposure_param :
                ci == 1 ? color_params.b.x :
                ci == 2 ? color_params.b.y :
                ci == 3 ? color_params.r.x :
                ci == 4 ? color_params.r.y :
                ci == 5 ? color_params.g.x :
                ci == 6 ? color_params.g.y :
                ci == 7 ? color_params.n.x :
                color_params.n.y) = val;
        }

        float3 rgb = {sr, sg, sb};
        float3 grad_rgb = {dr, dg, db};
        float grad_exposure_param = 0.0f;
        ColorPPISPParams grad_color_params = {{0.0f, 0.0f}, {0.0f, 0.0f}, {0.0f, 0.0f}, {0.0f, 0.0f}};
        float3 rgb_after_exp;
        apply_exposure(rgb, exposure_param, rgb_after_exp);
        apply_color_correction_ppisp_bwd(rgb_after_exp, &color_params, grad_rgb, grad_rgb, &grad_color_params);
        apply_exposure_bwd(rgb, exposure_param, grad_rgb, grad_rgb, grad_exposure_param);

        grad_weight[0] = grad_exposure_param;
        grad_weight[1] = grad_color_params.b.x; grad_weight[2] = grad_color_params.b.y;
        grad_weight[3] = grad_color_params.r.x; grad_weight[4] = grad_color_params.r.y;
        grad_weight[5] = grad_color_params.g.x; grad_weight[6] = grad_color_params.g.y;
        grad_weight[7] = grad_color_params.n.x; grad_weight[8] = grad_color_params.n.y;

        if constexpr (NEEDS_IMAGE_GRAD) {
            if (v_rgb_in != nullptr) {
                float gz_grad = 0.0f;
                if (gz_in_range) {
                    #pragma unroll
                    for (int ci = 0; ci < 9; ci++)
                        gz_grad += (c1_ch[ci] - c0_ch[ci]) * grad_weight[ci];
                    gz_grad *= (float)(L - 1);
                }
                grad_rgb.x += kC2G_r * gz_grad;
                grad_rgb.y += kC2G_g * gz_grad;
                grad_rgb.z += kC2G_b * gz_grad;
                v_rgb_in[g_off + 0] = isfinite(grad_rgb.x) ? grad_rgb.x : 0.0f;
                v_rgb_in[g_off + 1] = isfinite(grad_rgb.y) ? grad_rgb.y : 0.0f;
                v_rgb_in[g_off + 2] = isfinite(grad_rgb.z) ? grad_rgb.z : 0.0f;
            }
        }
    }

    bilagrid_tile_reduce<9>(has_grad, x0, x1, y0, y1, z0, z1, fx, fy, fz, grad_weight,
                            H, W, v_bilagrid + (size_t)ni * L * H * W * 9);
}


// 16x16 tiled PPISP forward with shared grid corner cache (same bounds as tile bwd).
template <int kFIn = -1, int kFOut = -1>
__global__ void bilagrid_ppisp_uniform_sample_forward_tile_kernel(
    BilagridReader bilagrid,
    PixelPtr rgb_in,
    PixelOut rgb_out,
    int L, int H, int W,
    int h, int w,
    const int* __restrict__ grid_indices
) {
    if constexpr (kFIn >= 0) rgb_in.f = (PixelFormat)kFIn;
    if constexpr (kFOut >= 0) rgb_out.f = (PixelFormat)kFOut;
    const int tid = (int)threadIdx.x;
    const int wi = (int)blockIdx.x * kBilagridTileBwd + (tid & (kBilagridTileBwd - 1));
    const int hi = (int)blockIdx.y * kBilagridTileBwd + (tid / kBilagridTileBwd);
    const int ni = (int)blockIdx.z;
    const int g_id = grid_indices ? grid_indices[ni] : ni;
    const int64_t grid_base = (int64_t)g_id * L * H * W * 9;

    const int wx0 = (int)blockIdx.x * kBilagridTileBwd;
    const int wy0 = (int)blockIdx.y * kBilagridTileBwd;
    const int wx1 = min(wx0 + kBilagridTileBwd - 1, w - 1);
    const int wy1 = min(wy0 + kBilagridTileBwd - 1, h - 1);
    const int tx0 = max(min((int)floorf((float)wx0 / (float)(w - 1) * (float)(W - 1)), W - 1), 0);
    const int ty0 = max(min((int)floorf((float)wy0 / (float)(h - 1) * (float)(H - 1)), H - 1), 0);
    const int tx1 = min((int)floorf((float)wx1 / (float)(w - 1) * (float)(W - 1)) + 1, W - 1);
    const int ty1 = min((int)floorf((float)wy1 / (float)(h - 1) * (float)(H - 1)) + 1, H - 1);
    const int nx = min(tx1 - tx0 + 1, 3);
    const int ny = min(ty1 - ty0 + 1, 3);

    __shared__ float sh_grid[kBilagridTileBwdMaxL][3][3][9];
    const int n_cells = L * ny * nx;
    for (int idx = tid; idx < n_cells * 9; idx += kBilagridTileBwdThreads) {
        const int ci = idx % 9;
        int c = idx / 9;
        const int lx = c % nx; c /= nx;
        const int ly = c % ny;
        const int lz = c / ny;
        sh_grid[lz][ly][lx][ci] =
            bilagrid[grid_base + (int64_t)(((lz * H + (ty0 + ly)) * W + (tx0 + lx)) * 9 + ci)];
    }
    __syncthreads();
    if (wi >= w || hi >= h) return;

    const int g_off = ((ni * h + hi) * w + wi) * 3;
    const float sr = rgb_in[g_off + 0];
    const float sg = rgb_in[g_off + 1];
    const float sb = rgb_in[g_off + 2];

    const float x = (float)wi / (float)(w - 1) * (float)(W - 1);
    const float y = (float)hi / (float)(h - 1) * (float)(H - 1);
    const float gz = fminf(fmaxf(kC2G_r * sr + kC2G_g * sg + kC2G_b * sb, 0.0f), 1.0f);
    const float z = gz * (float)(L - 1);

    const int x0 = (int)floorf(x), y0 = (int)floorf(y), z0 = (int)floorf(z);
    const int x1 = min(x0 + 1, W - 1), y1 = min(y0 + 1, H - 1), z1 = min(z0 + 1, L - 1);
    const float fx = x - (float)x0, fy = y - (float)y0, fz = z - (float)z0;
    const int lx0 = max(min(x0 - tx0, nx - 1), 0), lx1 = max(min(x1 - tx0, nx - 1), 0);
    const int ly0 = max(min(y0 - ty0, ny - 1), 0), ly1 = max(min(y1 - ty0, ny - 1), 0);
    const float omx = 1.0f - fx, omy = 1.0f - fy, omz = 1.0f - fz;

    float exposure_param = 0.0f;
    ColorPPISPParams color_params;
    #pragma unroll
    for (int ci = 0; ci < 9; ci++) {
        const float c00 = sh_grid[z0][ly0][lx0][ci] * omx + sh_grid[z0][ly0][lx1][ci] * fx;
        const float c01 = sh_grid[z0][ly1][lx0][ci] * omx + sh_grid[z0][ly1][lx1][ci] * fx;
        const float c10 = sh_grid[z1][ly0][lx0][ci] * omx + sh_grid[z1][ly0][lx1][ci] * fx;
        const float c11 = sh_grid[z1][ly1][lx0][ci] * omx + sh_grid[z1][ly1][lx1][ci] * fx;
        const float val = (c00 * omy + c01 * fy) * omz + (c10 * omy + c11 * fy) * fz;
        (ci == 0 ? exposure_param :
            ci == 1 ? color_params.b.x :
            ci == 2 ? color_params.b.y :
            ci == 3 ? color_params.r.x :
            ci == 4 ? color_params.r.y :
            ci == 5 ? color_params.g.x :
            ci == 6 ? color_params.g.y :
            ci == 7 ? color_params.n.x :
            color_params.n.y) = val;
    }

    float3 rgb = {sr, sg, sb};
    apply_exposure(rgb, exposure_param, rgb);
    apply_color_correction_ppisp(rgb, &color_params, rgb);
    rgb_out[g_off + 0] = isfinite(rgb.x) ? rgb.x : 0.5f;
    rgb_out[g_off + 1] = isfinite(rgb.y) ? rgb.y : 0.5f;
    rgb_out[g_off + 2] = isfinite(rgb.z) ? rgb.z : 0.5f;
}


void bilagrid_ppisp_uniform_sample_forward(
    BilagridReader bilagrid,
    PixelPtr rgb,
    PixelOut output,
    int N, int L, int H, int W,
    int h, int w,
    cudaStream_t stream,
    const int* grid_indices
) {
    if (bilagrid_tile_bwd_fits(L, H, W, h, w)) {
        dim3 grid((w + kBilagridTileBwd - 1) / kBilagridTileBwd,
                  (h + kBilagridTileBwd - 1) / kBilagridTileBwd, N);
        if (rgb.f == PixelFormat::F16 && output.f == PixelFormat::F16) {
            bilagrid_ppisp_uniform_sample_forward_tile_kernel<(int)PixelFormat::F16, (int)PixelFormat::F16>
                <<<grid, kBilagridTileBwdThreads, 0, stream>>>(
                    bilagrid, rgb, output, L, H, W, h, w, grid_indices);
        } else if (rgb.f == PixelFormat::F32 && output.f == PixelFormat::F32) {
            bilagrid_ppisp_uniform_sample_forward_tile_kernel<(int)PixelFormat::F32, (int)PixelFormat::F32>
                <<<grid, kBilagridTileBwdThreads, 0, stream>>>(
                    bilagrid, rgb, output, L, H, W, h, w, grid_indices);
        } else {
            bilagrid_ppisp_uniform_sample_forward_tile_kernel<-1, -1>
                <<<grid, kBilagridTileBwdThreads, 0, stream>>>(
                    bilagrid, rgb, output, L, H, W, h, w, grid_indices);
        }
        CHECK_DEVICE_ERROR(cudaGetLastError());
        return;
    }
    int total = N * h * w;
    int threads = 256;
    int blocks = (total + threads - 1) / threads;
    bilagrid_with_width(bilagrid, [&](auto wide) {
        bilagrid_ppisp_uniform_sample_forward_kernel<decltype(wide)::value><<<blocks, threads, 0, stream>>>(
            bilagrid, rgb, output,
            N, L, H, W, h, w,
            grid_indices
        );
    });
    CHECK_DEVICE_ERROR(cudaGetLastError());
}


void bilagrid_ppisp_patched_sample_forward(
    BilagridReader bilagrid,
    const float* rgb,
    const int* offsets,
    float* output,
    int N, int L, int H, int W,
    int m, int h, int w, int h0, int w0,
    cudaStream_t stream
) {
    int total = N * m * h * w;
    int threads = 256;
    int blocks = (total + threads - 1) / threads;
    bilagrid_ppisp_patched_sample_forward_kernel<<<blocks, threads, 0, stream>>>(
        bilagrid, rgb, output,
        N, L, H, W, m, h, w, h0, w0, offsets
    );
    CHECK_DEVICE_ERROR(cudaGetLastError());
    // cudaDeviceSynchronize();
}


void bilagrid_ppisp_uniform_sample_backward_v1(
    BilagridReader bilagrid,
    PixelPtr rgb,
    const float* v_output,
    float* v_bilagrid,
    float* v_rgb,
    int N, int L, int H, int W,
    int h, int w,
    const int target_tile_size,
    cudaStream_t stream,
    const int* grid_indices
) {
    if (bilagrid_tile_bwd_fits(L, H, W, h, w)) {
        dim3 grid = {(unsigned)((w + kBilagridTileBwd - 1) / kBilagridTileBwd),
                     (unsigned)((h + kBilagridTileBwd - 1) / kBilagridTileBwd), (unsigned)N};
        if (v_rgb != nullptr) {
            bilagrid_with_format(rgb.f, [&](auto fmt) {
                bilagrid_ppisp_uniform_sample_backward_tile_kernel<true, decltype(fmt)::value>
                    <<<grid, kBilagridTileBwdThreads, 0, stream>>>(
                        bilagrid, rgb, v_output, v_bilagrid, v_rgb,
                        L, H, W, h, w, grid_indices);
            });
        } else {
            bilagrid_with_format(rgb.f, [&](auto fmt) {
                bilagrid_ppisp_uniform_sample_backward_tile_kernel<false, decltype(fmt)::value>
                    <<<grid, kBilagridTileBwdThreads, 0, stream>>>(
                        bilagrid, rgb, v_output, v_bilagrid, v_rgb,
                        L, H, W, h, w, grid_indices);
            });
        }
        CHECK_DEVICE_ERROR(cudaGetLastError());
        return;
    }

    // v_bilagrid
    {
        dim3 block = { kBilagridBwdV1BlockX, kBilagridBwdV1BlockY, kBilagridBwdV1BlockZ };

        int mult_x = (2*w+W)/(block.x*W*target_tile_size);
        int mult_y = (2*h+H)/(block.y*H*target_tile_size);
        if (mult_x * mult_y < 4)
            mult_x = mult_y = 1;
        else {
            mult_x = max(mult_x, 1) * block.x;
            mult_y = max(mult_y, 1) * block.y;
        }

        dim3 bounds = {
            (W*mult_x +block.x-1)/block.x,
            (H*mult_y +block.y-1)/block.y,
            (N*L +block.z-1)/block.z
        };
        bilagrid_with_format_width(rgb.f, bilagrid, [&](auto fmt, auto wide) {
            bilagrid_ppisp_uniform_sample_backward_v1_kernel_bilagrid<decltype(fmt)::value, decltype(wide)::value><<<bounds, block, 0, stream>>>(
                bilagrid, rgb, v_output, v_bilagrid,
                N, L, H, W, h, w, mult_x, mult_y,
                grid_indices
            );
        });
        CHECK_DEVICE_ERROR(cudaGetLastError());
    }

    // v_coords and v_rgb
    {
        int total = N * h * w;
        int blocks = (total + kBilagridBwdV1RgbThreads - 1) / kBilagridBwdV1RgbThreads;
        bilagrid_with_format_width(rgb.f, bilagrid, [&](auto fmt, auto wide) {
            bilagrid_ppisp_uniform_sample_backward_v1_kernel_rgb<decltype(fmt)::value, decltype(wide)::value><<<blocks, kBilagridBwdV1RgbThreads, 0, stream>>>(
                bilagrid, rgb, v_output,
                v_rgb,
                N, L, H, W, h, w,
                grid_indices
            );
        });
        CHECK_DEVICE_ERROR(cudaGetLastError());
    }
}


void bilagrid_ppisp_patched_sample_backward_v1(
    BilagridReader bilagrid,
    const float* rgb,
    const int* offsets,
    const float* v_output,
    float* v_bilagrid,
    float* v_rgb,
    int N, int L, int H, int W,
    int m, int h, int w, int h0, int w0,
    const int target_tile_size,
    const int mi_batch_size,
    cudaStream_t stream
) {
    // v_bilagrid
    {
        dim3 block = { kBilagridBwdV1BlockX, kBilagridBwdV1BlockY, kBilagridBwdV1BlockZ };

        int mult_x = (2*w0+W)/(block.x*W*target_tile_size);
        int mult_y = (2*h0+H)/(block.y*H*target_tile_size);
        if (mult_x * mult_y < 4)
            mult_x = mult_y = 1;
        else {
            mult_x = max(mult_x, 1) * block.x;
            mult_y = max(mult_y, 1) * block.y;
        }

        // int W1 = min(W, (W*w + w0-1)/w0 + 3);
        // int H1 = min(H, (H*h + h0-1)/h0 + 3);
        int W1 = W, H1 = H;

        int num_m_batches = (m+mi_batch_size-1) / mi_batch_size;

        dim3 bounds = {
            (W1*mult_x +block.x-1)/block.x,
            (H1*mult_y +block.y-1)/block.y,
            (N*num_m_batches*L +block.z-1)/block.z
        };
        bilagrid_ppisp_patched_sample_backward_v1_kernel_bilagrid<<<bounds, block, 0, stream>>>(
            bilagrid, rgb, v_output, v_bilagrid,
            N, L, H, W, m, h, w, h0, w0, offsets, mult_x, mult_y, num_m_batches
        );
        CHECK_DEVICE_ERROR(cudaGetLastError());
    }

    // v_rgb
    {
        int total = N * m * h * w;
        int blocks = (total + kBilagridBwdV1RgbThreads - 1) / kBilagridBwdV1RgbThreads;
        bilagrid_ppisp_patched_sample_backward_v1_kernel_rgb<<<blocks, kBilagridBwdV1RgbThreads, 0, stream>>>(
            bilagrid, rgb, v_output, v_rgb,
            N, L, H, W, m, h, w, h0, w0, offsets
        );
        CHECK_DEVICE_ERROR(cudaGetLastError());
    }
}


void bilagrid_ppisp_uniform_sample_backward_v2(
    BilagridReader bilagrid,
    PixelPtr rgb,
    const float* v_output,
    float* v_bilagrid,
    float* v_rgb,
    int N, int L, int H, int W,
    int h, int w,
    cudaStream_t stream,
    const int* grid_indices
) {
    int total = N * h * w;
    int threads = kBilagridBwdV1RgbThreads;
    int blocks = (total + threads - 1) / threads;
    if (v_rgb != nullptr) {
        bilagrid_with_format_width(rgb.f, bilagrid, [&](auto fmt, auto wide) {
            bilagrid_ppisp_uniform_sample_backward_v2_kernel<true, decltype(fmt)::value, decltype(wide)::value>
                <<<blocks, threads, 0, stream>>>(
                    bilagrid, rgb, v_output, v_bilagrid, v_rgb,
                    N, L, H, W, h, w, grid_indices);
        });
    } else {
        bilagrid_with_format_width(rgb.f, bilagrid, [&](auto fmt, auto wide) {
            bilagrid_ppisp_uniform_sample_backward_v2_kernel<false, decltype(fmt)::value, decltype(wide)::value>
                <<<blocks, threads, 0, stream>>>(
                    bilagrid, rgb, v_output, v_bilagrid, v_rgb,
                    N, L, H, W, h, w, grid_indices);
        });
    }
    CHECK_DEVICE_ERROR(cudaGetLastError());
}
