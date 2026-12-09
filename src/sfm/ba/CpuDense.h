// Dense SPD solver for the reduced camera system on the host, in place on the
// same packed lower triangle the GPU path uses (row r starts at r(r+1)/2).
//
// That layout has a per-row stride, so the trailing update copies the current
// block column out to a contiguous panel once per step -- 4n^2 bytes over the
// factorization against n^3/3 flops -- and both operands of every tile update
// are then unit-stride.
#pragma once

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <vector>

#if defined(_M_X64) && defined(_MSC_VER) && !defined(_M_ARM64EC) && !defined(__FMA__)
#include <intrin.h>
#endif

#include "core/Env.h"
#include "sfm/ba/CpuParallel.h"

namespace bacpu {

#if defined(SS_HAVE_ACCELERATE) && SS_HAVE_ACCELERATE
namespace detail {
bool blasAvailable();
int blasPotrfUpper(uint32_t m, double* a, uint32_t lda);
void blasPotrsUpper(uint32_t n, double* a, double* b);
void blasTrsmLowerRightT(uint32_t m, uint32_t n, const double* a, uint32_t lda,
                         double* b, uint32_t ldb);
void blasSyrkLowerSub(uint32_t n, uint32_t k, const double* a, uint32_t lda,
                      double* c, uint32_t ldc);
void blasGemmNtSub(uint32_t m, uint32_t n, uint32_t k, const double* a, uint32_t lda,
                   const double* b, uint32_t ldb, double* c, uint32_t ldc);
}  // namespace detail
#endif

class DenseSpd {
public:
    static constexpr uint32_t kBlock = 48;

    void init(uint32_t n) {
        n_ = n;
        a_.assign(elems(n), 0.0);
        panel_.resize((size_t)n * kBlock);
        panelT_.resize((size_t)n * kBlock);
        diag_.resize((size_t)kBlock * kBlock);
#if defined(SS_HAVE_ACCELERATE) && SS_HAVE_ACCELERATE
        sq_valid_ = false;
#endif
    }
    void release() {
        a_ = std::vector<double>();
        panel_ = std::vector<double>();
        panelT_ = std::vector<double>();
        diag_ = std::vector<double>();
#if defined(SS_HAVE_ACCELERATE) && SS_HAVE_ACCELERATE
        sq_ = std::vector<double>();
        sq_valid_ = false;
#endif
    }

    static uint64_t elems(uint32_t n) { return (uint64_t)n * (n + 1) / 2; }
    static uint64_t rowOff(uint32_t r) { return (uint64_t)r * (r + 1) / 2; }
    bool allocated() const { return !a_.empty(); }
    size_t bytes() const {
        size_t cap = a_.capacity() + panel_.capacity() + panelT_.capacity() + diag_.capacity();
#if defined(SS_HAVE_ACCELERATE) && SS_HAVE_ACCELERATE
        cap += sq_.capacity();
#endif
        return cap * 8;
    }
    double* row(uint32_t r) { return a_.data() + rowOff(r); }
    const double* row(uint32_t r) const { return a_.data() + rowOff(r); }
    const std::vector<double>& data() const { return a_; }

    void zero(Pool& pool, int nthreads) {
#if defined(SS_HAVE_ACCELERATE) && SS_HAVE_ACCELERATE
        sq_valid_ = false;
#endif
        const uint64_t n = a_.size();
        const int nt = taskCount((int64_t)n, 1 << 22, nthreads);
        pool.run(nt, nthreads, [&](int t, int) {
            int64_t lo, hi;
            taskRange((int64_t)n, nt, t, lo, hi);
            if (hi > lo) std::memset(a_.data() + lo, 0, (size_t)(hi - lo) * sizeof(double));
        });
    }

    // Factor in place, then solve L L^T x = g leaving x in g.
    void factorSolve(double* g, Pool& pool, int nthreads) {
        factor(pool, nthreads);
        solveInPlace(g, pool, nthreads);
    }
    void solve(double* g, Pool& pool, int nthreads) { solveInPlace(g, pool, nthreads); }

