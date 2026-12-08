// Absolute pose (PnP): one camera's pose from its 2D-3D correspondences, and a
// rig's pose from every lens's at once (src/sfm/README.md,
// docs/notes/sfm-rig-constraints.md).
//
// Both run LO-RANSAC. The minimal solver is P3P for a camera and gp3p for a
// rig; the local optimization refits by EPnP (>= 4 points) or, for a rig,
// refines the incumbent over its inliers. Correspondences are given as unit
// bearings, so a fisheye needs no special case and residuals come out in
// normalized units.
#pragma once

#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <numeric>
#include <random>
#include <vector>

#include "sfm/core/Pose.h"
#include "sfm/geometry/EPnP.h"
#include "sfm/geometry/Essential.h"
#include "sfm/geometry/GP3P.h"
#include "sfm/geometry/LinAlg.h"
#include "sfm/geometry/P3P.h"
#include "sfm/optim/Ransac.h"

namespace sfm {

// DLT pose from >= 6 correspondences: world points `X` and unit bearings `b`.
// Uses the forward-ray perspective form (b.x/b.z, b.y/b.z), bit-identical to the
// old normalized-coordinate DLT. Returns 0 or 1 candidate.
inline std::vector<Pose> estimatePoseDLT(const std::vector<Vec3>& X, const std::vector<Vec3>& b,
                                         const std::vector<int>& idx) {
    if (idx.size() < 6) return {};
    // Normalize world points (centroid + isotropic scale) for conditioning.
    Vec3 c{};
    for (int i : idx) c = c + X[i];
    c = c * (1.0 / idx.size());
    double meanDist = 0;
    for (int i : idx) meanDist += (X[i] - c).norm();
    meanDist /= idx.size();
    double sw = meanDist > 1e-12 ? std::sqrt(3.0) / meanDist : 1.0;

    size_t n = idx.size();
    std::vector<double> A(2 * n * 12, 0.0);
    for (size_t k = 0; k < n; k++) {
        int i = idx[k];
        Vec3 W = (X[i] - c) * sw;  // normalized world
        double u = b[i].x / b[i].z, v = b[i].y / b[i].z;
        double Xh[4] = {W.x, W.y, W.z, 1.0};
        double* r0 = &A[(2 * k) * 12];
        double* r1 = &A[(2 * k + 1) * 12];
        for (int t = 0; t < 4; t++) {
            r0[t] = Xh[t];
            r0[8 + t] = -u * Xh[t];
            r1[4 + t] = Xh[t];
            r1[8 + t] = -v * Xh[t];
        }
    }
    std::vector<double> p = nullspaceVector(A, (int)(2 * n), 12);
    // P_n maps normalized-world homogeneous -> image. Undo the world scaling:
    // P = P_n * S, S = [[sw I, -sw c],[0,1]].
    Mat3 M = {p[0], p[1], p[2], p[4], p[5], p[6], p[8], p[9], p[10]};
    Vec3 p4 = {p[3], p[7], p[11]};
    // Actual R (unnormalized) = M * sw ; actual t = p4 - M*(sw c) ... fold below.
    Mat3 Rraw = {M[0] * sw, M[1] * sw, M[2] * sw, M[3] * sw, M[4] * sw,
                 M[5] * sw, M[6] * sw, M[7] * sw, M[8] * sw};
    Vec3 traw = {p4.x - (M[0] * c.x + M[1] * c.y + M[2] * c.z) * sw,
                 p4.y - (M[3] * c.x + M[4] * c.y + M[5] * c.z) * sw,
                 p4.z - (M[6] * c.x + M[7] * c.y + M[8] * c.z) * sw};

    // The null vector is defined only up to a nonzero scalar (arbitrary sign
    // and magnitude). Fix the sign so the rotation block is proper (det > 0):
    // the improper sign is the mirror solution that puts points behind the
    // camera, so det > 0 simultaneously fixes handedness and cheirality.
    if (det3(Rraw) < 0) {
        for (int i = 0; i < 9; i++) Rraw[i] = -Rraw[i];
        traw = {-traw.x, -traw.y, -traw.z};
    }
    double lambda = (Vec3{Rraw[0], Rraw[3], Rraw[6]}.norm() + Vec3{Rraw[1], Rraw[4], Rraw[7]}.norm() +
                     Vec3{Rraw[2], Rraw[5], Rraw[8]}.norm()) / 3.0;
    if (lambda < 1e-12) return {};
    Mat3 Rn;
    for (int i = 0; i < 9; i++) Rn[i] = Rraw[i] / lambda;
    Pose pose;
    pose.R = nearestRotation(Rn);
    pose.t = traw * (1.0 / lambda);
    return {pose};
}

// Squared PnP residual of a camera-frame point against a unit bearing: the
// normalized-plane error for a forward ray, sin^2 of the angle for a wide one
// -- same small-angle scale, and defined past 90 deg off axis, where p.z <= 0.
inline double pnpResidualSqAt(const Vec3& p, const Vec3& b) {
    if (b.z > 0.1) {
        if (p.z < 1e-8) return 1e30;  // cheirality (forward hemisphere)
        double du = p.x / p.z - b.x / b.z, dv = p.y / p.z - b.y / b.z;
        return du * du + dv * dv;
    }
    if (p.dot(b) <= 0) return 1e30;   // cheirality along the ray
    Vec3 ph = p.normalized();         // b is already unit
    Vec3 cr = ph.cross(b);
    return cr.dot(cr);                // sin^2(angle)
}

inline double pnpResidualSq(const Pose& pose, const Vec3& X, const Vec3& b) {
    return pnpResidualSqAt(mul(pose.R, X) + pose.t, b);
}

struct PnPResult {
    Pose pose;
    std::vector<char> inlier_mask;
    int num_inliers = 0;
    bool success = false;
};

namespace pose_detail {

// The two residual components of one correspondence under pose `p`, the
// bearing reinterpreted at focal scale `s`. A cheirality failure is a large
// constant with no gradient: it cannot steer a step, only get it rejected.
inline void residualPair(const Pose& p, const Vec3& X, const Vec3& bi, double s, double* r) {
    Vec3 pc = mul(p.R, X) + p.t;
    if (bi.z > 0.1) {
        if (pc.z < 1e-8) { r[0] = r[1] = 1e3; return; }
        r[0] = pc.x / pc.z - bi.x / (bi.z * s);
        r[1] = pc.y / pc.z - bi.y / (bi.z * s);
        return;
    }
    if (pc.dot(bi) <= 0) { r[0] = r[1] = 1e3; return; }
    // tangent-plane components of the direction error (matches sin^2 form)
    Vec3 e1 = (std::fabs(bi.x) < 0.9 ? Vec3{1, 0, 0} : Vec3{0, 1, 0}).cross(bi).normalized();
    Vec3 e2 = bi.cross(e1);
    Vec3 ph = pc.normalized();
    r[0] = ph.dot(e1);
    r[1] = ph.dot(e2);
}

// LM over (angle-axis delta, translation[, log focal scale]) with a
// central-difference Jacobian: `resid(pose, s, j, r)` fills the two residual
// components of correspondence j of n, 1e3 marking a cheirality failure.
template <class Resid>
bool lmRefine(int n, const Resid& resid, int NP, Pose& pose, double& s0, int max_iters) {
    auto cost = [&](const Pose& p, double s) {
        double c = 0, r[2];
        for (int i = 0; i < n; i++) { resid(p, s, i, r); c += r[0] * r[0] + r[1] * r[1]; }
        return c;
    };
    // Compose a step onto a base state: R <- exp(w) R0, t <- t0 + dt,
    // s <- s0 * exp(ds) (multiplicative: focal is a positive scale).
    auto stepP = [&](const Pose& p0, const double* d) {
        Pose p;
        p.R = mul(angleAxisToRotation({d[0], d[1], d[2]}), p0.R);
        p.t = {p0.t.x + d[3], p0.t.y + d[4], p0.t.z + d[5]};
        return p;
    };
    auto stepS = [&](double s, const double* d) { return NP == 7 ? s * std::exp(d[6]) : s; };

    double lambda = 1e-4, c0 = cost(pose, s0);
    for (int it = 0; it < max_iters; it++) {
        // J^T J and J^T r accumulated point by point (numeric Jacobian).
        double JtJ[49] = {0}, Jtr[7] = {0};
        const double h = 1e-6;
        for (int i = 0; i < n; i++) {
            double J[2][7], rp[2], rm[2], r0[2];
            resid(pose, s0, i, r0);
            if (r0[0] >= 1e3) continue;
            for (int k = 0; k < NP; k++) {
                double d[7] = {0, 0, 0, 0, 0, 0, 0};
                d[k] = h;
                resid(stepP(pose, d), stepS(s0, d), i, rp);
                d[k] = -h;
                resid(stepP(pose, d), stepS(s0, d), i, rm);
                J[0][k] = (rp[0] - rm[0]) / (2 * h);
                J[1][k] = (rp[1] - rm[1]) / (2 * h);
            }
            for (int a = 0; a < NP; a++) {
                for (int c = 0; c < NP; c++)
                    JtJ[NP * a + c] += J[0][a] * J[0][c] + J[1][a] * J[1][c];
                Jtr[a] += J[0][a] * r0[0] + J[1][a] * r0[1];
            }
        }
        // (JtJ + lambda diag) d = -Jtr, solved by Gaussian elimination.
        double A[49], g[7], d[7];
        bool solved = false;
        for (int tries = 0; tries < 8 && !solved; tries++) {
            for (int a = 0; a < NP * NP; a++) A[a] = JtJ[a];
            for (int a = 0; a < NP; a++) {
                A[(NP + 1) * a] += lambda * std::max(JtJ[(NP + 1) * a], 1e-12);
                g[a] = -Jtr[a];
            }
            solved = true;
            for (int col = 0; col < NP && solved; col++) {
                int piv = col;
                for (int rw = col + 1; rw < NP; rw++)
                    if (std::fabs(A[NP * rw + col]) > std::fabs(A[NP * piv + col])) piv = rw;
                if (std::fabs(A[NP * piv + col]) < 1e-14) { solved = false; break; }
                if (piv != col) {
                    for (int c = 0; c < NP; c++) std::swap(A[NP * piv + c], A[NP * col + c]);
                    std::swap(g[piv], g[col]);
                }
                for (int rw = col + 1; rw < NP; rw++) {
                    double m = A[NP * rw + col] / A[NP * col + col];
                    for (int c = col; c < NP; c++) A[NP * rw + c] -= m * A[NP * col + c];
                    g[rw] -= m * g[col];
                }
            }
            if (!solved) lambda *= 10;
        }
        if (!solved) break;
        for (int a = NP - 1; a >= 0; a--) {
            double sum = g[a];
            for (int c = a + 1; c < NP; c++) sum -= A[NP * a + c] * d[c];
            d[a] = sum / A[NP * a + a];
        }
        Pose trialP = stepP(pose, d);
        double trialS = stepS(s0, d);
        double c1 = cost(trialP, trialS);
        if (c1 < c0) {
            double dn = 0;
            for (int a = 0; a < NP; a++) dn += d[a] * d[a];
            pose = trialP;
            s0 = trialS;
            lambda = std::max(lambda * 0.3, 1e-10);
            bool converged = c0 - c1 < 1e-12 * std::max(1.0, c0) || dn < 1e-20;
            c0 = c1;
            if (converged) break;
        } else {
            lambda *= 10;
            if (lambda > 1e8) break;
        }
    }
    return true;
}

// Permuted SoA 2D-3D correspondences for SIMD pre-screen + exact float64 MSAC.
struct PnPSoA {
    std::vector<int> perm;
    std::vector<float> ux, uy, uz, bx, by, bz, bu, bv;
    std::vector<uint8_t> is_fwd;
    std::vector<Vec3> X, b;
    Vec3 mean{};
    double scale = 1.0;
    bool all_fwd = true;

