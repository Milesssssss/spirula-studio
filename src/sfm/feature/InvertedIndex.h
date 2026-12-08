// O(N) hierarchical k-means + 128-bit orthogonal SimHash coarse pair shortlist.
// Self-calibrating per dataset (no external vocabulary files), thread-count
// deterministic, and dtype/dim agnostic across SIFT, ALIKED, and 256-D descriptors.
#pragma once

#include <algorithm>
#include <atomic>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <exception>
#include <random>
#include <thread>
#include <utility>
#include <vector>

#if defined(_MSC_VER)
#include <intrin.h>
#endif

#include "core/HardwareThreads.h"
#include "sfm/core/Cancel.h"
#include "sfm/core/Features.h"

namespace sfm {
namespace detail {

inline uint32_t popcount64(uint64_t x) {
#if defined(_MSC_VER)
    return (uint32_t)__popcnt64(x);
#else
    return (uint32_t)__builtin_popcountll(x);
#endif
}

struct Sig128 {
    uint64_t lo = 0;
    uint64_t hi = 0;
};

inline float dotF32(const float* a, const float* b, uint32_t dim) {
    float s0 = 0.0f, s1 = 0.0f, s2 = 0.0f, s3 = 0.0f;
    uint32_t d = 0;
    for (; d + 4u <= dim; d += 4u) {
        s0 += a[d] * b[d];
        s1 += a[d + 1] * b[d + 1];
        s2 += a[d + 2] * b[d + 2];
        s3 += a[d + 3] * b[d + 3];
    }
    float s = (s0 + s1) + (s2 + s3);
    for (; d < dim; ++d) s += a[d] * b[d];
    return s;
}

inline void dot4F32(const float* u, const float* w0, const float* w1, const float* w2,
                    const float* w3, uint32_t dim, float& r0, float& r1, float& r2, float& r3) {
    float a0 = 0.0f, a1 = 0.0f, a2 = 0.0f, a3 = 0.0f;
    for (uint32_t d = 0; d < dim; ++d) {
        const float x = u[d];
        a0 += x * w0[d];
        a1 += x * w1[d];
        a2 += x * w2[d];
        a3 += x * w3[d];
    }
    r0 = a0; r1 = a1; r2 = a2; r3 = a3;
}

template <typename Job>
inline void runComputeJobs(size_t count, int num_threads, const Job& job) {
    cancel::check();
    if (!count) return;
    const size_t req = num_threads > 0 ? (size_t)num_threads : (size_t)spirula::hardware_threads();
    const size_t workers = std::min(count, std::max<size_t>(1, req));
    if (workers == 1) {
        for (size_t i = 0; i < count; ++i) {
            cancel::check();
            job(i);
        }
        cancel::check();
        return;
    }
    std::vector<std::exception_ptr> errors(workers);
    std::atomic<size_t> next{0};
    auto work = [&](size_t wid) noexcept {
        for (size_t i = next.fetch_add(1, std::memory_order_relaxed); i < count;
             i = next.fetch_add(1, std::memory_order_relaxed)) {
            try {
                cancel::check();
                job(i);
            } catch (...) {
                errors[wid] = std::current_exception();
                break;
            }
        }
    };
    std::vector<std::thread> pool;
    pool.reserve(workers - 1);
    for (size_t t = 0; t < workers - 1; ++t) pool.emplace_back(work, t);
    work(workers - 1);
    for (std::thread& t : pool) t.join();
    for (const auto& ep : errors)
        if (ep) std::rethrow_exception(ep);
    cancel::check();
}

inline void loadUnitDesc(const FeatureSet& f, uint32_t k, float* out) {
    const uint32_t dim = f.dim;
    float sq = 0.0f;
    if (f.dtype == DType::U8) {
        const uint8_t* src = f.descData() + (size_t)k * dim;
        for (uint32_t d = 0; d < dim; ++d) {
            const float v = (float)src[d];
            out[d] = v;
            sq += v * v;
        }
    } else {
        const float* src = reinterpret_cast<const float*>(f.descData()) + (size_t)k * dim;
        for (uint32_t d = 0; d < dim; ++d) {
            const float v = src[d];
            out[d] = v;
            sq += v * v;
        }
    }
    if (sq > 1e-12f) {
        const float inv = 1.0f / std::sqrt(sq);
        for (uint32_t d = 0; d < dim; ++d) out[d] *= inv;
    } else {
        std::memset(out, 0, (size_t)dim * sizeof(float));
    }
}

inline void centerAndNormalize(float* v, const float* mean, uint32_t dim) {
    float sq = 0.0f;
    for (uint32_t d = 0; d < dim; ++d) {
        v[d] -= mean[d];
        sq += v[d] * v[d];
    }
    if (sq > 1e-12f) {
        const float inv = 1.0f / std::sqrt(sq);
        for (uint32_t d = 0; d < dim; ++d) v[d] *= inv;
    }
}

// In-place unnormalized Walsh-Hadamard transform (len must be a power of 2).
inline void fwhtInplace(float* x, uint32_t len) {
    for (uint32_t h = 1u; h < len; h <<= 1u) {
        for (uint32_t i = 0; i < len; i += (h << 1u)) {
            for (uint32_t j = 0; j < h; ++j) {
                const float u = x[i + j];
                const float v = x[i + j + h];
                x[i + j] = u + v;
                x[i + j + h] = u - v;
            }
        }
    }
}

// 128-bit orthogonal SimHash projector: O(D log D) randomized Hadamard when D is
// power-of-2 >= 128, else block-orthonormalized Gaussian hyperplanes.
struct SimHash128 {
    uint32_t dim = 0;
    bool use_hadamard = false;
    std::vector<float> signs[3];
    std::vector<float> P;