    // With `diag`, a pivot under `rel` of its row's diag entry is replaced by
    // that entry (cholesky.slang's pivot(), for the coarse matrix).
    void factor(Pool& pool, int nthreads, const double* diag = nullptr, double rel = 0) {
        diag_in_ = diag;
        rel_ = rel;
#if defined(SS_HAVE_ACCELERATE) && SS_HAVE_ACCELERATE
        sq_valid_ = false;
        if (n_ >= 96u && n_ <= 6144u && detail::blasAvailable() &&
            !spirula::env_on("SFM_BA_NO_BLAS")) {
            factorAccelerate(pool, nthreads);
            return;
        }
#endif
        const uint32_t nb = (n_ + kBlock - 1) / kBlock;
#if (defined(_M_X64) || defined(__x86_64__)) && !defined(_M_ARM64EC) && !defined(__FMA__)
        const bool avx = !diag && n_ >= 3 * kBlock && hasAvx();
#else
        constexpr bool avx = false;
#endif
        for (uint32_t k = 0; k < nb; k++) {
            const uint32_t base = k * kBlock;
            const uint32_t m = std::min(kBlock, n_ - base);
            factorDiag(base, m);
            const uint32_t rest = n_ - base - m;
            if (!rest) break;

            for (uint32_t r = 0; r < m; r++)
                std::memcpy(&diag_[(size_t)r * m], row(base + r) + base, (r + 1) * sizeof(double));

            const uint32_t rbase = base + m;
            {
                const int nt = taskCount(rest, 64, nthreads);
                pool.run(nt, nthreads, [&](int t, int) {
                    int64_t lo, hi;
                    taskRange(rest, nt, t, lo, hi);
                    for (int64_t i = lo; i < hi; i++) trsmRow(row((uint32_t)(rbase + i)) + base, m);
                });
            }

            const uint32_t tb = (rest + kBlock - 1) / kBlock;
            {
                const int nt = taskCount(rest, 64, nthreads);
                pool.run(nt, nthreads, [&](int t, int) {
                    int64_t lo, hi;
                    taskRange(rest, nt, t, lo, hi);
                    for (int64_t i = lo; i < hi; i++)
                        std::memcpy(&panel_[(size_t)i * m], row((uint32_t)(rbase + i)) + base,
                                    m * sizeof(double));
                });
                pool.run((int)tb, nthreads, [&](int j, int) {
                    const uint32_t c0 = (uint32_t)j * kBlock;
                    const uint32_t nc = std::min(kBlock, rest - c0);
                    double* bt = &panelT_[(size_t)j * kBlock * kBlock];
                    for (uint32_t mm = 0; mm < m; mm++)
                        for (uint32_t c = 0; c < nc; c++)
                            bt[(size_t)mm * kBlock + c] = panel_[(size_t)(c0 + c) * m + mm];
                });
            }

            const int ntiles = (int)(tb * (tb + 1) / 2);
            pool.run(ntiles, nthreads, [&](int t, int) {
                uint32_t i = (uint32_t)((std::sqrt(8.0 * t + 1.0) - 1.0) * 0.5);
                while ((uint64_t)(i + 1) * (i + 2) / 2 <= (uint64_t)t) i++;
                while ((uint64_t)i * (i + 1) / 2 > (uint64_t)t) i--;
                const uint32_t j = (uint32_t)(t - (int)(i * (i + 1) / 2));
                updateTile(rbase, i, j, m, rest, avx);
            });
        }
    }

private:
#if (defined(_M_X64) || defined(__x86_64__)) && !defined(_M_ARM64EC) && !defined(__FMA__)
    static bool hasAvx() {
        static const bool supported = [] {
            if (spirula::env_on("SFM_BA_NO_AVX")) return false;
#if defined(_MSC_VER)
            int info[4];
            __cpuid(info, 1);
            constexpr int avxAndOsxsave = (1 << 28) | (1 << 27);
            return (info[2] & avxAndOsxsave) == avxAndOsxsave && (_xgetbv(0) & 6) == 6;
#else
            return __builtin_cpu_supports("avx") != 0;
#endif
        }();
        return supported;
    }

