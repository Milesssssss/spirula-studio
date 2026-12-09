// Apple Accelerate BLAS/LAPACK wrappers for DenseSpd. Kept out of CpuDense.h
// because <Accelerate/Accelerate.h> pulls in legacy QuickDraw headers that
// collide with core/ColorBasis.h's ColorSpec.
#if defined(SS_HAVE_ACCELERATE) && SS_HAVE_ACCELERATE
#ifndef ACCELERATE_NEW_LAPACK
#define ACCELERATE_NEW_LAPACK
#endif
#include <Accelerate/Accelerate.h>

#include <cstdint>

namespace bacpu {
namespace detail {

bool blasAvailable() {
    if (__builtin_available(macOS 13.3, *)) return true;
    return false;
}

int blasPotrfUpper(uint32_t m, double* a, uint32_t lda) {
    if (__builtin_available(macOS 13.3, *)) {
        __LAPACK_int M = (__LAPACK_int)m, LDA = (__LAPACK_int)lda, info = 0;
        char uplo = 'U';
        dpotrf_(&uplo, &M, a, &LDA, &info);
        return (int)info;
    }
    return -1;
}

void blasPotrsUpper(uint32_t n, double* a, double* b) {
    if (__builtin_available(macOS 13.3, *)) {
        __LAPACK_int N = (__LAPACK_int)n, one = 1, info = 0;
        char uplo = 'U';
        dpotrs_(&uplo, &N, &one, a, &N, b, &N, &info);
    }
}

void blasTrsmLowerRightT(uint32_t m, uint32_t n, const double* a, uint32_t lda,
                         double* b, uint32_t ldb) {
    if (__builtin_available(macOS 13.3, *)) {
        cblas_dtrsm(CblasRowMajor, CblasRight, CblasLower, CblasTrans, CblasNonUnit,
                    (int)m, (int)n, 1.0, a, (int)lda, b, (int)ldb);
    }
}

void blasSyrkLowerSub(uint32_t n, uint32_t k, const double* a, uint32_t lda,
                      double* c, uint32_t ldc) {
    if (__builtin_available(macOS 13.3, *)) {
        cblas_dsyrk(CblasRowMajor, CblasLower, CblasNoTrans, (int)n, (int)k,
                    -1.0, a, (int)lda, 1.0, c, (int)ldc);
    }
}

void blasGemmNtSub(uint32_t m, uint32_t n, uint32_t k, const double* a, uint32_t lda,
                   const double* b, uint32_t ldb, double* c, uint32_t ldc) {
    if (__builtin_available(macOS 13.3, *)) {
        cblas_dgemm(CblasRowMajor, CblasNoTrans, CblasTrans, (int)m, (int)n, (int)k,
                    -1.0, a, (int)lda, b, (int)ldb, 1.0, c, (int)ldc);
    }
}

}  // namespace detail
}  // namespace bacpu
#endif
