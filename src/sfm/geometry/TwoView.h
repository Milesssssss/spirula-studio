// Two-view verification on pixels or unit bearings, with planar-model competition.
#pragma once

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <numeric>
#include <random>
#include <vector>

#include "sfm/geometry/Essential.h"
#include "sfm/geometry/EssentialFivePoint.h"
#include "sfm/geometry/KnownRotation.h"
#include "sfm/geometry/Fundamental.h"
#include "sfm/geometry/Homography.h"
#include "sfm/geometry/LinAlg.h"
#include "sfm/optim/Ransac.h"

namespace sfm {

enum class TwoViewConfig {
    Undefined = 0,
    Degenerate,          // too few inliers
    Uncalibrated,        // F best explains it
    PlanarOrPanoramic,   // H best explains it (planar scene or pure rotation)
};

inline const char* twoViewConfigName(TwoViewConfig c) {
    switch (c) {
        case TwoViewConfig::Degenerate: return "degenerate";
        case TwoViewConfig::Uncalibrated: return "uncalibrated";
        case TwoViewConfig::PlanarOrPanoramic: return "planar/panoramic";
        default: return "undefined";
    }
}

struct TwoViewOptions {
    // Error is measured in extraction pixels; bearing callers convert it to radians.
    RansacOptions ransac;
    int min_num_inliers = 15;
    double max_H_inlier_ratio = 0.8;
    // Seed search can reuse verification's planar verdict.
    bool estimate_homography = true;
    // Optional calibrated pose recovery from the F inliers.
    bool recover_pose = false;
    bool calibrated_essential = false;
    Mat3 K1 = mat3Identity(), K2 = mat3Identity();
    TwoViewOptions() {
        ransac.max_error = 3.0;
        ransac.min_inlier_ratio = 0.0;
    }
};

struct TwoViewGeometry {
    TwoViewConfig config = TwoViewConfig::Undefined;
    std::vector<char> inlier_mask;  // over the input correspondences
    int num_inliers = 0;
    // In the pixel path these are the fundamental and the homography, in
    // pixels. In the bearing path (D45) they are the same two maps expressed
    // on unit rays -- an essential matrix up to the two extra degrees of
    // freedom the 7-point fit leaves free, and a ray-to-ray homography.
    Mat3 F = {}, H = {};
    bool has_pose = false;
    Pose pose;  // relative pose (camera1 -> camera2), unit translation
};

namespace detail {
struct HModel {
    Mat3 H = mat3Identity(), Hinv = mat3Identity();
};

// Exact H trial cap and inlier floor: H only wins above max_H_inlier_ratio * f.
inline int homographyWinFloor(int f_inliers, const TwoViewOptions& opt) {
    return f_inliers >= opt.min_num_inliers
               ? (int)std::floor(opt.max_H_inlier_ratio * (double)f_inliers) + 1
               : opt.min_num_inliers;
}

inline RansacOptions homographyRansacOptions(int n, int need_h, const RansacOptions& base) {
    RansacOptions h = base;
    h.min_inliers_hint = need_h;
    h.sprt_min_eps = std::max(0.06, (double)need_h / std::max(1, n));
    const double w = (double)need_h / std::max(1, n);
    if (w >= 1.0) {
        h.max_num_trials = std::min(h.max_num_trials, h.min_num_trials);
    } else if (w > 0.0) {
        const double denom = std::log(1.0 - std::pow(w, 4));
        if (denom < 0.0) {
            const double req = std::log(1.0 - h.confidence) / denom;
            if (req < h.max_num_trials)
                h.max_num_trials = std::max(h.min_num_trials, (int)std::ceil(req));
        }
    }
    return h;
}

// Permuted SoA pixel correspondences: float32 SIMD pre-screen + exact float64 MSAC.
struct PixelSoA {
    std::vector<int> perm;
    std::vector<float> u1x, u1y, u2x, u2y;
    std::vector<Vec2> p1, p2;
    double c1x = 0, c1y = 0, c2x = 0, c2y = 0, s = 1.0;