    static void updateFullTileAvx(const double* A, const double* Bt, double* C, uint32_t gi);
#endif

    // Right-looking factorization of one diagonal block, guarded exactly as
    // chol_diag in sfm/shaders/ba/cholesky.slang.
    void factorDiag(uint32_t base, uint32_t m) {
        for (uint32_t j = 0; j < m; j++) {
            double* Rj = row(base + j) + base;
            double d;
            if (!diag_in_)
                d = std::sqrt(Rj[j] > 1e-30 ? Rj[j] : 1e-30);
            else
                d = std::sqrt(Rj[j] > rel_ * diag_in_[base + j] ? Rj[j]
                                                                 : std::max(diag_in_[base + j], 1e-30));
            Rj[j] = d;
            const double inv = 1.0 / d;
            for (uint32_t r = j + 1; r < m; r++) {
                double* Rr = row(base + r) + base;
                double f = Rr[j] * inv;
                Rr[j] = f;
                for (uint32_t c = j + 1; c <= r; c++) Rr[c] -= f * row(base + c)[base + j];
            }
        }
    }

    // One row of L_ik = A_ik L_kk^-T.
    void trsmRow(double* a, uint32_t m) {
        for (uint32_t j = 0; j < m; j++) {
            const double* Lj = &diag_[(size_t)j * m];
            double v = a[j];
            for (uint32_t mm = 0; mm < j; mm++) v -= a[mm] * Lj[mm];
            a[j] = v / Lj[j];
        }
    }

    // A_ij -= L_ik L_jk^T for one tile of the trailing submatrix.
    void updateTile(uint32_t rbase, uint32_t i, uint32_t j, uint32_t m, uint32_t rest,
                    [[maybe_unused]] bool avx) {
        const uint32_t r0 = i * kBlock, c0 = j * kBlock;
        const uint32_t mr = std::min(kBlock, rest - r0), nc = std::min(kBlock, rest - c0);
        const double* A = &panel_[(size_t)r0 * m];
        const double* Bt = &panelT_[(size_t)j * kBlock * kBlock];
        const uint32_t gi = rbase + r0, gj = rbase + c0;

        if (i == j) {  // symmetric: lower triangle of the tile only
            for (uint32_t r = 0; r < mr; r++) {
                double* C = row(gi + r) + gj;
                const double* Ar = A + (size_t)r * m;
                for (uint32_t c = 0; c <= r; c++) {
                    const double* Ac = A + (size_t)c * m;
                    double acc = 0;
                    for (uint32_t mm = 0; mm < m; mm++) acc += Ar[mm] * Ac[mm];
                    C[c] -= acc;
                }
            }
            return;
        }

#if (defined(_M_X64) || defined(__x86_64__)) && !defined(_M_ARM64EC) && !defined(__FMA__)
        if (avx && mr == kBlock && nc == kBlock) {
            updateFullTileAvx(A, Bt, row(gi) + gj, gi);
            return;
        }
#endif

        // 2x8 was the fastest portable tile in the n=6102 sweep.
        constexpr uint32_t MR = 2, NR = 8;
        uint32_t r = 0;
        for (; r + MR <= mr; r += MR) {
            const double* A0 = A + (size_t)r * m;
            uint32_t c = 0;
            for (; c + NR <= nc; c += NR) {
                double acc[MR][NR] = {};
                for (uint32_t mm = 0; mm < m; mm++) {
                    const double* b = Bt + (size_t)mm * kBlock + c;
                    for (uint32_t p = 0; p < MR; p++) {
                        const double a = A0[p * m + mm];
                        for (uint32_t q = 0; q < NR; q++) acc[p][q] += a * b[q];
                    }
                }
                for (uint32_t p = 0; p < MR; p++) {
                    double* C = row(gi + r + p) + gj;
                    for (uint32_t q = 0; q < NR; q++) C[c + q] -= acc[p][q];
                }
            }
            for (; c < nc; c++) {
                const double* Bc = &panel_[(size_t)(c0 + c) * m];
                for (uint32_t p = 0; p < MR; p++) {
                    double a = 0;
                    for (uint32_t mm = 0; mm < m; mm++) a += A0[p * m + mm] * Bc[mm];
                    row(gi + r + p)[gj + c] -= a;
                }
            }
        }
        for (; r < mr; r++) {
            const double* Ar = A + (size_t)r * m;
            double* C = row(gi + r) + gj;
            for (uint32_t c = 0; c < nc; c++) {
                const double* Bc = &panel_[(size_t)(c0 + c) * m];
                double acc = 0;
                for (uint32_t mm = 0; mm < m; mm++) acc += Ar[mm] * Bc[mm];
                C[c] -= acc;
            }
        }
    }