    PnPSoA(const std::vector<Vec3>& pts, const std::vector<Vec3>& rays, unsigned seed) {
        const int n = (int)pts.size();
        perm.resize(n);
        std::iota(perm.begin(), perm.end(), 0);
        std::mt19937 rng(seed ^ 0x9e3779b9u);
        std::shuffle(perm.begin(), perm.end(), rng);
        for (int i = 0; i < n; i++) mean = mean + pts[i];
        if (n > 0) mean = mean * (1.0 / n);
        double max_c = 1.0;
        for (int i = 0; i < n; i++) {
            max_c = std::max(max_c, std::fabs(pts[i].x - mean.x));
            max_c = std::max(max_c, std::fabs(pts[i].y - mean.y));
            max_c = std::max(max_c, std::fabs(pts[i].z - mean.z));
        }
        scale = 1.0 / max_c;
        ux.resize(n); uy.resize(n); uz.resize(n);
        bx.resize(n); by.resize(n); bz.resize(n);
        bu.resize(n); bv.resize(n); is_fwd.resize(n);
        X.resize(n); b.resize(n);
        for (int k = 0; k < n; k++) {
            const int i = perm[k];
            X[k] = pts[i]; b[k] = rays[i];
            ux[k] = (float)((pts[i].x - mean.x) * scale);
            uy[k] = (float)((pts[i].y - mean.y) * scale);
            uz[k] = (float)((pts[i].z - mean.z) * scale);
            bx[k] = (float)rays[i].x; by[k] = (float)rays[i].y; bz[k] = (float)rays[i].z;
            const bool fwd = rays[i].z > 0.1;
            is_fwd[k] = fwd ? 1 : 0;
            if (fwd) {
                bu[k] = (float)(rays[i].x / rays[i].z);
                bv[k] = (float)(rays[i].y / rays[i].z);
            } else {
                all_fwd = false;
                bu[k] = bv[k] = 0.0f;
            }
        }
    }