    explicit SimHash128(uint32_t d) : dim(d) {
        use_hadamard = (d >= 128u) && ((d & (d - 1u)) == 0u);
        std::mt19937 rng(0x243f6a88u);
        if (use_hadamard) {
            for (int r = 0; r < 3; ++r) {
                signs[r].resize(d);
                for (uint32_t i = 0; i < d; ++i)
                    signs[r][i] = (rng() & 1u) ? 1.0f : -1.0f;
            }
            return;
        }
        P.assign((size_t)128 * d, 0.0f);
        auto nextU = [&]() -> double {
            return ((double)(rng() & 0xffffffu) + 0.5) / 16777216.0;
        };
        for (uint32_t r = 0; r < 128u; ++r) {
            float* row = P.data() + (size_t)r * d;
            for (uint32_t i = 0; i < d; i += 2u) {
                const double u1 = nextU(), u2 = nextU();
                const double mag = std::sqrt(-2.0 * std::log(u1));
                const double ang = 6.28318530717958647692 * u2;
                row[i] = (float)(mag * std::cos(ang));
                if (i + 1 < d) row[i + 1] = (float)(mag * std::sin(ang));
            }
        }
        const uint32_t blk = std::min(128u, d);
        for (uint32_t b0 = 0; b0 < 128u; b0 += blk) {
            const uint32_t b1 = std::min(128u, b0 + blk);
            for (uint32_t r = b0; r < b1; ++r) {
                float* row = P.data() + (size_t)r * d;
                for (uint32_t prev = b0; prev < r; ++prev) {
                    const float* p = P.data() + (size_t)prev * d;
                    const float dot = dotF32(row, p, d);
                    for (uint32_t i = 0; i < d; ++i) row[i] -= dot * p[i];
                }
                const float n2 = dotF32(row, row, d);
                if (n2 > 1e-12f) {
                    const float inv = 1.0f / std::sqrt(n2);
                    for (uint32_t i = 0; i < d; ++i) row[i] *= inv;
                }
            }
        }
    }