    void solveInPlace(double* g, Pool& pool, int nthreads) {
#if defined(SS_HAVE_ACCELERATE) && SS_HAVE_ACCELERATE
        if (sq_valid_) {
            detail::blasPotrsUpper(n_, sq_.data(), g);
            return;
        }
#endif
        const uint32_t nb = (n_ + kBlock - 1) / kBlock;
        for (uint32_t k = 0; k < nb; k++) {
            const uint32_t base = k * kBlock, m = std::min(kBlock, n_ - base);
            for (uint32_t r = 0; r < m; r++) {
                const double* L = row(base + r) + base;
                double v = g[base + r];
                for (uint32_t j = 0; j < r; j++) v -= L[j] * g[base + j];
                g[base + r] = v / L[r];
            }
            const uint32_t rest = n_ - base - m;
            if (!rest) continue;
            const int nt = taskCount(rest, 256, nthreads);
            pool.run(nt, nthreads, [&](int t, int) {
                int64_t lo, hi;
                taskRange(rest, nt, t, lo, hi);
                for (int64_t i = lo; i < hi; i++) {
                    const double* L = row((uint32_t)(base + m + i)) + base;
                    double acc = 0;
                    for (uint32_t j = 0; j < m; j++) acc += L[j] * g[base + j];
                    g[base + m + i] -= acc;
                }
            });
        }
        for (int kk = (int)nb - 1; kk >= 0; kk--) {
            const uint32_t base = (uint32_t)kk * kBlock, m = std::min(kBlock, n_ - base);
            for (int r = (int)m - 1; r >= 0; r--) {
                double v = g[base + r];
                for (uint32_t j = (uint32_t)r + 1; j < m; j++)
                    v -= row(base + j)[base + r] * g[base + j];
                g[base + r] = v / row(base + r)[base + r];
            }
            if (!base) continue;
            const int nt = taskCount(base, 256, nthreads);
            pool.run(nt, nthreads, [&](int t, int) {
                int64_t lo, hi;
                taskRange(base, nt, t, lo, hi);
                for (uint32_t j = 0; j < m; j++) {
                    const double* L = row(base + j);
                    const double x = g[base + j];
                    for (int64_t i = lo; i < hi; i++) g[i] -= L[i] * x;
                }
            });
        }
    }

    std::vector<double> a_, panel_, panelT_, diag_;
#if defined(SS_HAVE_ACCELERATE) && SS_HAVE_ACCELERATE
    std::vector<double> sq_;
    bool sq_valid_ = false;