    PixelSoA(const std::vector<Vec2>& a, const std::vector<Vec2>& b, unsigned seed) {
        const int n = (int)a.size();
        perm.resize(n);
        std::iota(perm.begin(), perm.end(), 0);
        std::mt19937 rng(seed ^ 0x9e3779b9u);
        std::shuffle(perm.begin(), perm.end(), rng);
        for (int i = 0; i < n; i++) {
            c1x += a[i].x; c1y += a[i].y;
            c2x += b[i].x; c2y += b[i].y;
        }
        const double inv_n = n > 0 ? 1.0 / n : 1.0;
        c1x *= inv_n; c1y *= inv_n; c2x *= inv_n; c2y *= inv_n;
        double max_c = 1.0;
        for (int i = 0; i < n; i++) {
            max_c = std::max(max_c, std::fabs(a[i].x - c1x));
            max_c = std::max(max_c, std::fabs(a[i].y - c1y));
            max_c = std::max(max_c, std::fabs(b[i].x - c2x));
            max_c = std::max(max_c, std::fabs(b[i].y - c2y));
        }
        s = 1.0 / max_c;
        u1x.resize(n); u1y.resize(n); u2x.resize(n); u2y.resize(n);
        p1.resize(n); p2.resize(n);
        for (int k = 0; k < n; k++) {
            const int i = perm[k];
            p1[k] = a[i]; p2[k] = b[i];
            u1x[k] = (float)((a[i].x - c1x) * s);
            u1y[k] = (float)((a[i].y - c1y) * s);
            u2x[k] = (float)((b[i].x - c2x) * s);
            u2y[k] = (float)((b[i].y - c2y) * s);
        }
    }

    int origIndex(int k) const { return perm[k]; }
    void unpermuteMask(const std::vector<char>& pm, std::vector<char>& out) const {
        out.assign(perm.size(), 0);
        for (size_t k = 0; k < pm.size(); k++) out[perm[k]] = pm[k];
    }
};

struct FundamentalBlockResidual {
    const PixelSoA& soa;
    mutable Mat3 Ft{};
    mutable float f[9]{};
    mutable float thr2_n = 0;
    mutable bool use_f32 = false;

    bool prepareBlock(const Mat3& F, double thr2) const {
        Ft = transpose(F);
        const double inv_s = 1.0 / soa.s;
        const Mat3 T1i = {inv_s, 0, soa.c1x, 0, inv_s, soa.c1y, 0, 0, 1};
        const Mat3 T2it = {inv_s, 0, 0, 0, inv_s, 0, soa.c2x, soa.c2y, 1};
        const Mat3 Fn = mul(mul(T2it, F), T1i);
        double max_a = 0;
        for (double v : Fn) max_a = std::max(max_a, std::fabs(v));
        if (!(max_a > 0) || !std::isfinite(max_a)) return false;
        const double inv_m = 1.0 / max_a;
        for (int i = 0; i < 9; i++) f[i] = (float)(Fn[i] * inv_m);
        use_f32 = std::isfinite(thr2) && thr2 < 1e12;
        thr2_n = (float)(soa.s * soa.s * thr2 * 1.02) + 1e-9f;
        return true;
    }

    int scoreBlock(const Mat3& F, int b, int e, double thr2, char* mask, double& score) const {
        const int len = e - b;
        uint8_t cand[32];
        int ncand = 0;
        if (use_f32) {
            const float f0 = f[0], f1 = f[1], f2 = f[2], f3 = f[3], f4 = f[4],
                        f5 = f[5], f6 = f[6], f7 = f[7], f8 = f[8], tn = thr2_n;
            const float* x1p = soa.u1x.data() + b;
            const float* y1p = soa.u1y.data() + b;
            const float* x2p = soa.u2x.data() + b;
            const float* y2p = soa.u2y.data() + b;
            for (int k = 0; k < len; k++) {
                const float x1 = x1p[k], y1 = y1p[k], x2 = x2p[k], y2 = y2p[k];
                const float fx = f0 * x1 + f1 * y1 + f2;
                const float fy = f3 * x1 + f4 * y1 + f5;
                const float fz = f6 * x1 + f7 * y1 + f8;
                const float num = x2 * fx + y2 * fy + fz;
                const float ftx = f0 * x2 + f3 * y2 + f6;
                const float fty = f1 * x2 + f4 * y2 + f7;
                const float den = fx * fx + fy * fy + ftx * ftx + fty * fty;
                const uint8_t h = (num * num <= tn * den + 1e-9f) ? 1 : 0;
                cand[k] = h;
                ncand += h;
            }
            if (ncand == 0) {
                std::memset(mask + b, 0, (size_t)len);
                score += (double)len * thr2;
                return 0;
            }
        }
        int cnt = 0;
        for (int k = 0; k < len; k++) {
            const int i = b + k;
            if (use_f32 && !cand[k]) {
                mask[i] = 0;
                score += thr2;
                continue;
            }
            const double r2 = sampsonSq(F, Ft, soa.p1[i], soa.p2[i]);
            if (r2 < thr2) {
                mask[i] = 1;
                cnt++;
                score += r2;
            } else {
                mask[i] = 0;
                score += thr2;
            }
        }
        return cnt;
    }