    int origIndex(int k) const { return perm[k]; }
    void unpermuteMask(const std::vector<char>& pm, std::vector<char>& out) const {
        out.assign(perm.size(), 0);
        for (size_t k = 0; k < pm.size(); k++) out[perm[k]] = pm[k];
    }
};

struct PnPBlockResidual {
    const PnPSoA& soa;
    mutable float r[9]{};
    mutable float tx = 0, ty = 0, tz = 0;
    mutable float thr2_l = 0, one_minus_thr2 = 0;
    mutable bool use_f32 = false;

    bool prepareBlock(const Pose& p, double thr2) const {
        for (double v : p.R) if (!std::isfinite(v)) return false;
        if (!std::isfinite(p.t.x) || !std::isfinite(p.t.y) || !std::isfinite(p.t.z)) return false;
        const Vec3 ts = (mul(p.R, soa.mean) + p.t) * soa.scale;
        const double max_t = std::max({1.0, std::fabs(ts.x), std::fabs(ts.y), std::fabs(ts.z)});
        const double inv = 1.0 / max_t;
        for (int i = 0; i < 9; i++) r[i] = (float)(p.R[i] * inv);
        tx = (float)(ts.x * inv);
        ty = (float)(ts.y * inv);
        tz = (float)(ts.z * inv);
        use_f32 = std::isfinite(thr2) && thr2 < 1e12;
        thr2_l = (float)(thr2 * 1.02) + 1e-9f;
        one_minus_thr2 = std::max(0.0f, (float)(1.0 - thr2 * 1.02) - 1e-5f);
        return true;
    }

