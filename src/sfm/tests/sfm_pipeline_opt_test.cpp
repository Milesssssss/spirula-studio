// Parity and --bench harness for CPU BA, PnP RANSAC, and GPU SIFT extraction.
#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <numeric>
#include <random>
#include <string>
#include <vector>

#include "sfm/ba/CpuDense.h"
#include "sfm/ba/Problem.h"
#include "sfm/ba/SolverCpu.h"
#include "sfm/core/Camera.h"
#include "sfm/core/Image.h"
#include "sfm/feature/Sift.h"
#include "sfm/geometry/AbsolutePose.h"
#include "sfm/tests/TestMain.h"

using namespace sfm;

namespace {

int g_fails = 0;

void check(bool ok, const char* msg) {
    std::printf("%s: %s\n", ok ? "PASS" : "FAIL", msg);
    if (!ok) g_fails++;
}

double rotErrDeg(const Mat3& A, const Mat3& B) {
    const Mat3 D = mul(A, transpose(B));
    const double tr = std::max(-1.0, std::min(1.0, (D[0] + D[4] + D[8] - 1.0) * 0.5));
    return std::acos(tr) * 180.0 / M_PI;
}

// ---- 1. DenseSpd Cholesky parity & benchmark ----------------------------
void testDenseChol(bool bench) {
    // Parity check against textbook unblocked Cholesky on awkward sizes.
    for (uint32_t n : {37u, 96u, 193u, 320u}) {
        std::mt19937 rng(1234u + n);
        std::normal_distribution<double> g(0.0, 1.0);
        std::vector<double> M((size_t)n * n);
        for (double& v : M) v = g(rng);
        std::vector<double> A((size_t)n * n, 0.0), b(n);
        for (uint32_t i = 0; i < n; i++) {
            b[i] = g(rng);
            for (uint32_t j = 0; j <= i; j++) {
                double s = 0;
                for (uint32_t k = 0; k < n; k++) s += M[(size_t)i * n + k] * M[(size_t)j * n + k];
                A[(size_t)i * n + j] = A[(size_t)j * n + i] = s + (i == j ? (double)n : 0.0);
            }
        }
        bacpu::DenseSpd S;
        S.init(n);
        for (uint32_t i = 0; i < n; i++)
            for (uint32_t j = 0; j <= i; j++) S.row(i)[j] = A[(size_t)i * n + j];
        std::vector<double> x = b;
        S.factorSolve(x.data(), bacpu::Pool::get(), bacpu::Pool::get().size());

        // Check residual ||A x - b||_inf / ||b||_inf (no O(n^3) scalar ref needed).
        double max_r = 0, max_b = 0;
        for (uint32_t i = 0; i < n; i++) {
            double ax = 0;
            for (uint32_t j = 0; j < n; j++) ax += A[(size_t)i * n + j] * x[j];
            max_r = std::max(max_r, std::fabs(ax - b[i]));
            max_b = std::max(max_b, std::fabs(b[i]));
        }
        char lbl[96];
        std::snprintf(lbl, sizeof lbl, "DenseSpd Cholesky residual n=%u (rel=%.2e)", n, max_r / max_b);
        check(max_r / max_b < 1e-10, lbl);
    }

    if (!bench) return;
    std::printf("\n=== CPU BA DenseSpd Cholesky Benchmark ===\n");
    auto& pool = bacpu::Pool::get();
    const int nt = pool.size();
    for (uint32_t n : {600u, 1800u, 3000u, 4800u}) {
        // Synthetic banded + dense SPD matrix matching a camera Schur complement.
        bacpu::DenseSpd base;
        base.init(n);
        std::mt19937 rng(42u + n);
        std::uniform_real_distribution<double> u(-0.02, 0.02);
        for (uint32_t i = 0; i < n; i++) {
            double* r = base.row(i);
            const uint32_t j0 = i > 120 ? i - 120 : 0;
            for (uint32_t j = j0; j < i; j++) r[j] = u(rng);
            r[i] = 20.0;
        }
        std::vector<double> b(n, 1.0);
        bacpu::DenseSpd S;
        S.init(n);
        const int reps = n <= 1800u ? 5 : 2;
        double best_ms = 1e30;
        for (int rep = 0; rep < reps; rep++) {
            for (uint32_t i = 0; i < n; i++)
                std::memcpy(S.row(i), base.row(i), (i + 1) * sizeof(double));
            std::vector<double> x = b;
            auto t0 = std::chrono::steady_clock::now();
            S.factorSolve(x.data(), pool, nt);
            double ms = std::chrono::duration<double, std::milli>(
                            std::chrono::steady_clock::now() - t0).count();
            best_ms = std::min(best_ms, ms);
        }
        const double gflops = ((double)n * n * n / 3.0) / (best_ms * 1e6);
        std::printf("  DenseSpd n=%4u (%3u cams, %d thr): %8.2f ms  (%.1f GFLOP/s FP64)\n",
                    n, n / 6u, nt, best_ms, gflops);
    }
}

// ---- 2. PnP RANSAC parity & benchmark -----------------------------------
struct PnPScene {
    std::vector<Vec3> X, b;
    std::vector<char> truth;
    Pose gt;
    double focal = 1500.0;
};

PnPScene makePnPScene(int n, double inlier_ratio, unsigned seed, bool shuffle) {
    PnPScene sc;
    sc.gt.R = angleAxisToRotation({0.12, -0.25, 0.08});
    sc.gt.t = {0.7, -0.3, 1.2};
    std::mt19937 rng(seed);
    std::uniform_real_distribution<double> ux(-3.0, 3.0), uz(5.0, 14.0);
    std::normal_distribution<double> noise(0.0, 0.4 / sc.focal);
    const int n_in = (int)(n * inlier_ratio);
    sc.X.resize(n);
    sc.b.resize(n);
    sc.truth.assign(n, 0);
    for (int i = 0; i < n; i++) {
        Vec3 X = {ux(rng), ux(rng), uz(rng)};
        Vec3 Xc = mul(sc.gt.R, X) + sc.gt.t;
        if (i < n_in) {
            Vec3 ray = {Xc.x / Xc.z + noise(rng), Xc.y / Xc.z + noise(rng), 1.0};
            sc.X[i] = X;
            sc.b[i] = ray.normalized();
            sc.truth[i] = 1;
        } else {
            Vec3 rand_ray = {ux(rng) * 0.3, ux(rng) * 0.3, 1.0};
            sc.X[i] = X;
            sc.b[i] = rand_ray.normalized();
            sc.truth[i] = 0;
        }
    }
    if (shuffle) {
        std::vector<int> ord(n);
        std::iota(ord.begin(), ord.end(), 0);
        std::shuffle(ord.begin(), ord.end(), rng);
        PnPScene sh;
        sh.gt = sc.gt;
        sh.focal = sc.focal;
        sh.X.resize(n); sh.b.resize(n); sh.truth.resize(n);
        for (int k = 0; k < n; k++) {
            sh.X[k] = sc.X[ord[k]];
            sh.b[k] = sc.b[ord[k]];
            sh.truth[k] = sc.truth[ord[k]];
        }
        return sh;
    }
    return sc;
}

void testPnP(bool bench) {
    // Check unshuffled tail-inlier case (first half outliers) + shuffled case.
    {
        auto sc = makePnPScene(600, 0.5, 501u, false);
        std::reverse(sc.X.begin(), sc.X.end());
        std::reverse(sc.b.begin(), sc.b.end());
        std::reverse(sc.truth.begin(), sc.truth.end());
        auto res = ransacPnP(sc.X, sc.b, sc.focal, 4.0, 0, 3000);
        int tp = 0, fp = 0;
        for (size_t i = 0; i < res.inlier_mask.size(); i++)
            if (res.inlier_mask[i]) (sc.truth[i] ? tp : fp)++;
        check(res.success && tp >= 290 && fp <= 5 && rotErrDeg(res.pose.R, sc.gt.R) < 0.5,
              "ransacPnP unshuffled tail-inlier accuracy & recall");
    }
    if (!bench) return;
    std::printf("\n=== CPU PnP RANSAC Benchmark (3000 pts, max_trials=3000) ===\n");
    const double ratios[] = {0.65, 0.25, 0.12, 0.0};
    double sum_ms = 0.0;
    for (int s = 0; s < 4; s++) {
        auto sc = makePnPScene(3000, ratios[s], 600u + (unsigned)s, true);
        const int reps = 5;
        double ms = 0;
        PnPResult res;
        for (int r = 0; r < reps; r++) {
            auto t0 = std::chrono::steady_clock::now();
            res = ransacPnP(sc.X, sc.b, sc.focal, 4.0, 0, 3000);
            ms += std::chrono::duration<double, std::milli>(
                      std::chrono::steady_clock::now() - t0).count();
        }
        ms /= reps;
        sum_ms += ms;
        int tp = 0, fp = 0;
        for (size_t i = 0; i < res.inlier_mask.size(); i++)
            if (res.inlier_mask[i]) (sc.truth[i] ? tp : fp)++;
        double rerr = res.success ? rotErrDeg(res.pose.R, sc.gt.R) : -1.0;
        std::printf("  PnP inliers=%.0f%%: %8.3f ms, tp=%4d fp=%2d, R_err=%.3f deg\n",
                    ratios[s] * 100.0, ms, tp, fp, rerr);
        if (ratios[s] >= 0.12)
            check(res.success && tp >= (int)(3000 * ratios[s] * 0.95) && rerr < 0.5,
                  "ransacPnP benchmark recall & pose accuracy");
    }
    std::printf("  PnP total (4 scenarios): %.3f ms\n", sum_ms);
}

// ---- 3. GPU SIFT Extraction benchmark (2400x1800, 8192 feats) -----------
GrayImage makeTexturedImage(int w, int h, uint32_t seed) {
    GrayImage img;
    img.width = w;
    img.height = h;
    img.orig_width = w;
    img.orig_height = h;
    img.data.assign((size_t)w * h, 0.2f);
    std::mt19937 rng(seed);
    // Rich multi-scale blobs and edges mimicking real 2400x1800 photography.
    for (int b = 0; b < 3500; b++) {
        const int cx = (int)(rng() % (uint32_t)w);
        const int cy = (int)(rng() % (uint32_t)h);
        const int rad = 2 + (int)(rng() % 14u);
        const float amp = ((rng() & 1u) ? 0.55f : -0.45f);
        const float inv2s2 = 1.0f / (2.0f * (float)rad * (float)rad * 0.25f);
        const int y0 = std::max(0, cy - rad), y1 = std::min(h - 1, cy + rad);
        const int x0 = std::max(0, cx - rad), x1 = std::min(w - 1, cx + rad);
        for (int y = y0; y <= y1; y++) {
            float* row = img.data.data() + (size_t)y * w;
            const float dy = (float)(y - cy);
            for (int x = x0; x <= x1; x++) {
                const float dx = (float)(x - cx);
                row[x] = std::clamp(row[x] + amp * std::exp(-(dx * dx + dy * dy) * inv2s2),
                                    0.0f, 1.0f);
            }
        }
    }
    return img;
}

void testSiftBench(bool run_gpu, bool profile) {
    if (!run_gpu) return;
    std::printf("\n=== GPU SIFT Extraction Benchmark (2400x1800, 8192 feats) ===\n");
    std::vector<GrayImage> imgs;
    for (int i = 0; i < 6; i++) imgs.push_back(makeTexturedImage(2400, 1800, 7700u + (uint32_t)i));

    SiftOptions opt;
    opt.max_num_features = 8192;
    opt.verbose = false;
    opt.profile = profile;
    SiftExtractor ext(opt);
    // Warmup allocation + pipeline compile.
    auto warm = ext.extract(imgs[0]);
    std::printf("  warmup: %u features\n", warm.count());
    check(warm.count() >= 2000, "SIFT extracts rich features on 2400x1800");

    opt.profile = false;
    SiftExtractor ext2(opt);
    (void)ext2.extract(imgs[0]);
    auto t0 = std::chrono::steady_clock::now();
    size_t total_feats = 0;
    for (size_t i = 0; i < imgs.size(); i++) {
        const GrayImage* next = (i + 1 < imgs.size()) ? &imgs[i + 1] : nullptr;
        auto fs = ext2.extract(imgs[i], next);
        total_feats += fs.count();
    }
    double ms = std::chrono::duration<double, std::milli>(
                    std::chrono::steady_clock::now() - t0).count();
    std::printf("  SIFT extractAhead (%zu imgs x 2400x1800): %.1f ms total (%.2f ms/img, avg %zu feats)\n",
                imgs.size(), ms, ms / (double)imgs.size(), total_feats / imgs.size());
}

int run(int argc, char** argv) {
    bool bench = false, gpu = false, profile = false;
    for (int i = 0; i < argc; i++) {
        std::string a = argv[i];
        if (a == "--bench") bench = true;
        else if (a == "--gpu") gpu = true;
        else if (a == "--profile") profile = true;
    }
    testDenseChol(bench);
    testPnP(bench);
    testSiftBench(gpu, profile);
    return g_fails == 0 ? 0 : 1;
}

}  // namespace

int main(int argc, char** argv) {
    return sfmTestMain(argc - 1, argv + 1, run);
}