    int origIndex(int k) const { return soa.origIndex(k); }
    void unpermuteMask(const std::vector<char>& pm, std::vector<char>& out) const {
        soa.unpermuteMask(pm, out);
    }
};

struct HomographyBlockResidual {
    const PixelSoA& soa;
    mutable float h[9]{};
    mutable float thr2_n = 0;
    mutable bool use_f32 = false;

    bool prepareBlock(const HModel& m, double thr2) const {
        const double s = soa.s, inv_s = 1.0 / s;
        const Mat3 T1i = {inv_s, 0, soa.c1x, 0, inv_s, soa.c1y, 0, 0, 1};
        const Mat3 T2 = {s, 0, -s * soa.c2x, 0, s, -s * soa.c2y, 0, 0, 1};
        const Mat3 Hn = mul(mul(T2, m.H), T1i);
        double max_a = 0;
        for (double v : Hn) max_a = std::max(max_a, std::fabs(v));
        if (!(max_a > 0) || !std::isfinite(max_a)) return false;
        const double inv_m = 1.0 / max_a;
        for (int i = 0; i < 9; i++) h[i] = (float)(Hn[i] * inv_m);
        use_f32 = std::isfinite(thr2) && thr2 < 1e12;
        thr2_n = (float)(s * s * thr2 * 1.02) + 1e-9f;
        return true;
    }

    int scoreBlock(const HModel& m, int b, int e, double thr2, char* mask, double& score) const {
        const int len = e - b;
        uint8_t cand[32];
        int ncand = 0;
        if (use_f32) {
            const float h0 = h[0], h1 = h[1], h2 = h[2], h3 = h[3], h4 = h[4],
                        h5 = h[5], h6 = h[6], h7 = h[7], h8 = h[8], tn = thr2_n;
            const float* x1p = soa.u1x.data() + b;
            const float* y1p = soa.u1y.data() + b;
            const float* x2p = soa.u2x.data() + b;
            const float* y2p = soa.u2y.data() + b;
            for (int k = 0; k < len; k++) {
                const float x1 = x1p[k], y1 = y1p[k], x2 = x2p[k], y2 = y2p[k];
                const float hx = h0 * x1 + h1 * y1 + h2;
                const float hy = h3 * x1 + h4 * y1 + h5;
                const float hz = h6 * x1 + h7 * y1 + h8;
                const float dx = hx - x2 * hz;
                const float dy = hy - y2 * hz;
                const uint8_t hit = (dx * dx + dy * dy <= tn * hz * hz + 1e-8f) ? 1 : 0;
                cand[k] = hit;
                ncand += hit;
            }
            if (ncand == 0) {
                std::memset(mask + b, 0, (size_t)len);
                score += (double)len * thr2;
                return 0;
            }
        }
        int cnt = 0;
        for (int k = 0; k < len; k++) {
            const int i = b + k;
            if (use_f32 && !cand[k]) {
                mask[i] = 0;
                score += thr2;
                continue;
            }
            const double r2 = symmetricTransferSq(m.H, m.Hinv, soa.p1[i], soa.p2[i], thr2);
            if (r2 < thr2) {
                mask[i] = 1;
                cnt++;
                score += r2;
            } else {
                mask[i] = 0;
                score += thr2;
            }
        }
        return cnt;
    }