    Sig128 encode(const float* u, float* scratch) const {
        Sig128 s{};
        if (use_hadamard) {
            for (uint32_t i = 0; i < dim; ++i) scratch[i] = u[i] * signs[0][i];
            fwhtInplace(scratch, dim);
            for (uint32_t i = 0; i < dim; ++i) scratch[i] *= signs[1][i];
            fwhtInplace(scratch, dim);
            for (uint32_t i = 0; i < dim; ++i) scratch[i] *= signs[2][i];
            fwhtInplace(scratch, dim);
            for (uint32_t b = 0; b < 64u; ++b) {
                if (scratch[b] >= 0.0f) s.lo |= 1ull << b;
                if (scratch[b + 64u] >= 0.0f) s.hi |= 1ull << b;
            }
            return s;
        }
        for (uint32_t b = 0; b < 64u; b += 4u) {
            float d0, d1, d2, d3;
            dot4F32(u, P.data() + (size_t)b * dim, P.data() + (size_t)(b + 1) * dim,
                    P.data() + (size_t)(b + 2) * dim, P.data() + (size_t)(b + 3) * dim,
                    dim, d0, d1, d2, d3);
            if (d0 >= 0.0f) s.lo |= 1ull << b;
            if (d1 >= 0.0f) s.lo |= 1ull << (b + 1u);
            if (d2 >= 0.0f) s.lo |= 1ull << (b + 2u);
            if (d3 >= 0.0f) s.lo |= 1ull << (b + 3u);
        }
        for (uint32_t b = 0; b < 64u; b += 4u) {
            const uint32_t r = 64u + b;
            float d0, d1, d2, d3;
            dot4F32(u, P.data() + (size_t)r * dim, P.data() + (size_t)(r + 1) * dim,
                    P.data() + (size_t)(r + 2) * dim, P.data() + (size_t)(r + 3) * dim,
                    dim, d0, d1, d2, d3);
            if (d0 >= 0.0f) s.hi |= 1ull << b;
            if (d1 >= 0.0f) s.hi |= 1ull << (b + 1u);
            if (d2 >= 0.0f) s.hi |= 1ull << (b + 2u);
            if (d3 >= 0.0f) s.hi |= 1ull << (b + 3u);
        }
        return s;
    }
};

// Deterministic spherical k-means on unit vectors indexed by `ids[0..m-1]`.
inline void sphericalKMeans(const float* vecs, const uint32_t* ids, uint32_t m, uint32_t dim,
                            uint32_t K, int iters, uint32_t seed, int num_threads,
                            std::vector<float>& centroids, std::vector<uint32_t>& assign) {
    centroids.assign((size_t)K * dim, 0.0f);
    assign.assign(m, 0u);
    if (m == 0 || K == 0) return;

    const uint32_t actual_k = std::min(K, m);
    std::mt19937 rng(seed);
    const uint32_t seed_m = std::min(m, 4096u);
    std::vector<uint32_t> seed_ids(seed_m);
    for (uint32_t s = 0; s < seed_m; ++s) seed_ids[s] = ids[(uint64_t)s * m / seed_m];
    const uint32_t first = rng() % seed_m;
    std::memcpy(centroids.data(), vecs + (size_t)seed_ids[first] * dim, (size_t)dim * sizeof(float));

    std::vector<float> min_d2(seed_m, 4.0f);
    for (uint32_t c = 1; c < actual_k; ++c) {
        const float* prev = centroids.data() + (size_t)(c - 1) * dim;
        double sum_d2 = 0.0;
        for (uint32_t s = 0; s < seed_m; ++s) {
            const float dot = dotF32(vecs + (size_t)seed_ids[s] * dim, prev, dim);
            const float d2 = std::max(0.0f, 2.0f - 2.0f * dot);
            if (d2 < min_d2[s]) min_d2[s] = d2;
            sum_d2 += (double)min_d2[s];
        }
        uint32_t pick = c % seed_m;
        if (sum_d2 > 1e-12) {
            const double target = ((double)(rng() & 0xffffffu) / 16777216.0) * sum_d2;
            double acc = 0.0;
            for (uint32_t s = 0; s < seed_m; ++s) {
                acc += (double)min_d2[s];
                if (acc >= target) { pick = s; break; }
            }
        }
        std::memcpy(centroids.data() + (size_t)c * dim,
                    vecs + (size_t)seed_ids[pick] * dim, (size_t)dim * sizeof(float));
    }

    std::vector<double> sums((size_t)actual_k * dim);
    std::vector<uint32_t> counts(actual_k);
    constexpr uint32_t kChunk = 512u;
    const size_t n_chunks = (m + kChunk - 1u) / kChunk;

    for (int it = 0; it < iters; ++it) {
        auto assignChunk = [&](size_t ch) {
            const uint32_t s0 = (uint32_t)(ch * kChunk);
            const uint32_t s1 = std::min(m, s0 + kChunk);
            for (uint32_t i = s0; i < s1; ++i) {
                const float* v = vecs + (size_t)ids[i] * dim;
                float best_d = -1e30f;
                uint32_t best_c = 0;
                uint32_t c = 0;
                for (; c + 4u <= actual_k; c += 4u) {
                    float d0, d1, d2, d3;
                    dot4F32(v, centroids.data() + (size_t)c * dim,
                            centroids.data() + (size_t)(c + 1) * dim,
                            centroids.data() + (size_t)(c + 2) * dim,
                            centroids.data() + (size_t)(c + 3) * dim, dim, d0, d1, d2, d3);
                    if (d0 > best_d) { best_d = d0; best_c = c; }
                    if (d1 > best_d) { best_d = d1; best_c = c + 1; }
                    if (d2 > best_d) { best_d = d2; best_c = c + 2; }
                    if (d3 > best_d) { best_d = d3; best_c = c + 3; }
                }
                for (; c < actual_k; ++c) {
                    const float d = dotF32(v, centroids.data() + (size_t)c * dim, dim);
                    if (d > best_d) { best_d = d; best_c = c; }
                }
                assign[i] = best_c;
            }
        };
        if (num_threads != 1 && n_chunks > 1)
            runComputeJobs(n_chunks, num_threads, assignChunk);
        else
            for (size_t ch = 0; ch < n_chunks; ++ch) assignChunk(ch);

        // Deterministic serial reduction preserves bit-parity across thread counts.
        std::fill(sums.begin(), sums.end(), 0.0);
        std::fill(counts.begin(), counts.end(), 0u);
        for (uint32_t i = 0; i < m; ++i) {
            const uint32_t c = assign[i];
            counts[c]++;
            const float* v = vecs + (size_t)ids[i] * dim;
            double* dst = sums.data() + (size_t)c * dim;
            for (uint32_t d = 0; d < dim; ++d) dst[d] += (double)v[d];
        }
        for (uint32_t c = 0; c < actual_k; ++c) {
            if (counts[c] == 0) continue;
            double sq = 0.0;
            const double* src = sums.data() + (size_t)c * dim;
            for (uint32_t d = 0; d < dim; ++d) sq += src[d] * src[d];
            if (sq > 1e-24) {
                const double inv = 1.0 / std::sqrt(sq);
                float* dst = centroids.data() + (size_t)c * dim;
                for (uint32_t d = 0; d < dim; ++d) dst[d] = (float)(src[d] * inv);
            }
        }
    }
}

inline std::vector<std::pair<uint32_t, uint32_t>> invertedIndexShortlist(
    const std::vector<FeatureSet>& subsets, uint32_t max_descs, uint32_t coarse_neighbors,
    int num_threads) {
    const uint32_t n = (uint32_t)subsets.size();
    if (n < 2 || coarse_neighbors == 0) return {};

    uint32_t dim = 0;
    DType dtype = DType::U8;
    bool have_proto = false;
    std::vector<uint32_t> img_off(n + 1, 0u);
    for (uint32_t i = 0; i < n; ++i) {
        const uint32_t c = std::min(subsets[i].count(), max_descs);
        if (c > 0 && !have_proto) {
            dim = subsets[i].dim;
            dtype = subsets[i].dtype;
            have_proto = true;
        }
        const uint32_t valid =
            (have_proto && subsets[i].dim == dim && subsets[i].dtype == dtype) ? c : 0u;
        img_off[i + 1] = img_off[i] + valid;
    }
    const uint32_t total_descs = img_off[n];
    if (total_descs < 64u || dim == 0) return {};

    // Step 1: Deterministic uniform sample + dataset centering mean.
    const uint32_t S = std::min(total_descs, 24576u);
    std::vector<float> sample((size_t)S * dim);
    std::vector<double> mean_acc(dim, 0.0);
    uint32_t cur_img = 0;
    for (uint32_t s = 0; s < S; ++s) {
        const uint32_t g = (uint32_t)((uint64_t)s * total_descs / S);
        while (cur_img + 1 < n && img_off[cur_img + 1] <= g) cur_img++;
        const uint32_t k = g - img_off[cur_img];
        float* dst = sample.data() + (size_t)s * dim;
        loadUnitDesc(subsets[cur_img], k, dst);
        for (uint32_t d = 0; d < dim; ++d) mean_acc[d] += (double)dst[d];
    }
    std::vector<float> mu_global(dim);
    for (uint32_t d = 0; d < dim; ++d) mu_global[d] = (float)(mean_acc[d] / (double)S);
    double var_sum = 0.0;
    for (uint32_t s = 0; s < S; ++s) {
        const float* v = sample.data() + (size_t)s * dim;
        for (uint32_t d = 0; d < dim; ++d) {
            const double diff = (double)v[d] - (double)mu_global[d];
            var_sum += diff * diff;
        }
    }
    if (var_sum / (double)S < 1e-6) std::fill(mu_global.begin(), mu_global.end(), 0.0f);
    for (uint32_t s = 0; s < S; ++s)
        centerAndNormalize(sample.data() + (size_t)s * dim, mu_global.data(), dim);

    // Step 2: 2-level hierarchical spherical k-means codebook (K1 x K2 words).
    uint32_t K1 = 32u, K2 = 16u;
    if (total_descs >= 500000u) { K1 = 64u; K2 = 64u; }
    else if (total_descs >= 160000u) { K1 = 64u; K2 = 32u; }
    else if (total_descs >= 32000u) { K1 = 32u; K2 = 32u; }
    K1 = std::min(K1, std::max(1u, S / 8u));
    K2 = std::min(K2, std::max(1u, S / (K1 * 4u)));
    const uint32_t V = K1 * K2;

    std::vector<uint32_t> all_ids(S);
    for (uint32_t s = 0; s < S; ++s) all_ids[s] = s;
    std::vector<float> c1_vecs;
    std::vector<uint32_t> c1_assign;
    sphericalKMeans(sample.data(), all_ids.data(), S, dim, K1, 6, 0x5f3759dfu, num_threads,
                    c1_vecs, c1_assign);

    std::vector<std::vector<uint32_t>> buckets(K1);
    for (uint32_t s = 0; s < S; ++s) buckets[c1_assign[s]].push_back(s);

    std::vector<float> c2_vecs((size_t)V * dim, 0.0f);
    std::vector<uint32_t> c2_valid(K1, 0u);
    runComputeJobs(K1, num_threads, [&](size_t c1) {
        const auto& b = buckets[c1];
        if (b.empty()) return;
        const uint32_t k2 = std::min(K2, (uint32_t)b.size());
        c2_valid[c1] = k2;
        std::vector<float> sub_c;
        std::vector<uint32_t> sub_a;
        sphericalKMeans(sample.data(), b.data(), (uint32_t)b.size(), dim, k2, 6,
                        0x517cc1b7u + (uint32_t)c1, 1, sub_c, sub_a);
        std::memcpy(c2_vecs.data() + (size_t)(c1 * K2) * dim, sub_c.data(),
                    (size_t)k2 * dim * sizeof(float));
    });
    std::vector<float>().swap(sample);
    std::vector<std::vector<uint32_t>>().swap(buckets);

    // Step 3 & 4: 128-bit orthogonal SimHash + parallel top-2 quantization.
    const SimHash128 hasher(dim);
    std::vector<uint16_t> desc_w1(total_descs, 0u);
    std::vector<uint16_t> desc_w2(total_descs, 0xffffu);
    std::vector<Sig128> desc_sig(total_descs);

    runComputeJobs(n, num_threads, [&](size_t img) {
        const uint32_t g0 = img_off[img], g1 = img_off[img + 1];
        if (g0 == g1) return;
        std::vector<float> buf(dim), scratch(dim);
        for (uint32_t g = g0; g < g1; ++g) {
            loadUnitDesc(subsets[img], g - g0, buf.data());
            centerAndNormalize(buf.data(), mu_global.data(), dim);
            const float* u = buf.data();

            float b1 = -1e30f, b2 = -1e30f;
            uint32_t c1_a = 0, c1_b = 0;
            uint32_t c = 0;
            for (; c + 4u <= K1; c += 4u) {
                float d[4];
                dot4F32(u, c1_vecs.data() + (size_t)c * dim,
                        c1_vecs.data() + (size_t)(c + 1) * dim,
                        c1_vecs.data() + (size_t)(c + 2) * dim,
                        c1_vecs.data() + (size_t)(c + 3) * dim, dim, d[0], d[1], d[2], d[3]);
                for (uint32_t j = 0; j < 4u; ++j) {
                    if (d[j] > b1) { b2 = b1; c1_b = c1_a; b1 = d[j]; c1_a = c + j; }
                    else if (d[j] > b2) { b2 = d[j]; c1_b = c + j; }
                }
            }
            for (; c < K1; ++c) {
                const float d = dotF32(u, c1_vecs.data() + (size_t)c * dim, dim);
                if (d > b1) { b2 = b1; c1_b = c1_a; b1 = d; c1_a = c; }
                else if (d > b2) { b2 = d; c1_b = c; }
            }

            float wb1 = -1e30f, wb2 = -1e30f;
            uint32_t w1 = 0, w2 = 0xffffu;
            const uint32_t probes[2] = {c1_a, c1_b};
            const uint32_t n_probes = (K1 > 1u && c1_b != c1_a) ? 2u : 1u;
            for (uint32_t p = 0; p < n_probes; ++p) {
                const uint32_t cc = probes[p];
                const uint32_t nv = c2_valid[cc];
                const uint32_t base_w = cc * K2;
                const float* base_ptr = c2_vecs.data() + (size_t)base_w * dim;
                uint32_t j = 0;
                for (; j + 4u <= nv; j += 4u) {
                    float d[4];
                    dot4F32(u, base_ptr + (size_t)j * dim, base_ptr + (size_t)(j + 1) * dim,
                            base_ptr + (size_t)(j + 2) * dim, base_ptr + (size_t)(j + 3) * dim,
                            dim, d[0], d[1], d[2], d[3]);
                    for (uint32_t t = 0; t < 4u; ++t) {
                        if (d[t] > wb1) { wb2 = wb1; w2 = w1; wb1 = d[t]; w1 = base_w + j + t; }
                        else if (d[t] > wb2) { wb2 = d[t]; w2 = base_w + j + t; }
                    }
                }
                for (; j < nv; ++j) {
                    const float d = dotF32(u, base_ptr + (size_t)j * dim, dim);
                    if (d > wb1) { wb2 = wb1; w2 = w1; wb1 = d; w1 = base_w + j; }
                    else if (d > wb2) { wb2 = d; w2 = base_w + j; }
                }
            }
            desc_w1[g] = (uint16_t)w1;
            desc_w2[g] = (uint16_t)w2;
            desc_sig[g] = hasher.encode(u, scratch.data());
        }
    });

    // Step 5: Build compact SoA inverted posting lists with per-image burstiness cap.
    constexpr uint32_t kMaxPerImgWord = 6u;
    std::vector<uint32_t> offsets(V + 1, 0u), df(V, 0u);
    std::vector<uint32_t> last_img(V, 0xffffffffu);
    std::vector<uint16_t> last_cnt(V, 0u);
    for (uint32_t i = 0; i < n; ++i) {
        for (uint32_t g = img_off[i]; g < img_off[i + 1]; ++g) {
            const uint32_t w = desc_w1[g];
            if (last_img[w] != i) {
                last_img[w] = i;
                last_cnt[w] = 1u;
                df[w]++;
                offsets[w + 1]++;
            } else if (last_cnt[w] < kMaxPerImgWord) {
                last_cnt[w]++;
                offsets[w + 1]++;
            }
        }
    }
    for (uint32_t w = 0; w < V; ++w) offsets[w + 1] += offsets[w];
    const uint32_t total_posts = offsets[V];

    std::vector<uint32_t> post_img(total_posts);
    std::vector<Sig128> post_sig(total_posts);
    std::vector<uint32_t> cursor(offsets.begin(), offsets.begin() + V);
    std::fill(last_img.begin(), last_img.end(), 0xffffffffu);
    std::fill(last_cnt.begin(), last_cnt.end(), 0u);
    for (uint32_t i = 0; i < n; ++i) {
        for (uint32_t g = img_off[i]; g < img_off[i + 1]; ++g) {
            const uint32_t w = desc_w1[g];
            if (last_img[w] != i) {
                last_img[w] = i;
                last_cnt[w] = 1u;
            } else if (last_cnt[w] < kMaxPerImgWord) {
                last_cnt[w]++;
            } else {
                continue;
            }
            const uint32_t dst = cursor[w]++;
            post_img[dst] = i;
            post_sig[dst] = desc_sig[g];
        }
    }

    std::vector<float> idf(V, 0.0f);
    for (uint32_t w = 0; w < V; ++w) {
        if (df[w] == 0) continue;
        const float lw = std::log(1.0f + (float)n / (float)df[w]);
        idf[w] = lw * lw;
    }

    // Step 6: Parallel 128-bit Hamming voting; require >= 2 weak hits or 1 strong hit.
    constexpr uint32_t kMaxHamming = 34u;
    constexpr uint32_t kStrongHamming = 26u;
    float ham_lut[129] = {};
    for (uint32_t h = 0; h <= kMaxHamming; ++h)
        ham_lut[h] = std::exp(-0.5f * (float)(h * h) / (18.0f * 18.0f));

    std::vector<std::vector<uint32_t>> per_img_top(n);
    runComputeJobs(n, num_threads, [&](size_t img_sz) {
        const uint32_t i = (uint32_t)img_sz;
        const uint32_t g0 = img_off[i], g1 = img_off[i + 1];
        if (g0 == g1) return;
        std::vector<float> scores(n, 0.0f);
        std::vector<uint16_t> hits(n, 0u);
        auto scanWord = [&](uint32_t w, Sig128 sig, float wt) {
            const uint32_t p0 = offsets[w], p1 = offsets[w + 1];
            const Sig128* ps = post_sig.data();
            const uint32_t* pi = post_img.data();
            for (uint32_t p = p0; p < p1; ++p) {
                const uint32_t h = popcount64(sig.lo ^ ps[p].lo) + popcount64(sig.hi ^ ps[p].hi);
                if (h <= kMaxHamming) {
                    const uint32_t j = pi[p];
                    scores[j] += wt * ham_lut[h];
                    hits[j] = (uint16_t)std::min<uint32_t>(
                        65535u, (uint32_t)hits[j] + (h <= kStrongHamming ? 2u : 1u));
                }
            }
        };
        for (uint32_t g = g0; g < g1; ++g) {
            const Sig128 sig = desc_sig[g];
            const uint32_t w1 = desc_w1[g];
            scanWord(w1, sig, idf[w1]);
            const uint32_t w2 = desc_w2[g];
            if (w2 < V) scanWord(w2, sig, 0.7f * idf[w2]);
        }
        scores[i] = 0.0f;
        hits[i] = 0u;
        std::vector<std::pair<float, uint32_t>> cand;
        cand.reserve(std::min<uint32_t>(n, coarse_neighbors * 2u));
        for (uint32_t j = 0; j < n; ++j)
            if (hits[j] >= 2u && scores[j] > 0.0f) cand.emplace_back(scores[j], j);
        const size_t keep = std::min<size_t>(cand.size(), coarse_neighbors);
        std::partial_sort(cand.begin(), cand.begin() + keep, cand.end(),
                          [](const auto& x, const auto& y) {
                              return x.first != y.first ? x.first > y.first : x.second < y.second;
                          });
        auto& out = per_img_top[i];
        out.reserve(keep);
        for (size_t k = 0; k < keep; ++k) out.push_back(cand[k].second);
    });

    std::vector<std::pair<uint32_t, uint32_t>> sel;
    sel.reserve((size_t)n * std::min<uint32_t>(n, coarse_neighbors));
    for (uint32_t i = 0; i < n; ++i)
        for (uint32_t j : per_img_top[i]) sel.emplace_back(std::min(i, j), std::max(i, j));
    std::sort(sel.begin(), sel.end());
    sel.erase(std::unique(sel.begin(), sel.end()), sel.end());
    return sel;
}

}  // namespace detail
}  // namespace sfm