    // Multi-core Apple Accelerate AMX Cholesky (dpotrf_) with guarded fallback
    // for near-singular matrices and coarse preconditioner diagonal floors.
    void factorAccelerate(Pool& pool, int nthreads) {
        const uint32_t n = n_;
        sq_.resize((size_t)n * n);
        const int nt = taskCount((int64_t)n, 64, nthreads);
        auto unpack = [&] {
            pool.run(nt, nthreads, [&](int t, int) {
                int64_t lo, hi;
                taskRange((int64_t)n, nt, t, lo, hi);
                for (int64_t r = lo; r < hi; ++r)
                    std::memcpy(sq_.data() + (size_t)r * n, row((uint32_t)r),
                                (size_t)(r + 1) * sizeof(double));
            });
        };
        unpack();

        if (!diag_in_ && n <= 900u) {
            if (detail::blasPotrfUpper(n, sq_.data(), n) == 0) {
                sq_valid_ = true;
                return;
            }
            // Degenerate pivot: restore and run pivot-guarded blocked Cholesky.
            unpack();
        }

        constexpr uint32_t kBlasBlk = 256u;
        for (uint32_t base = 0; base < n; base += kBlasBlk) {
            const uint32_t m = std::min(kBlasBlk, n - base);
            bool diag_done = false;
            if (!diag_in_) {
                // Save updated diagonal block so a non-SPD pivot falls back cleanly.
                diag_.resize((size_t)m * m);
                for (uint32_t r = 0; r < m; ++r)
                    std::memcpy(&diag_[(size_t)r * m],
                                sq_.data() + (size_t)(base + r) * n + base,
                                (r + 1) * sizeof(double));
                diag_done = detail::blasPotrfUpper(m, sq_.data() + (size_t)base * n + base, n) == 0;
                if (!diag_done) {
                    for (uint32_t r = 0; r < m; ++r)
                        std::memcpy(sq_.data() + (size_t)(base + r) * n + base,
                                    &diag_[(size_t)r * m], (r + 1) * sizeof(double));
                }
            }
            if (!diag_done) {
                for (uint32_t j = 0; j < m; ++j) {
                    double* Rj = sq_.data() + (size_t)(base + j) * n + base;
                    const double d = !diag_in_
                                         ? std::sqrt(Rj[j] > 1e-30 ? Rj[j] : 1e-30)
                                         : std::sqrt(Rj[j] > rel_ * diag_in_[base + j]
                                                         ? Rj[j]
                                                         : std::max(diag_in_[base + j], 1e-30));
                    Rj[j] = d;
                    const double inv = 1.0 / d;
                    for (uint32_t r = j + 1; r < m; ++r) {
                        double* Rr = sq_.data() + (size_t)(base + r) * n + base;
                        const double f = Rr[j] * inv;
                        Rr[j] = f;
                        for (uint32_t c = j + 1; c <= r; ++c)
                            Rr[c] -= f * sq_[(size_t)(base + c) * n + base + j];
                    }
                }
            }
            const uint32_t rest = n - base - m;
            if (!rest) break;
            const uint32_t rbase = base + m;
            double* Lkk = sq_.data() + (size_t)base * n + base;
            double* Lpanel = sq_.data() + (size_t)rbase * n + base;
            const uint32_t tb = (rest + kBlasBlk - 1u) / kBlasBlk;
            pool.run((int)tb, nthreads, [&](int bi, int) {
                const uint32_t r0 = (uint32_t)bi * kBlasBlk;
                const uint32_t mr = std::min(kBlasBlk, rest - r0);
                detail::blasTrsmLowerRightT(mr, m, Lkk, n, Lpanel + (size_t)r0 * n, n);
            });
            const int ntiles = (int)(tb * (tb + 1u) / 2u);
            pool.run(ntiles, nthreads, [&](int t, int) {
                uint32_t bi = (uint32_t)((std::sqrt(8.0 * t + 1.0) - 1.0) * 0.5);
                while ((uint64_t)(bi + 1) * (bi + 2) / 2 <= (uint64_t)t) bi++;
                while ((uint64_t)bi * (bi + 1) / 2 > (uint64_t)t) bi--;
                const uint32_t bj = (uint32_t)(t - (int)(bi * (bi + 1) / 2));
                const uint32_t r0 = bi * kBlasBlk, c0 = bj * kBlasBlk;
                const uint32_t mr = std::min(kBlasBlk, rest - r0);
                const uint32_t nc = std::min(kBlasBlk, rest - c0);
                double* C = sq_.data() + (size_t)(rbase + r0) * n + (rbase + c0);
                const double* A = Lpanel + (size_t)r0 * n;
                if (bi == bj) {
                    detail::blasSyrkLowerSub(mr, m, A, n, C, n);
                } else {
                    const double* B = Lpanel + (size_t)c0 * n;
                    detail::blasGemmNtSub(mr, nc, m, A, n, B, n, C, n);
                }
            });
        }
        sq_valid_ = true;
    }
#endif
    const double* diag_in_ = nullptr;
    double rel_ = 0;
    uint32_t n_ = 0;
};

}  // namespace bacpu
