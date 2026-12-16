#include "nn/core/Parallel.h"
#include "nn/io/Image.h"
#include "nn/io/Resize.h"
#include "nn/core/Error.h"

#include <algorithm>
#include <cmath>

namespace nn {
namespace {

// One output coordinate's taps: PIL's precompute_coeffs for the bilinear
// filter, normalized so the weights sum to one.
struct Taps {
    std::vector<int>   first, count;
    std::vector<float> w;   // count.max() per output
    int                stride = 0;
};

Taps taps(int in, int out) {
    Taps t;
    const double scale = (double)in / out;
    const double support = std::max(scale, 1.0);   // bilinear's radius is 1
    t.stride = (int)std::ceil(support) * 2 + 1;
    t.first.resize((size_t)out);
    t.count.resize((size_t)out);
    t.w.assign((size_t)out * t.stride, 0.0f);
    const double ss = 1.0 / std::max(scale, 1.0);
    for (int o = 0; o < out; ++o) {
        const double center = (o + 0.5) * scale;
        const int x0 = std::max(0, (int)(center - support + 0.5));
        const int x1 = std::min(in, (int)(center + support + 0.5));
        double sum = 0.0;
        for (int x = x0; x < x1; ++x) {
            const double d = std::fabs((x - center + 0.5) * ss);
            const double v = d < 1.0 ? 1.0 - d : 0.0;
            t.w[(size_t)o * t.stride + (x - x0)] = (float)v;
            sum += v;
        }
        if (sum > 0)
            for (int x = x0; x < x1; ++x) t.w[(size_t)o * t.stride + (x - x0)] /= (float)sum;
        t.first[(size_t)o] = x0;
        t.count[(size_t)o] = x1 - x0;
    }
    return t;
}

// Cubic support widens when shrinking, as in PIL and torch antialiasing.
float pil_cubic(float t) {
    const float a = -0.5f;
    t = std::fabs(t);
    if (t <= 1.0f) return ((a + 2.0f) * t - (a + 3.0f)) * t * t + 1.0f;
    if (t < 2.0f) return ((a * t - 5.0f * a) * t + 8.0f * a) * t - 4.0f * a;
    return 0.0f;
}

struct CubicTaps {
    std::vector<int>   lo, hi, off;
    std::vector<float> w, inv_sum;
};

CubicTaps cubic_taps(int64_t n_in, int64_t n_out, BicubicWeights weights) {
    const bool fp32 = weights == BicubicWeights::Float32;
    const double scale = fp32 ? (double)((float)n_in / (float)n_out) : (double)n_in / (double)n_out;
    const double filter_scale = std::max(scale, 1.0);
    const double support = 2.0 * filter_scale;
    const double inv = fp32 ? (double)(float)(1.0 / filter_scale) : 1.0 / filter_scale;
    CubicTaps t;
    t.lo.resize((size_t)n_out);
    t.hi.resize((size_t)n_out);
    t.off.resize((size_t)n_out);
    t.inv_sum.resize((size_t)n_out, 1.0f);
    for (int64_t o = 0; o < n_out; ++o) {
        const double position = ((double)o + 0.5) * scale;
        const double centre = fp32 ? (double)(float)position : position;
        const int64_t lo = std::max<int64_t>((int64_t)(centre - support + 0.5), 0);
        const int64_t hi = std::min<int64_t>((int64_t)(centre + support + 0.5), n_in);
        const int64_t count = std::max<int64_t>(hi - lo, 1);
        t.lo[(size_t)o] = (int)lo;
        t.hi[(size_t)o] = (int)hi;
        t.off[(size_t)o] = (int)t.w.size();
        t.w.resize(t.w.size() + (size_t)count, 0.0f);
        float wsum = 0.0f;
        for (int64_t i = lo; i < hi; ++i) {
            const double distance = fp32 ? (double)((float)i - (float)centre) + 0.5 : ((double)i + 0.5) - centre;
            const float w = pil_cubic((float)(distance * inv));
            t.w[(size_t)(t.off[(size_t)o] + (i - lo))] = w;
            wsum += w;
        }
        if (wsum == 0.0f) wsum = 1.0f;
        if (fp32) {
            for (int64_t i = lo; i < hi; ++i) t.w[(size_t)(t.off[(size_t)o] + (i - lo))] /= wsum;
        } else {
            t.inv_sum[(size_t)o] = wsum;
        }
    }
    return t;
}

// Row-major horizontal pass: parallel over rows with contiguous reads and writes.
void resample_horizontal(const float* src, float* dst, int height, int in_w, int out_w,
                         BicubicWeights weights) {
    const bool fp32 = weights == BicubicWeights::Float32;
    const CubicTaps t = cubic_taps(in_w, out_w, weights);
    parallel_for(height, [&](int64_t y0, int64_t y1) {
        for (int64_t y = y0; y < y1; ++y) {
            const float* srow = src + y * in_w * 3;
            float* drow = dst + y * out_w * 3;
            for (int x = 0; x < out_w; ++x) {
                const int lo = t.lo[(size_t)x], hi = t.hi[(size_t)x];
                const float* wp = &t.w[(size_t)t.off[(size_t)x]];
                float r = 0.0f, g = 0.0f, b = 0.0f;
                for (int i = lo; i < hi; ++i) {
                    const float w = wp[i - lo];
                    const float* sp = srow + (size_t)i * 3;
                    r += w * sp[0];
                    g += w * sp[1];
                    b += w * sp[2];
                }
                float* dp = drow + (size_t)x * 3;
                if (fp32) {
                    dp[0] = r; dp[1] = g; dp[2] = b;
                } else {
                    const float wsum = t.inv_sum[(size_t)x];
                    dp[0] = r / wsum; dp[1] = g / wsum; dp[2] = b / wsum;
                }
            }
        }
    }, 8);
}

// Row-major vertical pass: parallel over output rows with contiguous column access.
void resample_vertical(const float* src, float* dst, int width, int in_h, int out_h,
                       BicubicWeights weights) {
    const bool fp32 = weights == BicubicWeights::Float32;
    const CubicTaps t = cubic_taps(in_h, out_h, weights);
    const int64_t row_elems = (int64_t)width * 3;
    parallel_for(out_h, [&](int64_t y0, int64_t y1) {
        for (int64_t y = y0; y < y1; ++y) {
            const int lo = t.lo[(size_t)y], hi = t.hi[(size_t)y];
            const float* wp = &t.w[(size_t)t.off[(size_t)y]];
            float* drow = dst + y * row_elems;
            const float wsum = t.inv_sum[(size_t)y];
            for (int64_t j = 0; j < row_elems; ++j) {
                float acc = 0.0f;
                for (int i = lo; i < hi; ++i) acc += wp[i - lo] * src[(int64_t)i * row_elems + j];
                drow[j] = fp32 ? acc : acc / wsum;
            }
        }
    }, 8);
}

}  // namespace

Image resize_image(const Image& src, int width, int height) {
    if (src.empty() || (src.width == width && src.height == height)) return src;
    const int C = src.channels;
    const Taps tx = taps(src.width, width), ty = taps(src.height, height);

    // Horizontal pass into float rows, then vertical.
    std::vector<float> mid((size_t)src.height * width * C);
    parallel_for(src.height, [&](int64_t lo, int64_t hi) {
        for (int64_t y = lo; y < hi; ++y) {
            const uint8_t* row = src.data.data() + (size_t)y * src.width * C;
            float* dst = mid.data() + (size_t)y * width * C;
            for (int x = 0; x < width; ++x) {
                const float* w = &tx.w[(size_t)x * tx.stride];
                for (int c = 0; c < C; ++c) {
                    float acc = 0.0f;
                    for (int k = 0; k < tx.count[(size_t)x]; ++k)
                        acc += w[k] * row[(size_t)(tx.first[(size_t)x] + k) * C + c];
                    dst[(size_t)x * C + c] = acc;
                }
            }
        }
    }, 8);

    Image out;
    out.width = width;
    out.height = height;
    out.channels = C;
    out.data.resize((size_t)width * height * C);
    parallel_for(height, [&](int64_t lo, int64_t hi) {
        for (int64_t y = lo; y < hi; ++y) {
            const float* w = &ty.w[(size_t)y * ty.stride];
            uint8_t* dst = out.data.data() + (size_t)y * width * C;
            for (int i = 0; i < width * C; ++i) {
                float acc = 0.0f;
                for (int k = 0; k < ty.count[(size_t)y]; ++k)
                    acc += w[k] * mid[(size_t)(ty.first[(size_t)y] + k) * width * C + i];
                dst[i] = (uint8_t)std::min(255.0f, std::max(0.0f, std::round(acc)));
            }
        }
    }, 8);
    return out;
}

std::vector<float> resize_rgb_bilinear(const float* rgb, int width, int height,
                                       int output_width, int output_height) {
    NN_CHECK(rgb && width > 0 && height > 0 && output_width > 0 && output_height > 0,
             "bilinear resize expects nonempty input and positive dimensions");
    std::vector<float> a(rgb, rgb + (size_t)height * width * 3);
    if (output_width != width) {
        const Taps t = taps(width, output_width);
        std::vector<float> b((size_t)height * output_width * 3);
        parallel_for(height, [&](int64_t lo, int64_t hi) {
            for (int64_t y = lo; y < hi; ++y) {
                const float* row = a.data() + (size_t)y * width * 3;
                float* dst = b.data() + (size_t)y * output_width * 3;
                for (int x = 0; x < output_width; ++x) {
                    const float* w = &t.w[(size_t)x * t.stride];
                    for (int c = 0; c < 3; ++c) {
                        float acc = 0.0f;
                        for (int k = 0; k < t.count[(size_t)x]; ++k)
                            acc += w[k] * row[(size_t)(t.first[(size_t)x] + k) * 3 + c];
                        dst[(size_t)x * 3 + c] = acc;
                    }
                }
            }
        }, 8);
        a.swap(b);
    }
    if (output_height != height) {
        const Taps t = taps(height, output_height);
        const size_t row = (size_t)output_width * 3;
        std::vector<float> b((size_t)output_height * row);
        parallel_for(output_height, [&](int64_t lo, int64_t hi) {
            for (int64_t y = lo; y < hi; ++y) {
                const float* w = &t.w[(size_t)y * t.stride];
                float* dst = b.data() + (size_t)y * row;
                for (size_t i = 0; i < row; ++i) {
                    float acc = 0.0f;
                    for (int k = 0; k < t.count[(size_t)y]; ++k)
                        acc += w[k] * a[(size_t)(t.first[(size_t)y] + k) * row + i];
                    dst[i] = acc;
                }
            }
        }, 8);
        a.swap(b);
    }
    return a;
}

std::vector<float> resize_rgb_bicubic(const float* rgb, int width, int height,
                                       int output_width, int output_height, BicubicWeights weights) {
    NN_CHECK(rgb && width > 0 && height > 0 && output_width > 0 && output_height > 0,
             "bicubic resize expects nonempty input and positive dimensions");
    if (output_width == width && output_height == height)
        return std::vector<float>(rgb, rgb + (size_t)height * width * 3);
    std::vector<float> mid;
    const float* cur = rgb;
    if (output_width != width) {
        mid.resize((size_t)height * output_width * 3);
        resample_horizontal(rgb, mid.data(), height, width, output_width, weights);
        cur = mid.data();
    }
    if (output_height == height) return mid;
    std::vector<float> out((size_t)output_height * output_width * 3);
    resample_vertical(cur, out.data(), output_width, height, output_height, weights);
    return out;
}

}  // namespace nn