    int origIndex(int k) const { return soa.origIndex(k); }
    void unpermuteMask(const std::vector<char>& pm, std::vector<char>& out) const {
        soa.unpermuteMask(pm, out);
    }
};

// Permuted SoA unit-bearing correspondences for SIMD pre-screen + exact float64 MSAC.
struct BearingSoA {
    std::vector<int> perm;
    std::vector<float> x1, y1, z1, x2, y2, z2;
    std::vector<Vec3> b1, b2;

    BearingSoA(const std::vector<Vec3>& a, const std::vector<Vec3>& b, unsigned seed) {
        const int n = (int)a.size();
        perm.resize(n);
        std::iota(perm.begin(), perm.end(), 0);
        std::mt19937 rng(seed ^ 0x9e3779b9u);
        std::shuffle(perm.begin(), perm.end(), rng);
        x1.resize(n); y1.resize(n); z1.resize(n);
        x2.resize(n); y2.resize(n); z2.resize(n);
        b1.resize(n); b2.resize(n);
        for (int k = 0; k < n; k++) {
            const int i = perm[k];
            b1[k] = a[i]; b2[k] = b[i];
            x1[k] = (float)a[i].x; y1[k] = (float)a[i].y; z1[k] = (float)a[i].z;
            x2[k] = (float)b[i].x; y2[k] = (float)b[i].y; z2[k] = (float)b[i].z;
        }
    }

    int origIndex(int k) const { return perm[k]; }
    void unpermuteMask(const std::vector<char>& pm, std::vector<char>& out) const {
        out.assign(perm.size(), 0);
        for (size_t k = 0; k < pm.size(); k++) out[perm[k]] = pm[k];
    }
};

struct EssentialBlockResidual {
    const BearingSoA& soa;
    mutable Mat3 Et{};
    mutable float e[9]{};
    mutable float thr2_l = 0;
    mutable bool use_f32 = false;

    bool prepareBlock(const Mat3& E, double thr2) const {
        Et = transpose(E);
        double max_a = 0;
        for (double v : E) max_a = std::max(max_a, std::fabs(v));
        if (!(max_a > 0) || !std::isfinite(max_a)) return false;
        const double inv_m = 1.0 / max_a;
        for (int i = 0; i < 9; i++) e[i] = (float)(E[i] * inv_m);
        use_f32 = std::isfinite(thr2) && thr2 < 1e12;
        thr2_l = (float)(thr2 * 1.02) + 1e-9f;
        return true;
    }

    int scoreBlock(const Mat3& E, int b, int end, double thr2, char* mask, double& score) const {
        const int len = end - b;
        uint8_t cand[32];
        int ncand = 0;
        if (use_f32) {
            const float e0 = e[0], e1 = e[1], e2 = e[2], e3 = e[3], e4 = e[4],
                        e5 = e[5], e6 = e[6], e7 = e[7], e8 = e[8], tl = thr2_l;
            const float* ax = soa.x1.data() + b;
            const float* ay = soa.y1.data() + b;
            const float* az = soa.z1.data() + b;
            const float* bx = soa.x2.data() + b;
            const float* by = soa.y2.data() + b;
            const float* bz = soa.z2.data() + b;
            for (int k = 0; k < len; k++) {
                const float x1 = ax[k], y1 = ay[k], z1 = az[k];
                const float x2 = bx[k], y2 = by[k], z2 = bz[k];
                const float ex = e0 * x1 + e1 * y1 + e2 * z1;
                const float ey = e3 * x1 + e4 * y1 + e5 * z1;
                const float ez = e6 * x1 + e7 * y1 + e8 * z1;
                const float num = x2 * ex + y2 * ey + z2 * ez;
                const float tx = e0 * x2 + e3 * y2 + e6 * z2;
                const float ty = e1 * x2 + e4 * y2 + e7 * z2;
                const float tz = e2 * x2 + e5 * y2 + e8 * z2;
                const float den = ex * ex + ey * ey + ez * ez + tx * tx + ty * ty + tz * tz;
                const uint8_t hit = (num * num <= tl * den + 1e-8f) ? 1 : 0;
                cand[k] = hit;
                ncand += hit;
            }
            if (ncand == 0) {
                std::memset(mask + b, 0, (size_t)len);
                score += (double)len * thr2;
                return 0;
            }
        }
        int cnt = 0;
        for (int k = 0; k < len; k++) {
            const int i = b + k;
            if (use_f32 && !cand[k]) {
                mask[i] = 0;
                score += thr2;
                continue;
            }
            const double r2 = sampsonSqBearing(E, Et, soa.b1[i], soa.b2[i]);
            if (r2 < thr2) {
                mask[i] = 1;
                cnt++;
                score += r2;
            } else {
                mask[i] = 0;
                score += thr2;
            }
        }
        return cnt;
    }