    int scoreBlock(const Pose& p, int b, int e, double thr2, char* mask, double& score) const {
        const int len = e - b;
        uint8_t cand[32];
        int ncand = 0;
        if (use_f32) {
            const float r0 = r[0], r1 = r[1], r2 = r[2], r3 = r[3], r4 = r[4],
                        r5 = r[5], r6 = r[6], r7 = r[7], r8 = r[8];
            const float lx = tx, ly = ty, lz = tz, tl = thr2_l;
            const float* xp = soa.ux.data() + b;
            const float* yp = soa.uy.data() + b;
            const float* zp = soa.uz.data() + b;
            if (soa.all_fwd) {
                const float* bup = soa.bu.data() + b;
                const float* bvp = soa.bv.data() + b;
                for (int k = 0; k < len; k++) {
                    const float x = xp[k], y = yp[k], z = zp[k];
                    const float px = r0 * x + r1 * y + r2 * z + lx;
                    const float py = r3 * x + r4 * y + r5 * z + ly;
                    const float pz = r6 * x + r7 * y + r8 * z + lz;
                    const float dx = px - bup[k] * pz;
                    const float dy = py - bvp[k] * pz;
                    const uint8_t hit =
                        (pz > -1e-5f && dx * dx + dy * dy <= tl * pz * pz + 1e-8f) ? 1 : 0;
                    cand[k] = hit;
                    ncand += hit;
                }
            } else {
                const float omt = one_minus_thr2;
                const float* bup = soa.bu.data() + b;
                const float* bvp = soa.bv.data() + b;
                const float* bxp = soa.bx.data() + b;
                const float* byp = soa.by.data() + b;
                const float* bzp = soa.bz.data() + b;
                const uint8_t* fp = soa.is_fwd.data() + b;
                for (int k = 0; k < len; k++) {
                    const float x = xp[k], y = yp[k], z = zp[k];
                    const float px = r0 * x + r1 * y + r2 * z + lx;
                    const float py = r3 * x + r4 * y + r5 * z + ly;
                    const float pz = r6 * x + r7 * y + r8 * z + lz;
                    uint8_t hit;
                    if (fp[k]) {
                        const float dx = px - bup[k] * pz;
                        const float dy = py - bvp[k] * pz;
                        hit = (pz > -1e-5f && dx * dx + dy * dy <= tl * pz * pz + 1e-8f) ? 1 : 0;
                    } else {
                        const float dp = px * bxp[k] + py * byp[k] + pz * bzp[k];
                        const float p2 = px * px + py * py + pz * pz;
                        hit = (dp > -1e-5f && omt * p2 <= dp * dp + 1e-7f) ? 1 : 0;
                    }
                    cand[k] = hit;
                    ncand += hit;
                }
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
            const double r2 = pnpResidualSq(p, soa.X[i], soa.b[i]);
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

}  // namespace pose_detail

// LM refinement of a pose over the masked correspondences, on the residual
// RANSAC scored (COLMAP refines every PnP pose). `focal_scale` adds a 7th
// parameter, the bearings reinterpreted at f0*s; wide-angle rays stay fixed.
inline bool refinePose(const std::vector<Vec3>& X, const std::vector<Vec3>& b,
                       const std::vector<char>& mask, Pose& pose, double* focal_scale = nullptr,
                       int max_iters = 30) {
    std::vector<int> idx;
    for (size_t i = 0; i < X.size(); i++)
        if (mask.empty() || mask[i]) idx.push_back((int)i);
    if (idx.size() < 4) return false;
    auto resid = [&](const Pose& p, double s, int j, double* r) {
        pose_detail::residualPair(p, X[idx[j]], b[idx[j]], s, r);
    };
    double s0 = focal_scale ? *focal_scale : 1.0;
    const bool ok = pose_detail::lmRefine((int)idx.size(), resid, focal_scale ? 7 : 6, pose, s0,
                                          max_iters);
    if (focal_scale) *focal_scale = s0;
    return ok;
}

// One member of a rig frame: its correspondences, which of them count, where
// it sits on the rig, and a `weight` of 1/inlier-radius, which puts lenses of
// different focal length on one residual scale.
struct FrameMember {
    const std::vector<Vec3>* X;
    const std::vector<Vec3>* b;
    const std::vector<char>* mask;
    Pose cam_from_rig;
    double weight = 1.0;
};

// The same refinement over a whole frame: one pose (rig_from_world) explains
// every member's inliers through its extrinsic, so lenses that share no
// view still constrain the frame together.
inline bool refineFramePose(const std::vector<FrameMember>& members, Pose& rig_from_world,
                            int max_iters = 30) {
    std::vector<std::pair<int, int>> idx;
    for (size_t m = 0; m < members.size(); m++)
        for (size_t i = 0; i < members[m].X->size(); i++)
            if (members[m].mask->empty() || (*members[m].mask)[i]) idx.emplace_back((int)m, (int)i);
    if (idx.size() < 4) return false;
    auto resid = [&](const Pose& F, double s, int j, double* r) {
        const FrameMember& m = members[idx[j].first];
        const int i = idx[j].second;
        pose_detail::residualPair(composePose(m.cam_from_rig, F), (*m.X)[i], (*m.b)[i], s, r);
        if (r[0] < 1e3) {  // 1e3 is the cheirality marker, and carries no scale
            r[0] *= m.weight;
            r[1] *= m.weight;
        }
    };
    double s0 = 1.0;
    return pose_detail::lmRefine((int)idx.size(), resid, 6, rig_from_world, s0, max_iters);
}

// LO-RANSAC PnP over 2D-3D correspondences given as world points `X` and unit
// bearings `b`. `max_error_px` is converted to normalized units via `focal`.
// `max_trials` caps the RANSAC budget. The default is the mapper's; a caller
// that runs this over every image of a model at once (the D44 audit) pays the
// full budget on every image whose correspondences are noise, which is most of
// them, and does not need the deep search.
inline PnPResult ransacPnP(const std::vector<Vec3>& X, const std::vector<Vec3>& b, double focal,
                           double max_error_px = 4.0, unsigned seed = 0, int max_trials = 3000) {
    PnPResult out;
    int n = (int)X.size();
    if (n < 4) return out;
    // Minimal solver: P3P on the bearings directly (it already consumes unit
    // rays; robust to coplanar/elongated point sets). LO refit: EPnP on the
    // inliers (only accepted if it improves).
    auto fit = [&](const std::vector<int>& s) {
        std::array<Vec3, 3> br, Xs;
        for (int k = 0; k < 3; k++) { br[k] = b[s[k]]; Xs[k] = X[s[k]]; }
        return p3pFast(br, Xs);
    };
    auto refit = [&](const std::vector<int>& s) { return epnp(X, b, s); };
    pose_detail::PnPSoA soa(X, b, seed);
    pose_detail::PnPBlockResidual res{soa};
    RansacOptions ro;
    ro.max_error = max_error_px / focal;  // residual is in normalized units
    ro.seed = seed;
    ro.min_num_trials = std::min(100, max_trials);
    ro.max_num_trials = max_trials;
    ro.sprt_min_eps = 0.06;
    RansacReport<Pose> rep = loransac<Pose>(n, 3, fit, refit, res, ro);
    out.pose = rep.model;
    out.inlier_mask = rep.inlier_mask;
    out.num_inliers = rep.num_inliers;
    out.success = rep.success;
    return out;
}

// ---- generalized (rig) PnP -------------------------------------------------

// What one member brings to its frame's registration: the world points its
// features saw, their unit bearings in its own camera frame, its place on the
// rig, and its lens's inlier radius (`errRad`).
struct RigPnPMember {
    const std::vector<Vec3>* X;
    const std::vector<Vec3>* b;
    Pose cam_from_rig;
    double max_error = 0;
};

struct RigPnPResult {
    Pose rig_from_world;
    int num_inliers = 0;
    bool success = false;
};

// LO-RANSAC over every member's correspondences at once: the frame, not a
// lens, is what a hypothesis has to explain, and a sample whose rays miss a
// common centre solves as a generalized camera (gp3p, D78).
inline RigPnPResult ransacRigPnP(const std::vector<RigPnPMember>& members, unsigned seed = 0,
                                 int max_trials = 3000) {
    RigPnPResult out;
    struct Entry {
        int m;
        int i;
        RigRay ray;
    };
    std::vector<Entry> pool;
    std::vector<double> inv2(members.size(), 0.0);
    std::vector<int> start(members.size(), 0), count(members.size(), 0);
    for (size_t m = 0; m < members.size(); m++) {
        const RigPnPMember& mem = members[m];
        start[m] = (int)pool.size();
        if (!(mem.max_error > 0)) continue;
        inv2[m] = 1.0 / (mem.max_error * mem.max_error);
        const Mat3 rig_from_cam = transpose(mem.cam_from_rig.R);
        const Vec3 centre = cameraCenter(mem.cam_from_rig);
        for (size_t i = 0; i < mem.X->size(); i++)
            pool.push_back({(int)m, (int)i, {centre, mul(rig_from_cam, (*mem.b)[i]).normalized()}});
        count[m] = (int)pool.size() - start[m];
    }
    if (pool.size() < 3) return out;

    auto res = [&](const Pose& F, int k) {
        const Entry& e = pool[k];
        const RigPnPMember& mem = members[e.m];
        const Vec3 rig = mul(F.R, (*mem.X)[e.i]) + F.t;
        return pnpResidualSqAt(mul(mem.cam_from_rig.R, rig) + mem.cam_from_rig.t,
                               (*mem.b)[e.i]) *
               inv2[e.m];
    };
    // The lens the first draw landed on fills the sample when it can: a rig
    // estimated from a reconstruction is good to a degree, not to a pixel, and
    // only one lens's own rays are exact of it (docs/notes/sfm-rig-constraints.md).
    std::mt19937 sampler(seed + 1);
    auto fit = [&](const std::vector<int>& s) {
        int take[3] = {s[0], s[1], s[2]};
        const int m = pool[s[0]].m;
        if (count[m] >= 3) {
            std::uniform_int_distribution<int> own(start[m], start[m] + count[m] - 1);
            for (int k = 1; k < 3; k++) {
                do take[k] = own(sampler);
                while (take[k] == take[0] || (k == 2 && take[k] == take[1]));
            }
        }
        std::array<RigRay, 3> rays;
        std::array<Vec3, 3> Xs;
        for (int k = 0; k < 3; k++) {
            const Entry& e = pool[take[k]];
            rays[k] = e.ray;
            Xs[k] = (*members[e.m].X)[e.i];
        }
        return gp3p(rays, Xs);
    };
    std::vector<std::vector<char>> masks(members.size());
    std::vector<FrameMember> fm(members.size());
    for (size_t m = 0; m < members.size(); m++) {
        masks[m].resize(members[m].X->size());
        fm[m] = {members[m].X, members[m].b, &masks[m], members[m].cam_from_rig,
                 inv2[m] > 0 ? 1.0 / members[m].max_error : 1.0};
    }
    auto refit = [&](const std::vector<int>& idx, const Pose& seed) {
        for (std::vector<char>& v : masks) std::fill(v.begin(), v.end(), 0);
        for (int k : idx) masks[pool[k].m][pool[k].i] = 1;
        Pose F = seed;
        std::vector<Pose> got;
        // 10 LM iterations, not the default 30: this runs on every improvement
        // and the numeric Jacobian costs 13 residuals per point per iteration.
        if (refineFramePose(fm, F, 10)) got.push_back(F);
        return got;
    };

    RansacOptions ro;
    ro.max_error = 1.0;  // `res` already divides by the member's own radius
    ro.seed = seed;
    ro.min_num_trials = std::min(100, max_trials);
    ro.max_num_trials = max_trials;
    RansacReport<Pose> rep = loransac<Pose>((int)pool.size(), 3, fit, refit, res, ro);
    if (!rep.success) return out;
    out.rig_from_world = rep.model;
    out.num_inliers = rep.num_inliers;
    out.success = true;
    return out;
}

}  // namespace sfm
