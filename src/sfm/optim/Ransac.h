// Generic LO-RANSAC with MSAC scoring (src/sfm/README.md).
#pragma once

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <functional>
#include <random>
#include <type_traits>
#include <utility>
#include <vector>

namespace sfm {

struct RansacOptions {
    double max_error = 4.0;          // inlier threshold in the residual's units (px)
    double confidence = 0.999;
    int min_num_trials = 100;
    int max_num_trials = 10000;
    double min_inlier_ratio = 0.0;   // give up early if clearly below this
    unsigned seed = 0;
    int lo_iters = 10;               // local-optimization refit rounds
    int min_inliers_hint = 0;        // floor below which a model cannot win
    double sprt_min_eps = 0.0;       // > 0 enables Wald SPRT on block-scoring residuals
    void (*check_interrupt)() = nullptr;
};

template <class Model>
struct RansacReport {
    Model model{};
    std::vector<char> inlier_mask;   // per point
    int num_inliers = 0;
    double score = 0;                // MSAC (lower is better)
    bool success = false;
    int trials = 0;
};

template <class Model>
using FitFn = std::function<std::vector<Model>(const std::vector<int>&)>;
template <class Model>
using ResidualFn = std::function<double(const Model&, int)>;

template <class Res, class Model, class = void>
struct HasPrepare : std::false_type {};
template <class Res, class Model>
struct HasPrepare<Res, Model, std::void_t<decltype(std::declval<const Res&>().prepare(
    std::declval<const Model&>()))>> : std::true_type {};

template <class Res, class Model, class = void>
struct HasBlockScore : std::false_type {};
template <class Res, class Model>
struct HasBlockScore<Res, Model, std::void_t<decltype(std::declval<const Res&>().scoreBlock(
    std::declval<const Model&>(), 0, 0, 0.0, (char*)nullptr, std::declval<double&>()))>>
    : std::true_type {};

// A tied inlier count can win on MSAC; only strictly worse counts may bail.
// The mask is valid only when scoring completes.
template <class Model, class Res>
static double scoreModel(const Model& m, int n, double thr2, const Res& res,
                         std::vector<char>& inliers, int& count, int need = 0) {
    inliers.resize(n);
    if constexpr (HasPrepare<Res, Model>::value) {
        res.prepare(m);
    }
    count = 0;
    double score = 0;
    for (int i = 0; i < n; i++) {
        double r2 = res(m, i);
        if (r2 < thr2) {
            inliers[i] = 1;
            count++;
            score += r2;
        } else {
            inliers[i] = 0;
            score += thr2;
            if (count + (n - 1 - i) < need) { count = -1; return score; }
        }
    }
    return score;
}

// The non-minimal solver, handed the incumbent model when it takes one: a
// local optimization that refines rather than refits needs somewhere to start,
// and the inlier set alone does not say where.
template <class Refit, class Model>
static auto refitModels(const Refit& refit, const std::vector<int>& idx, const Model& m) {
    if constexpr (std::is_invocable_v<Refit, const std::vector<int>&, const Model&>)
        return refit(idx, m);
    else
        return refit(idx);
}

template <class Model, class Fit, class Refit, class Res>
RansacReport<Model> loransac(int n, int min_samples, const Fit& fit, const Refit& refit,
                             const Res& res, const RansacOptions& opt) {
    if (opt.check_interrupt) opt.check_interrupt();
    RansacReport<Model> best;
    best.score = 1e300;
    if (n < min_samples) return best;

    const double thr2 = opt.max_error * opt.max_error;
    std::mt19937 rng(opt.seed);
    std::uniform_int_distribution<int> uni(0, n - 1);

    std::vector<char> inl;
    const bool use_sprt = HasBlockScore<Res, Model>::value && opt.sprt_min_eps > 0.0 && n > 128;
    double sprt_delta = 0.015;
    uint64_t rej_evals = 0, rej_inliers = 0, next_delta_update = 512;
    bool sprt_cached = false;
    double c_log_in = 0.0, c_log_out = 0.0;
    int c_need = -1;
    auto refreshSprt = [&](int need) {
        c_need = need;
        double eps = std::max(opt.sprt_min_eps, (double)need / n * 0.98);
        eps = std::min(eps, 0.99);
        const double delta = std::max(0.002, std::min(sprt_delta, 0.5 * eps));
        sprt_cached = eps > delta * 1.5;
        if (sprt_cached) {
            c_log_in = std::log(delta / eps);
            c_log_out = std::log((1.0 - delta) / (1.0 - eps));
        }
    };

    auto consider = [&](const Model& m, bool allow_sprt) {
        if constexpr (HasBlockScore<Res, Model>::value) {
            if (!res.prepareBlock(m, thr2)) return;
            if ((int)inl.size() != n) inl.resize(n);
            const int need = std::max(best.num_inliers, opt.min_inliers_hint);
            bool sprt = false;
            if (use_sprt && allow_sprt) {
                if (need != c_need) refreshSprt(need);
                sprt = sprt_cached;
            }
            constexpr int kBlock = 16;
            constexpr double kLogA = 5.3;  // A ~= 200 -> false reject <= 0.5% at eps
            int cnt = 0;
            double sc = 0.0, log_lam = 0.0;
            for (int b = 0; b < n; b += kBlock) {
                const int e = std::min(b + kBlock, n);
                const int bc = res.scoreBlock(m, b, e, thr2, inl.data(), sc);
                cnt += bc;
                if (cnt + (n - e) < need) {
                    if (allow_sprt) {
                        rej_evals += (uint64_t)e;
                        rej_inliers += (uint64_t)cnt;
                        if (rej_evals >= next_delta_update) {
                            sprt_delta = std::min(0.25, (double)rej_inliers / (double)rej_evals);
                            next_delta_update = rej_evals + 2048;
                            c_need = -1;
                        }
                    }
                    return;
                }
                if (sprt) {
                    log_lam += bc * c_log_in + ((e - b) - bc) * c_log_out;
                    if (log_lam > kLogA) {
                        rej_evals += (uint64_t)e;
                        rej_inliers += (uint64_t)cnt;
                        if (rej_evals >= next_delta_update) {
                            sprt_delta = std::min(0.25, (double)rej_inliers / (double)rej_evals);
                            next_delta_update = rej_evals + 2048;
                            c_need = -1;
                        }
                        return;
                    }
                }
            }
            if (cnt >= opt.min_inliers_hint &&
                (cnt > best.num_inliers || (cnt == best.num_inliers && sc < best.score))) {
                best.model = m;
                best.inlier_mask.swap(inl);
                best.num_inliers = cnt;
                best.score = sc;
                best.success = cnt >= min_samples;
            }
        } else {
            (void)allow_sprt;
            int cnt = 0;
            const int need = std::max(best.num_inliers, opt.min_inliers_hint);
            double sc = scoreModel(m, n, thr2, res, inl, cnt, need);
            if (cnt < 0 || cnt < opt.min_inliers_hint) return;
            if (cnt > best.num_inliers || (cnt == best.num_inliers && sc < best.score)) {
                best.model = m;
                best.inlier_mask.swap(inl);
                best.num_inliers = cnt;
                best.score = sc;
                best.success = cnt >= min_samples;
            }
        }
    };

    std::vector<int> lo_idx;
    auto localOptimize = [&](int rounds) {
        for (int it = 0; it < rounds; it++) {
            if (opt.check_interrupt) opt.check_interrupt();
            lo_idx.clear();
            for (int i = 0; i < n; i++)
                if (best.inlier_mask[i]) {
                    if constexpr (HasBlockScore<Res, Model>::value)
                        lo_idx.push_back(res.origIndex(i));
                    else
                        lo_idx.push_back(i);
                }
            if ((int)lo_idx.size() < min_samples) break;
            const int before = best.num_inliers;
            for (const Model& m : refitModels(refit, lo_idx, best.model)) consider(m, false);
            if (best.num_inliers <= before) break;  // converged
        }
    };

    int max_trials = opt.max_num_trials;
    int trial = 0;
    std::vector<int> sample;
    sample.reserve(min_samples);
    for (; trial < max_trials; trial++) {
        if (opt.check_interrupt && trial % 32 == 0) opt.check_interrupt();
        sample.clear();
        while ((int)sample.size() < min_samples) {
            int idx = uni(rng);
            if (std::find(sample.begin(), sample.end(), idx) == sample.end()) sample.push_back(idx);
        }
        const int before = best.num_inliers;
        for (const Model& m : fit(sample)) consider(m, true);
        // Improving the incumbent here lowers the confidence-bound trial count.
        if (opt.lo_iters > 0 && best.num_inliers > before && best.success) localOptimize(1);

        if (best.num_inliers > before) {
            double w = (double)best.num_inliers / n;
            double denom = std::log(1.0 - std::pow(w, min_samples));
            if (denom < 0) {
                double need = std::log(1.0 - opt.confidence) / denom;
                int cap = opt.max_num_trials;
                if (need < opt.max_num_trials) {
                    cap = std::max(opt.min_num_trials, (int)std::ceil(need));
                }
                max_trials = std::min(max_trials, cap);
            }
        }
    }

    if (best.success) localOptimize(opt.lo_iters);
    if constexpr (HasBlockScore<Res, Model>::value) {
        if (!best.inlier_mask.empty()) {
            std::vector<char> orig;
            res.unpermuteMask(best.inlier_mask, orig);
            best.inlier_mask.swap(orig);
        }
    }
    best.trials = trial;
    if (opt.min_inlier_ratio > 0 && (double)best.num_inliers / n < opt.min_inlier_ratio)
        best.success = false;
    return best;
}

}  // namespace sfm
