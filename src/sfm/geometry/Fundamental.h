// Fundamental matrix estimation (src/sfm/README.md).
//
//   estimateFundamental7  minimal 7-point solver (up to 3 real solutions),
//                         RANSAC's minimal sampler for F.
//   estimateFundamental8  normalized 8-point (Hartley), the >= 8 point solver
//                         used for local optimization / refit.
//   sampsonSq             first-order geometric (Sampson) reprojection error.
//
// Both solvers Hartley-normalize the sampled points first. Coordinates are in
// pixels; residuals come back in squared pixels.
#pragma once

#include <array>
#include <cmath>
#include <vector>

#include "sfm/geometry/LinAlg.h"

namespace sfm {

// Stack Hartley normalization for small fixed samples (zero heap allocs).
template <int N>
inline Mat3 hartleyNormalizeFixed(const std::vector<Vec2>& pts, const int* idx, Vec2 out[N]) {
    double cx = 0, cy = 0;
    for (int k = 0; k < N; k++) { cx += pts[idx[k]].x; cy += pts[idx[k]].y; }
    cx *= (1.0 / N);
    cy *= (1.0 / N);
    double meanDist = 0;
    for (int k = 0; k < N; k++) {
        const double dx = pts[idx[k]].x - cx, dy = pts[idx[k]].y - cy;
        meanDist += std::sqrt(dx * dx + dy * dy);
    }
    meanDist *= (1.0 / N);
    double scale = meanDist > 1e-12 ? std::sqrt(2.0) / meanDist : 1.0;
    for (int k = 0; k < N; k++)
        out[k] = {scale * (pts[idx[k]].x - cx), scale * (pts[idx[k]].y - cy)};
    return {scale, 0, -scale * cx, 0, scale, -scale * cy, 0, 0, 1};
}

// Hartley normalization: centroid to origin, mean distance sqrt(2). Returns T
// and the transformed points (indexed by `idx`).
inline Mat3 hartleyNormalize(const std::vector<Vec2>& pts, const std::vector<int>& idx,
                             std::vector<Vec2>& out) {
    double cx = 0, cy = 0;
    for (int i : idx) { cx += pts[i].x; cy += pts[i].y; }
    cx /= idx.size();
    cy /= idx.size();
    double meanDist = 0;
    for (int i : idx) meanDist += std::hypot(pts[i].x - cx, pts[i].y - cy);
    meanDist /= idx.size();
    double scale = meanDist > 1e-12 ? std::sqrt(2.0) / meanDist : 1.0;
    Mat3 T = {scale, 0, -scale * cx, 0, scale, -scale * cy, 0, 0, 1};
    out.resize(idx.size());
    for (size_t k = 0; k < idx.size(); k++)
        out[k] = {scale * (pts[idx[k]].x - cx), scale * (pts[idx[k]].y - cy)};
    return T;
}

// Build the n x 9 epipolar constraint matrix rows x2^T F x1 = 0.
inline std::vector<double> epipolarMatrix(const std::vector<Vec2>& a, const std::vector<Vec2>& b) {
    size_t n = a.size();
    std::vector<double> A(n * 9);
    for (size_t i = 0; i < n; i++) {
        double x1 = a[i].x, y1 = a[i].y, x2 = b[i].x, y2 = b[i].y;
        double* r = &A[i * 9];
        r[0] = x2 * x1; r[1] = x2 * y1; r[2] = x2;
        r[3] = y2 * x1; r[4] = y2 * y1; r[5] = y2;
        r[6] = x1;      r[7] = y1;      r[8] = 1;
    }
    return A;
}

inline Mat3 enforceRank2(const Mat3& F) {
    Svd3 s = svd3(F);
    Vec3 d = {s.s.x, s.s.y, 0.0};
    Mat3 D = {d.x, 0, 0, 0, d.y, 0, 0, 0, d.z};
    return mul(mul(s.U, D), transpose(s.V));
}

inline std::vector<Mat3> estimateFundamental8(const std::vector<Vec2>& p1,
                                              const std::vector<Vec2>& p2,
                                              const std::vector<int>& idx) {
    const size_t n = idx.size();
    if (n < 8) return {};
    double cx1 = 0, cy1 = 0, cx2 = 0, cy2 = 0;
    for (int i : idx) { cx1 += p1[i].x; cy1 += p1[i].y; cx2 += p2[i].x; cy2 += p2[i].y; }
    const double inv_n = 1.0 / (double)n;
    cx1 *= inv_n; cy1 *= inv_n; cx2 *= inv_n; cy2 *= inv_n;
    double d1 = 0, d2 = 0;
    for (int i : idx) {
        const double dx1 = p1[i].x - cx1, dy1 = p1[i].y - cy1;
        const double dx2 = p2[i].x - cx2, dy2 = p2[i].y - cy2;
        d1 += std::sqrt(dx1 * dx1 + dy1 * dy1);
        d2 += std::sqrt(dx2 * dx2 + dy2 * dy2);
    }
    const double s1 = d1 * inv_n > 1e-12 ? std::sqrt(2.0) / (d1 * inv_n) : 1.0;
    const double s2 = d2 * inv_n > 1e-12 ? std::sqrt(2.0) / (d2 * inv_n) : 1.0;
    const Mat3 T1 = {s1, 0, -s1 * cx1, 0, s1, -s1 * cy1, 0, 0, 1};
    const Mat3 T2 = {s2, 0, -s2 * cx2, 0, s2, -s2 * cy2, 0, 0, 1};
    double nv[9];
    if (n == 8) {
        double A[8][9];
        for (int k = 0; k < 8; k++) {
            const int i = idx[k];
            const double x1 = s1 * (p1[i].x - cx1), y1 = s1 * (p1[i].y - cy1);
            const double x2 = s2 * (p2[i].x - cx2), y2 = s2 * (p2[i].y - cy2);
            A[k][0] = x2 * x1; A[k][1] = x2 * y1; A[k][2] = x2;
            A[k][3] = y2 * x1; A[k][4] = y2 * y1; A[k][5] = y2;
            A[k][6] = x1;      A[k][7] = y1;      A[k][8] = 1.0;
        }
        if (nullSpaceGE9(A, 8, &nv, 1) < 1) return {};
    } else {
        double ata[81] = {};
        for (int i : idx) {
            const double x1 = s1 * (p1[i].x - cx1), y1 = s1 * (p1[i].y - cy1);
            const double x2 = s2 * (p2[i].x - cx2), y2 = s2 * (p2[i].y - cy2);
            const double r[9] = {x2 * x1, x2 * y1, x2, y2 * x1, y2 * y1, y2, x1, y1, 1.0};
            for (int a = 0; a < 9; a++)
                for (int b = a; b < 9; b++) ata[a * 9 + b] += r[a] * r[b];
        }
        nullVectorAtA9(ata, nv);
    }
    Mat3 Fn;
    for (int i = 0; i < 9; i++) Fn[i] = nv[i];
    Fn = enforceRank2(Fn);
    // denormalize: F = T2^T Fn T1
    Mat3 F = mul(mul(transpose(T2), Fn), T1);
    return {F};
}

// Real roots of a cubic c3 x^3 + c2 x^2 + c1 x + c0 into roots[0..2].
inline int solveCubicRealArr(double c3, double c2, double c1, double c0, double roots[3]) {
    int count = 0;
    if (std::fabs(c3) < 1e-14) {  // quadratic
        double a = c2, b = c1, c = c0;
        if (std::fabs(a) < 1e-14) {
            if (std::fabs(b) > 1e-14) roots[count++] = -c / b;
            return count;
        }
        double disc = b * b - 4 * a * c;
        if (disc >= 0) {
            double sq = std::sqrt(disc);
            roots[count++] = (-b + sq) / (2 * a);
            roots[count++] = (-b - sq) / (2 * a);
        }
        return count;
    }
    // normalize to x^3 + a x^2 + b x + c
    double a = c2 / c3, b = c1 / c3, c = c0 / c3;
    double q = (a * a - 3 * b) / 9.0;
    double r = (2 * a * a * a - 9 * a * b + 27 * c) / 54.0;
    double q3 = q * q * q;
    if (r * r < q3) {
        double theta = std::acos(std::max(-1.0, std::min(1.0, r / std::sqrt(q3))));
        double m = -2 * std::sqrt(q);
        roots[count++] = m * std::cos(theta / 3) - a / 3;
        roots[count++] = m * std::cos((theta + 2 * M_PI) / 3) - a / 3;
        roots[count++] = m * std::cos((theta - 2 * M_PI) / 3) - a / 3;
    } else {
        double e = std::cbrt(std::fabs(r) + std::sqrt(r * r - q3));
        if (r > 0) e = -e;
        double f = (std::fabs(e) < 1e-300) ? 0.0 : q / e;
        roots[count++] = (e + f) - a / 3;
    }
    return count;
}

// Real roots of a cubic c3 x^3 + c2 x^2 + c1 x + c0 (returns 1..3 roots).
inline std::vector<double> solveCubicReal(double c3, double c2, double c1, double c0) {
    double r[3];
    int n = solveCubicRealArr(c3, c2, c1, c0, r);
    return std::vector<double>(r, r + n);
}

inline SmallVec<Mat3, 3> estimateFundamental7Fast(const std::vector<Vec2>& p1,
                                                  const std::vector<Vec2>& p2,
                                                  const std::vector<int>& idx) {
    SmallVec<Mat3, 3> out;
    if (idx.size() != 7) return out;
    Vec2 a[7], b[7];
    Mat3 T1 = hartleyNormalizeFixed<7>(p1, idx.data(), a);
    Mat3 T2 = hartleyNormalizeFixed<7>(p2, idx.data(), b);
    double A[7][9];
    for (int i = 0; i < 7; i++) {
        double x1 = a[i].x, y1 = a[i].y, x2 = b[i].x, y2 = b[i].y;
        A[i][0] = x2 * x1; A[i][1] = x2 * y1; A[i][2] = x2;
        A[i][3] = y2 * x1; A[i][4] = y2 * y1; A[i][5] = y2;
        A[i][6] = x1;      A[i][7] = y1;      A[i][8] = 1.0;
    }
    double nv[2][9];
    if (nullSpaceGE9(A, 7, nv, 2) < 2) return out;
    Mat3 F1, F2, Fm;
    for (int i = 0; i < 9; i++) { F1[i] = nv[0][i]; F2[i] = nv[1][i]; }
    const double d0 = det3(F2), d1 = det3(F1);
    for (int i = 0; i < 9; i++) Fm[i] = 2.0 * F1[i] - F2[i];
    const double d2 = det3(Fm);
    for (int i = 0; i < 9; i++) Fm[i] = 2.0 * F2[i] - F1[i];
    const double dm1 = det3(Fm);
    double c0 = d0;
    double c3 = (d2 - 3 * d1 + 3 * d0 - dm1) / 6.0;
    double c2 = (d1 + dm1 - 2 * d0) / 2.0;
    double c1 = d1 - d0 - c2 - c3;
    double roots[3];
    int nr = solveCubicRealArr(c3, c2, c1, c0, roots);
    const Mat3 T2t = transpose(T2);
    for (int k = 0; k < nr; k++) {
        double al = roots[k];
        Mat3 Fn;
        for (int i = 0; i < 9; i++) Fn[i] = al * F1[i] + (1.0 - al) * F2[i];
        out.push_back(mul(mul(T2t, Fn), T1));
    }
    return out;
}

inline std::vector<Mat3> estimateFundamental7(const std::vector<Vec2>& p1,
                                              const std::vector<Vec2>& p2,
                                              const std::vector<int>& idx) {
    auto res = estimateFundamental7Fast(p1, p2, idx);
    return std::vector<Mat3>(res.begin(), res.end());
}

// ---- the same algebra on unit bearings (D45) ----------------------------
//
// The epipolar constraint b2^T E b1 = 0 holds for *viewing rays*, and only
// coincides with x2^T F x1 = 0 on pixels when the lens is a pinhole. A fisheye
// keypoint 100 deg off axis has no pinhole pixel at all, so a pixel-space F
// cannot explain it and verification silently throws those correspondences
// away (docs/notes/sfm-design.md D45). Given a camera model we can hand the same
// linear algebra unit bearings instead and get geometry that is valid over the
// whole field of view.
//
// What is estimated is a general rank-2 3x3, not a metric essential matrix:
// exactly the uncalibrated F story, one coordinate system down. That costs two
// spurious degrees of freedom and buys tolerance to an imperfect focal prior,
// which at verification time we certainly have. `projectToEssential` imposes
// the missing constraint later, where the prior has been refined.

inline std::vector<double> epipolarMatrix3(const std::vector<Vec3>& a, const std::vector<Vec3>& b) {
    size_t n = a.size();
    std::vector<double> A(n * 9);
    for (size_t i = 0; i < n; i++) {
        const Vec3& p = a[i];
        const Vec3& q = b[i];
        double* r = &A[i * 9];
        r[0] = q.x * p.x; r[1] = q.x * p.y; r[2] = q.x * p.z;
        r[3] = q.y * p.x; r[4] = q.y * p.y; r[5] = q.y * p.z;
        r[6] = q.z * p.x; r[7] = q.z * p.y; r[8] = q.z * p.z;
    }
    return A;
}

// Unit bearings need no Hartley normalization: they already have norm 1 and
// span the sphere, so the constraint matrix is well conditioned by
// construction. (Normalizing them like image points would move them off the
// sphere and break the geometry.)
inline std::vector<Mat3> estimateEpipolar8Bearing(const std::vector<Vec3>& b1,
                                                  const std::vector<Vec3>& b2,
                                                  const std::vector<int>& idx) {
    const size_t n = idx.size();
    if (n < 8) return {};
    double nv[9];
    if (n == 8) {
        double A[8][9];
        for (int k = 0; k < 8; k++) {
            const Vec3& p = b1[idx[k]];
            const Vec3& q = b2[idx[k]];
            A[k][0] = q.x * p.x; A[k][1] = q.x * p.y; A[k][2] = q.x * p.z;
            A[k][3] = q.y * p.x; A[k][4] = q.y * p.y; A[k][5] = q.y * p.z;
            A[k][6] = q.z * p.x; A[k][7] = q.z * p.y; A[k][8] = q.z * p.z;
        }
        if (nullSpaceGE9(A, 8, &nv, 1) < 1) return {};
    } else {
        double ata[81] = {};
        for (int i : idx) {
            const Vec3& p = b1[i];
            const Vec3& q = b2[i];
            const double r[9] = {q.x * p.x, q.x * p.y, q.x * p.z,
                                 q.y * p.x, q.y * p.y, q.y * p.z,
                                 q.z * p.x, q.z * p.y, q.z * p.z};
            for (int a = 0; a < 9; a++)
                for (int b = a; b < 9; b++) ata[a * 9 + b] += r[a] * r[b];
        }
        nullVectorAtA9(ata, nv);
    }
    Mat3 E;
    for (int i = 0; i < 9; i++) E[i] = nv[i];
    return {enforceRank2(E)};
}

inline SmallVec<Mat3, 3> estimateEpipolar7BearingFast(const std::vector<Vec3>& b1,
                                                      const std::vector<Vec3>& b2,
                                                      const std::vector<int>& idx) {
    SmallVec<Mat3, 3> out;
    if (idx.size() != 7) return out;
    double A[7][9];
    for (int k = 0; k < 7; k++) {
        const Vec3& p = b1[idx[k]];
        const Vec3& q = b2[idx[k]];
        A[k][0] = q.x * p.x; A[k][1] = q.x * p.y; A[k][2] = q.x * p.z;
        A[k][3] = q.y * p.x; A[k][4] = q.y * p.y; A[k][5] = q.y * p.z;
        A[k][6] = q.z * p.x; A[k][7] = q.z * p.y; A[k][8] = q.z * p.z;
    }
    double nv[2][9];
    if (nullSpaceGE9(A, 7, nv, 2) < 2) return out;
    Mat3 E1, E2, Em;
    for (int i = 0; i < 9; i++) { E1[i] = nv[0][i]; E2[i] = nv[1][i]; }
    const double d0 = det3(E2), d1 = det3(E1);
    for (int i = 0; i < 9; i++) Em[i] = 2.0 * E1[i] - E2[i];
    const double d2 = det3(Em);
    for (int i = 0; i < 9; i++) Em[i] = 2.0 * E2[i] - E1[i];
    const double dm1 = det3(Em);
    double c0 = d0;
    double c3 = (d2 - 3 * d1 + 3 * d0 - dm1) / 6.0;
    double c2 = (d1 + dm1 - 2 * d0) / 2.0;
    double c1 = d1 - d0 - c2 - c3;
    double roots[3];
    int nr = solveCubicRealArr(c3, c2, c1, c0, roots);
    for (int k = 0; k < nr; k++) {
        double al = roots[k];
        Mat3 E;
        for (int i = 0; i < 9; i++) E[i] = al * E1[i] + (1.0 - al) * E2[i];
        out.push_back(E);
    }
    return out;
}

inline std::vector<Mat3> estimateEpipolar7Bearing(const std::vector<Vec3>& b1,
                                                  const std::vector<Vec3>& b2,
                                                  const std::vector<int>& idx) {
    auto res = estimateEpipolar7BearingFast(b1, b2, idx);
    return std::vector<Mat3>(res.begin(), res.end());
}

// Nearest essential matrix: singular values (1,1,0). Valid to apply once the
// bearings are trusted -- it is the constraint the 7-point fit above omits.
inline Mat3 projectToEssential(const Mat3& E) {
    Svd3 s = svd3(E);
    double m = 0.5 * (s.s.x + s.s.y);
    Mat3 D = {m, 0, 0, 0, m, 0, 0, 0, 0};
    return mul(mul(s.U, D), transpose(s.V));
}

// Squared-radian Sampson error in each bearing's tangent plane, valid for sideways rays.
inline double sampsonSqBearing(const Mat3& E, const Mat3& Et, const Vec3& b1, const Vec3& b2) {
    Vec3 Eb1 = mul(E, b1);
    Vec3 Etb2 = mul(Et, b2);
    double num = b2.dot(Eb1);
    // project each gradient onto the tangent plane of its own bearing
    Vec3 g1 = Etb2 - b1 * b1.dot(Etb2);
    Vec3 g2 = Eb1 - b2 * b2.dot(Eb1);
    double den = g1.dot(g1) + g2.dot(g2);
    if (den < 1e-30) return 1e30;
    return num * num / den;
}

inline double sampsonSqBearing(const Mat3& E, const Vec3& b1, const Vec3& b2) {
    return sampsonSqBearing(E, transpose(E), b1, b2);
}

// Squared Sampson distance for correspondence a (image 1) <-> b (image 2).
inline double sampsonSq(const Mat3& F, const Mat3& Ft, const Vec2& a, const Vec2& b) {
    Vec3 x1 = {a.x, a.y, 1}, x2 = {b.x, b.y, 1};
    Vec3 Fx1 = mul(F, x1);
    Vec3 Ftx2 = mul(Ft, x2);
    double num = x2.dot(Fx1);
    double den = Fx1.x * Fx1.x + Fx1.y * Fx1.y + Ftx2.x * Ftx2.x + Ftx2.y * Ftx2.y;
    if (den < 1e-30) return 1e30;
    return num * num / den;
}

inline double sampsonSq(const Mat3& F, const Vec2& a, const Vec2& b) {
    return sampsonSq(F, transpose(F), a, b);
}

}  // namespace sfm