    int origIndex(int k) const { return soa.origIndex(k); }
    void unpermuteMask(const std::vector<char>& pm, std::vector<char>& out) const {
        soa.unpermuteMask(pm, out);
    }
};

struct HomographyBearingBlockResidual {
    const BearingSoA& soa;
    mutable float h[9]{};
    mutable float one_plus_thr2 = 0;
    mutable bool use_f32 = false;

    bool prepareBlock(const HModel& m, double thr2) const {
        double max_a = 0;
        for (double v : m.H) max_a = std::max(max_a, std::fabs(v));
        if (!(max_a > 0) || !std::isfinite(max_a)) return false;
        const double inv_m = 1.0 / max_a;
        for (int i = 0; i < 9; i++) h[i] = (float)(m.H[i] * inv_m);
        use_f32 = std::isfinite(thr2) && thr2 < 1e12;
        one_plus_thr2 = (float)(1.0 + thr2 * 1.02) + 1e-5f;
        return true;
    }

    int scoreBlock(const HModel& m, int b, int end, double thr2, char* mask, double& score) const {
        const int len = end - b;
        uint8_t cand[32];
        int ncand = 0;
        if (use_f32) {
            const float h0 = h[0], h1 = h[1], h2 = h[2], h3 = h[3], h4 = h[4],
                        h5 = h[5], h6 = h[6], h7 = h[7], h8 = h[8], opt2 = one_plus_thr2;
            const float* ax = soa.x1.data() + b;
            const float* ay = soa.y1.data() + b;
            const float* az = soa.z1.data() + b;
            const float* bx = soa.x2.data() + b;
            const float* by = soa.y2.data() + b;
            const float* bz = soa.z2.data() + b;
            for (int k = 0; k < len; k++) {
                const float x1 = ax[k], y1 = ay[k], z1 = az[k];
                const float x2 = bx[k], y2 = by[k], z2 = bz[k];
                const float hx = h0 * x1 + h1 * y1 + h2 * z1;
                const float hy = h3 * x1 + h4 * y1 + h5 * z1;
                const float hz = h6 * x1 + h7 * y1 + h8 * z1;
                const float d1 = hx * x2 + hy * y2 + hz * z2;
                const float hb2 = hx * hx + hy * hy + hz * hz;
                const uint8_t hit = (d1 > -1e-5f && hb2 <= opt2 * d1 * d1 + 1e-7f) ? 1 : 0;
                cand[k] = hit;
                ncand += hit;
            }
            if (ncand == 0) {
                std::memset(mask + b, 0, (size_t)len);
                score += (double)len * thr2;
                return 0;
            }
        }
        int cnt = 0;
        for (int k = 0; k < len; k++) {
            const int i = b + k;
            if (use_f32 && !cand[k]) {
                mask[i] = 0;
                score += thr2;
                continue;
            }
            const double r2 = angularTransferSq(m.H, m.Hinv, soa.b1[i], soa.b2[i], thr2);
            if (r2 < thr2) {
                mask[i] = 1;
                cnt++;
                score += r2;
            } else {
                mask[i] = 0;
                score += thr2;
            }
        }
        return cnt;
    }

    int origIndex(int k) const { return soa.origIndex(k); }
    void unpermuteMask(const std::vector<char>& pm, std::vector<char>& out) const {
        soa.unpermuteMask(pm, out);
    }
};

// Shared tail of both paths: pick F or H by COLMAP's H-inlier-ratio rule and
// copy the winner's inliers out.
inline void selectTwoViewModel(TwoViewGeometry& g, const RansacReport<Mat3>& fRep,
                               const RansacReport<HModel>& hRep, const TwoViewOptions& opt) {
    g.F = fRep.model;
    g.H = hRep.model.H;
    if (std::max(fRep.num_inliers, hRep.num_inliers) < opt.min_num_inliers) {
        g.config = TwoViewConfig::Degenerate;
        return;
    }
    // A high H-inlier ratio means a planar scene or pure rotation, where the
    // epipolar geometry is degenerate (COLMAP max_H_inlier_ratio = 0.8).
    double hRatio = opt.estimate_homography
                        ? (double)hRep.num_inliers / std::max(1, fRep.num_inliers)
                        : 0.0;
    if (hRatio > opt.max_H_inlier_ratio) {
        g.config = TwoViewConfig::PlanarOrPanoramic;
        g.inlier_mask = hRep.inlier_mask;
        g.num_inliers = hRep.num_inliers;
    } else {
        g.config = TwoViewConfig::Uncalibrated;
        g.inlier_mask = fRep.inlier_mask;
        g.num_inliers = fRep.num_inliers;
    }
}
}  // namespace detail

// Unit-ray verification; ransac.max_error is in radians, including backward fisheye rays.
inline TwoViewGeometry estimateTwoViewBearing(const std::vector<Vec3>& b1,
                                              const std::vector<Vec3>& b2,
                                              const TwoViewOptions& opt) {
    TwoViewGeometry g;
    int n = (int)b1.size();
    if (n < opt.min_num_inliers) return g;

    detail::BearingSoA soa(b1, b2, opt.ransac.seed);
    detail::EssentialBlockResidual fRes{soa};
    RansacOptions fOpt = opt.ransac;
    fOpt.sprt_min_eps = opt.calibrated_essential ? 0.08 : 0.10;
    auto fRefit = [&](const std::vector<int>& sample, const Mat3& incumbent) {
        if (!opt.calibrated_essential) return estimateEpipolar8Bearing(b1, b2, sample);
        std::vector<char> mask(n, 0);
        for (int i : sample) mask[i] = 1;
        Pose pose = decomposeEssential(incumbent).front();
        known_rotation_detail::refineNearRotation(b1, b2, mask, pose.R, 0,
                                                  opt.ransac.max_error, pose, 8);
        return std::vector<Mat3>{mul(crossMatrix(pose.t), pose.R)};
    };
    RansacReport<Mat3> fRep;
    if (opt.calibrated_essential) {
        auto fFit = [&](const std::vector<int>& s) { return estimateEssential5Bearing(b1, b2, s); };
        fRep = loransac<Mat3>(n, 5, fFit, fRefit, fRes, fOpt);
    } else {
        auto fFit = [&](const std::vector<int>& s) {
            return estimateEpipolar7BearingFast(b1, b2, s);
        };
        fRep = loransac<Mat3>(n, 7, fFit, fRefit, fRes, fOpt);
    }

    RansacReport<detail::HModel> hRep;
    const int need_h = detail::homographyWinFloor(fRep.num_inliers, opt);
    if (opt.estimate_homography && need_h <= n) {
        auto hFit = [&](const std::vector<int>& s) {
            SmallVec<detail::HModel, 1> out;
            for (const Mat3& H : estimateHomography4BearingFast(b1, b2, s)) {
                bool ok = false;
                Mat3 Hinv = inverse3(H, &ok);
                if (ok) out.push_back({H, Hinv});
            }
            return out;
        };
        auto hRefit = [&](const std::vector<int>& s) {
            std::vector<detail::HModel> out;
            for (const Mat3& H : estimateHomographyBearing(b1, b2, s)) {
                bool ok = false;
                Mat3 Hinv = inverse3(H, &ok);
                if (ok) out.push_back({H, Hinv});
            }
            return out;
        };
        detail::HomographyBearingBlockResidual hRes{soa};
        RansacOptions hOpt = detail::homographyRansacOptions(n, need_h, opt.ransac);
        hRep = loransac<detail::HModel>(n, 4, hFit, hRefit, hRes, hOpt);
    }

    detail::selectTwoViewModel(g, fRep, hRep, opt);
    if (g.config == TwoViewConfig::Degenerate || g.config == TwoViewConfig::Undefined) return g;

    if (opt.recover_pose && g.config == TwoViewConfig::Uncalibrated && g.num_inliers >= 5) {
        std::vector<int> idx;
        for (int i = 0; i < n; i++)
            if (g.inlier_mask[i]) idx.push_back(i);
        int cnt = 0;
        g.pose = recoverRelativePoseBearing(b1, b2, idx, projectToEssential(g.F), cnt);
        g.has_pose = cnt > 0;
    }
    return g;
}

// Verify one image pair. p1[k] <-> p2[k] are matched keypoint pixel coords.
inline TwoViewGeometry estimateTwoView(const std::vector<Vec2>& p1, const std::vector<Vec2>& p2,
                                       const TwoViewOptions& opt) {
    TwoViewGeometry g;
    int n = (int)p1.size();
    if (n < opt.min_num_inliers) return g;

    detail::PixelSoA soa(p1, p2, opt.ransac.seed);
    // --- Fundamental ---
    detail::FundamentalBlockResidual fRes{soa};
    RansacOptions fOpt = opt.ransac;
    fOpt.sprt_min_eps = 0.10;
    auto fFit = [&](const std::vector<int>& s) { return estimateFundamental7Fast(p1, p2, s); };
    auto fRefit = [&](const std::vector<int>& s) { return estimateFundamental8(p1, p2, s); };
    RansacReport<Mat3> fRep = loransac<Mat3>(n, 7, fFit, fRefit, fRes, fOpt);

    // --- Homography ---
    RansacReport<detail::HModel> hRep;
    const int need_h = detail::homographyWinFloor(fRep.num_inliers, opt);
    if (opt.estimate_homography && need_h <= n) {
        auto hFit = [&](const std::vector<int>& s) {
            SmallVec<detail::HModel, 1> out;
            for (const Mat3& H : estimateHomography4Fast(p1, p2, s)) {
                bool ok = false;
                Mat3 Hinv = inverse3(H, &ok);
                if (ok) out.push_back({H, Hinv});
            }
            return out;
        };
        auto hRefit = [&](const std::vector<int>& s) {
            std::vector<detail::HModel> out;
            for (const Mat3& H : estimateHomography(p1, p2, s)) {
                bool ok = false;
                Mat3 Hinv = inverse3(H, &ok);
                if (ok) out.push_back({H, Hinv});
            }
            return out;
        };
        detail::HomographyBlockResidual hRes{soa};
        RansacOptions hOpt = detail::homographyRansacOptions(n, need_h, opt.ransac);
        hRep = loransac<detail::HModel>(n, 4, hFit, hRefit, hRes, hOpt);
    }

    detail::selectTwoViewModel(g, fRep, hRep, opt);
    if (g.config == TwoViewConfig::Degenerate || g.config == TwoViewConfig::Undefined) return g;

    // Optional calibrated relative pose from the F inliers.
    if (opt.recover_pose && g.config == TwoViewConfig::Uncalibrated && g.num_inliers >= 5) {
        Mat3 K1inv = inverse3(opt.K1), K2inv = inverse3(opt.K2);
        std::vector<Vec2> n1(n), n2(n);
        std::vector<int> idx;
        for (int i = 0; i < n; i++) {
            Vec3 a = mul(K1inv, Vec3{p1[i].x, p1[i].y, 1});
            Vec3 b = mul(K2inv, Vec3{p2[i].x, p2[i].y, 1});
            n1[i] = {a.x / a.z, a.y / a.z};
            n2[i] = {b.x / b.z, b.y / b.z};
            if (g.inlier_mask[i]) idx.push_back(i);
        }
        Mat3 E = essentialFromFundamental(g.F, opt.K1, opt.K2);
        int cnt = 0;
        g.pose = recoverRelativePose(n1, n2, idx, E, cnt);
        g.has_pose = cnt > 0;
    }
    return g;
}

}  // namespace sfm
