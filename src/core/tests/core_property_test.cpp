// Property-based tests for core host math, codecs, geometry, and checkpoint
// adaptation. Covers historical bugs and invariants in Tensor.h, AabbQuant.cuh,
// DistanceTransform.h, HalfFloat.h, ColorSpace.h, CameraModel.h,
// SphericalBeta.h, and Adapt.cpp.

#include "checkpoint/Adapt.h"
#include "core/AabbQuant.cuh"
#include "core/CameraModel.h"
#include "core/CheckpointIO.h"
#include "core/ColorSpace.h"
#include "core/DistanceTransform.h"
#include "core/HalfFloat.h"
#include "core/SphericalBeta.h"
#include "core/Tensor.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <limits>
#include <random>
#include <sstream>
#include <string>
#include <unordered_map>
#include <unordered_set>
#include <vector>

namespace {

int g_failures = 0;

void check(bool ok, const std::string& name) {
    std::printf("%s %s\n", ok ? "ok  " : "FAIL", name.c_str());
    if (!ok) ++g_failures;
}

template <int BITS>
bool test_qadam_props(std::mt19937& rng) {
    using Q = QuantizedAdamState<BITS, 256>;
    std::vector<uint8_t> zero_packed((size_t)(256 * Q::kBytesPerCell), 0u);
    float4 zero_mm{0.f, 0.f, 0.f, 0.f};
    for (int i = 0; i < 256; ++i) {
        float2 us = Q::decode_us(zero_packed.data(), i, zero_mm);
        float2 g = Q::decode_g1g2(zero_packed.data(), i, zero_mm);
        if (us.x != 0.f || us.y != 0.f || g.x != 0.f || g.y != 0.f) return false;
    }

    // Non-finite bounds must decode cleanly to 0.0f.
    const float inf = std::numeric_limits<float>::infinity();
    const float nan = std::numeric_limits<float>::quiet_NaN();
    const float bad[] = {inf, -inf, nan};
    std::vector<uint8_t> ones_packed((size_t)(16 * Q::kBytesPerCell), 0xffu);
    for (float b : bad) {
        if (q_finite(b)) return false;
        float4 mm1{b, 1.f, 0.f, 1.f};
        float4 mm2{0.f, 1.f, b, 1.f};
        float2 r1 = Q::decode_us(ones_packed.data(), 3, mm1);
        float2 r2 = Q::decode_us(ones_packed.data(), 3, mm2);
        if (r1.x != 0.f || !std::isfinite(r1.y)) return false;
        if (!std::isfinite(r2.x) || r2.y != 0.f) return false;
    }

    std::uniform_real_distribution<float> dist_u(-10.f, 10.f);
    std::uniform_real_distribution<float> dist_e(-18.f, 6.f);
    for (int trial = 0; trial < 32; ++trial) {
        float u_in[256], s_in[256];
        float4 mm{1e30f, -1e30f, 1e30f, -1e30f};
        for (int i = 0; i < 256; ++i) {
            float g1 = (trial == 0) ? 0.5f : dist_u(rng);
            float g2 = (trial == 0) ? 1e-4f
                                    : (i == 0 ? 0.f : std::pow(10.f, dist_e(rng)));
            float2 us = Q::g1g2_to_us(g1, g2);
            u_in[i] = us.x;
            s_in[i] = us.y;
            mm.x = std::min(mm.x, us.x);
            mm.y = std::max(mm.y, us.x);
            mm.z = std::min(mm.z, us.y);
            mm.w = std::max(mm.w, us.y);
        }
        std::vector<uint8_t> packed((size_t)(256 * Q::kBytesPerCell), 0u);
        for (int i = 0; i < 256; ++i) {
            Q::encode_us(packed.data(), i, u_in[i], s_in[i], mm);
            if constexpr (BITS == 8) {
                uint32_t code = Q::encode_us_code(u_in[i], s_in[i], mm);
                if (packed[2 * i] != (uint8_t)(code & 0xffu) ||
                    packed[2 * i + 1] != (uint8_t)((code >> 8) & 0xffu))
                    return false;
            }
        }
        const float u_tol = 0.5f * (mm.y - mm.x) * Q::kInvQMax + 1e-5f * (std::abs(mm.x) + std::abs(mm.y) + 1.f);
        const float s_tol = 0.5f * (mm.w - mm.z) * Q::kInvQMax + 1e-5f * (std::abs(mm.z) + std::abs(mm.w) + 1.f);
        for (int i = 0; i < 256; ++i) {
            float2 dec = Q::decode_us(packed.data(), i, mm);
            if (!std::isfinite(dec.x) || !std::isfinite(dec.y)) return false;
            if (std::abs(dec.x - u_in[i]) > u_tol) return false;
            if (std::abs(dec.y - s_in[i]) > s_tol) return false;
        }
        // Monotonicity on sorted samples.
        std::vector<float> su(u_in, u_in + 256);
        std::sort(su.begin(), su.end());
        float prev = -std::numeric_limits<float>::infinity();
        for (int i = 0; i < 256; ++i) {
            Q::encode_us(packed.data(), i, su[i], mm.z, mm);
            float cur = Q::decode_us(packed.data(), i, mm).x;
            if (cur < prev - 1e-6f) return false;
            prev = cur;
        }
    }
    return true;
}

template <int BITS>
bool test_qlog_props(std::mt19937& rng) {
    using Q = QuantizedTensorLog<BITS, 256>;
    std::vector<uint8_t> packed((size_t)Q::packed_bytes_for(256), 0u);
    float2 zero_mm{0.f, 0.f};
    for (int i = 0; i < 256; ++i) {
        if (Q::decode_v(packed.data(), i, zero_mm) != 0.f) return false;
    }
    const float nan = std::numeric_limits<float>::quiet_NaN();
    if (Q::decode_log(packed.data(), 0, float2{nan, 1.f}) != 0.f) return false;

    std::uniform_real_distribution<float> dist_e(-16.f, 4.f);
    float v_in[256], l_in[256];
    float2 mm{1e30f, -1e30f};
    for (int i = 0; i < 256; ++i) {
        v_in[i] = (i == 0) ? 0.f : std::pow(10.f, dist_e(rng));
        l_in[i] = Q::forward_v(v_in[i]);
        mm.x = std::min(mm.x, l_in[i]);
        mm.y = std::max(mm.y, l_in[i]);
    }
    for (int i = 0; i < 256; ++i) Q::encode_v(packed.data(), i, v_in[i], mm);
    const float tol = 0.5f * (mm.y - mm.x) * Q::kInvQMax + 1e-5f;
    for (int i = 0; i < 256; ++i) {
        float dl = Q::decode_log(packed.data(), i, mm);
        if (std::abs(dl - l_in[i]) > tol) return false;
    }
    // 4-bit odd/even nibble writes must not clobber the sibling nibble.
    if constexpr (BITS == 4) {
        float2 rmm{0.f, 15.f};
        std::fill(packed.begin(), packed.end(), 0u);
        for (int i = 0; i < 64; i += 2) Q::encode_log(packed.data(), i, (float)(i % 16), rmm);
        for (int i = 1; i < 64; i += 2) Q::encode_log(packed.data(), i, (float)((i * 3) % 16), rmm);
        for (int i = 0; i < 64; ++i) {
            float want = (float)((i & 1) ? ((i * 3) % 16) : (i % 16));
            if (std::abs(Q::decode_log(packed.data(), i, rmm) - want) > 1e-5f) return false;
        }
    }
    return true;
}

template <int BITS>
bool test_qtensor_props(std::mt19937& rng) {
    using Q = QuantizedTensor<BITS, 256>;
    std::vector<uint8_t> packed((size_t)(256 * Q::kBytesPerCell), 0u);
    const float nan = std::numeric_limits<float>::quiet_NaN();
    if (Q::decode_v(packed.data(), 0, float2{0.f, nan}) != 0.f) return false;

    std::uniform_real_distribution<float> dist(-5.f, 5.f);
    float vals[256];
    float2 mm{1e30f, -1e30f};
    for (int i = 0; i < 256; ++i) {
        vals[i] = dist(rng);
        mm.x = std::min(mm.x, vals[i]);
        mm.y = std::max(mm.y, vals[i]);
    }
    for (int i = 0; i < 256; ++i) {
        Q::encode_v(packed.data(), i, vals[i], mm);
        uint32_t code = Q::encode_v_code(vals[i], mm);
        uint32_t stored = (BITS == 8) ? packed[i]
                                      : reinterpret_cast<const uint16_t*>(packed.data())[i];
        if (code != stored) return false;
    }
    const float tol = 0.5f * (mm.y - mm.x) * Q::kInvQMax + 1e-5f;
    for (int i = 0; i < 256; ++i) {
        if (std::abs(Q::decode_v(packed.data(), i, mm) - vals[i]) > tol) return false;
    }
    return true;
}

bool test_sh_quant_addr() {
    for (uint32_t K : {1u, 3u, 8u, 15u, 24u, 25u}) {
        const int64_t N = 517;
        for (int64_t arg : {0LL, 256LL}) {
            ShQuantAddr a = sh_quant_addr(K, arg);
            const int64_t total = (arg == 0) ? sh_fpbo_cells(N, K) : N * 3 * (int64_t)K;
            std::vector<uint8_t> seen((size_t)total, 0u);
            for (int64_t gid = 0; gid < N; ++gid) {
                int64_t b = a.base(gid);
                for (int c = 0; c < (int)(3 * K); ++c) {
                    int64_t cell = a.cell(b, c);
                    if (cell < 0 || cell >= total || seen[(size_t)cell]) return false;
                    seen[(size_t)cell] = 1u;
                    if (arg == 0) {
                        if (cell / a.bounds_stride != gid >> 8) return false;
                        if (b / a.bounds_stride != gid >> 8) return false;
                        uint32_t sblk = (uint32_t)(a.bounds_stride >> 8);
                        if ((uint32_t)(b >> 8) / sblk != (uint32_t)(gid >> 8)) return false;
                    }
                }
            }
        }
    }
    // 64-bit addressing past 2^32 cells (100M SH3 splats).
    ShQuantAddr big = sh_quant_addr(15u, 0);
    int64_t gid = 100'000'000LL;
    int64_t c0 = big.cell(big.base(gid), 0);
    int64_t c44 = big.cell(big.base(gid), 44);
    if (c0 <= 0xffffffffLL || c44 <= c0) return false;
    if (c0 / big.bounds_stride != gid >> 8 || c44 / big.bounds_stride != gid >> 8) return false;
    return true;
}

bool test_aabb16_props(std::mt19937& rng) {
    std::uniform_int_distribution<uint32_t> dim_dist(1u, 16384u);
    std::uniform_real_distribution<float> u(-0.2f, 1.2f);
    for (int t = 0; t < 4000; ++t) {
        uint32_t W = dim_dist(rng);
        uint32_t H = dim_dist(rng);
        // Culled / empty boxes stay empty.
        if (!aabb16_is_empty(aabb16_encode(make_float4(0.f, 0.f, 0.f, 0.f), W, H))) {
            std::fprintf(stderr, "  aabb16 zero not empty W=%u H=%u\n", W, H);
            return false;
        }
        if (!aabb16_is_empty(aabb16_encode(make_float4(-5.f, 0.f, 0.f, 5.f), W, H))) {
            std::fprintf(stderr, "  aabb16 left not empty W=%u H=%u\n", W, H);
            return false;
        }
        uint2 right_enc = aabb16_encode(make_float4((float)W, 0.f, (float)W + 5.f, 5.f), W, H);
        if (!aabb16_is_empty(right_enc)) {
            std::fprintf(stderr, "  aabb16 right not empty W=%u H=%u lo=%u hi=%u prod=%.9g\n",
                         W, H, SS_AABB16_LO(right_enc.x), SS_AABB16_HI(right_enc.x),
                         (float)W * SS_AABB16_SCALE(W));
            return false;
        }

        float x0 = u(rng) * (float)W, x1 = u(rng) * (float)W;
        float y0 = u(rng) * (float)H, y1 = u(rng) * (float)H;
        if (x0 > x1) std::swap(x0, x1);
        if (y0 > y1) std::swap(y0, y1);
        float4 box = make_float4(x0, y0, x1, y1);
        uint2 enc = aabb16_encode(box, W, H);
        float4 dec = aabb16_decode(enc, W, H);

        float cx0 = std::clamp(x0, 0.f, (float)W);
        float cy0 = std::clamp(y0, 0.f, (float)H);
        float cx1 = std::clamp(x1, 0.f, (float)W);
        float cy1 = std::clamp(y1, 0.f, (float)H);
        if (cx1 > cx0 && cy1 > cy0) {
            if (aabb16_is_empty(enc)) {
                std::fprintf(stderr, "  aabb16 empty: W=%u H=%u box=(%g,%g,%g,%g)\n", W, H, x0, y0, x1, y1);
                return false;
            }
            float ex = (float)W / 65535.f + 1e-4f * (float)W;
            float ey = (float)H / 65535.f + 1e-4f * (float)H;
            float ulpx = 1e-5f * (float)W + 1e-5f;
            float ulpy = 1e-5f * (float)H + 1e-5f;
            if (dec.x > cx0 + ulpx || dec.y > cy0 + ulpy ||
                dec.z < cx1 - ulpx || dec.w < cy1 - ulpy) {
                std::fprintf(stderr, "  aabb16 contain: W=%u H=%u c=(%.7g,%.7g,%.7g,%.7g) dec=(%.7g,%.7g,%.7g,%.7g)\n",
                             W, H, cx0, cy0, cx1, cy1, dec.x, dec.y, dec.z, dec.w);
                return false;
            }
            if (cx0 - dec.x > ex || cy0 - dec.y > ey ||
                dec.z - cx1 > ex || dec.w - cy1 > ey) {
                std::fprintf(stderr, "  aabb16 tight: W=%u H=%u\n", W, H);
                return false;
            }
            // Decode -> re-encode must never shrink the encoded box.
            uint2 enc2 = aabb16_encode(dec, W, H);
            if (SS_AABB16_LO(enc2.x) > SS_AABB16_LO(enc.x) ||
                SS_AABB16_HI(enc2.x) < SS_AABB16_HI(enc.x) ||
                SS_AABB16_LO(enc2.y) > SS_AABB16_LO(enc.y) ||
                SS_AABB16_HI(enc2.y) < SS_AABB16_HI(enc.y)) {
                std::fprintf(stderr, "  aabb16 reenc: W=%u H=%u enc=(%u,%u;%u,%u) enc2=(%u,%u;%u,%u)\n",
                             W, H, SS_AABB16_LO(enc.x), SS_AABB16_HI(enc.x), SS_AABB16_LO(enc.y), SS_AABB16_HI(enc.y),
                             SS_AABB16_LO(enc2.x), SS_AABB16_HI(enc2.x), SS_AABB16_LO(enc2.y), SS_AABB16_HI(enc2.y));
                return false;
            }
        }
    }
    return true;
}

bool test_edt_props(std::mt19937& rng) {
    // 2D exactness against brute-force reference on non-multiple-of-16 sizes.
    const int dims[] = {1, 2, 7, 15, 16, 17, 31, 33};
    std::uniform_int_distribution<int> bit(0, 5);
    for (int h : dims) {
        for (int w : dims) {
            std::vector<uint8_t> mask((size_t)(h * w));
            for (auto& v : mask) v = (bit(rng) == 0) ? 1u : 0u;
            std::vector<float> got((size_t)(h * w), -1.f);
            edt::squared_distance_to(mask.data(), h, w, 1u, got.data());
            for (int y = 0; y < h; ++y) {
                for (int x = 0; x < w; ++x) {
                    float best = std::numeric_limits<float>::infinity();
                    for (int sy = 0; sy < h; ++sy)
                        for (int sx = 0; sx < w; ++sx)
                            if (mask[(size_t)(sy * w + sx)] == 1u) {
                                float d2 = (float)((x - sx) * (x - sx) + (y - sy) * (y - sy));
                                best = std::min(best, d2);
                            }
                    float g = got[(size_t)(y * w + x)];
                    if (std::isinf(best)) {
                        if (!std::isinf(g) || g <= 0.f) return false;
                    } else if (std::abs(g - best) > 1e-4f) {
                        return false;
                    }
                }
            }
        }
    }

    // 4K 1D stability with NaN and +Inf entries.
    const int n = 4096;
    std::vector<float> f(n), d(n);
    std::vector<int> vbuf(n);
    std::vector<double> zbuf(n + 1);
    std::uniform_real_distribution<float> fdist(0.f, 50.f);
    for (int i = 0; i < n; ++i) {
        if (i % 97 == 0) f[i] = std::numeric_limits<float>::quiet_NaN();
        else if (i % 53 == 0) f[i] = std::numeric_limits<float>::infinity();
        else f[i] = fdist(rng);
    }
    edt::dt_1d_squared(f.data(), d.data(), n, vbuf.data(), zbuf.data());
    for (int q : {0, 1, 777, 2048, 4094, 4095}) {
        double best = std::numeric_limits<double>::infinity();
        for (int i = 0; i < n; ++i)
            if (std::isfinite(f[i]))
                best = std::min(best, (double)f[i] + (double)(q - i) * (double)(q - i));
        if (!std::isfinite(d[q]) || std::abs((double)d[q] - best) > 1e-2) return false;
    }

    // Morphological laws: identity, monotonicity, all-0/all-1 invariance, transpose.
    const int mh = 19, mw = 23;
    std::vector<uint8_t> orig(mh * mw);
    for (auto& p : orig) p = (bit(rng) < 2) ? 1u : 0u;
    std::vector<uint8_t> m0 = orig, m1 = orig, m2 = orig;
    edt::apply_mask_boundary_offset_in_place(m0.data(), mh, mw, 0.f);
    if (m0 != orig) return false;
    edt::apply_mask_boundary_offset_in_place(m1.data(), mh, mw, 1.5f);
    edt::apply_mask_boundary_offset_in_place(m2.data(), mh, mw, 3.5f);
    for (size_t i = 0; i < orig.size(); ++i)
        if (orig[i] > m1[i] || m1[i] > m2[i]) return false;

    std::vector<uint8_t> zeros(mh * mw, 0u), ones(mh * mw, 1u);
    edt::apply_mask_boundary_offset_in_place(zeros.data(), mh, mw, 3.f);
    edt::apply_mask_boundary_offset_in_place(ones.data(), mh, mw, -3.f);
    for (uint8_t p : zeros) if (p != 0u) return false;
    for (uint8_t p : ones)  if (p != 1u) return false;

    // Transpose equivariance.
    std::vector<uint8_t> tr(mw * mh);
    for (int y = 0; y < mh; ++y)
        for (int x = 0; x < mw; ++x)
            tr[x * mh + y] = orig[y * mw + x];
    edt::apply_mask_boundary_offset_in_place(tr.data(), mw, mh, 2.5f);
    std::vector<uint8_t> m25 = orig;
    edt::apply_mask_boundary_offset_in_place(m25.data(), mh, mw, 2.5f);
    for (int y = 0; y < mh; ++y)
        for (int x = 0; x < mw; ++x)
            if (tr[x * mh + y] != m25[y * mw + x]) return false;

    return true;
}

bool test_half_colorspace_camera_sb(std::mt19937& rng) {
    // Exhaustive 65,536-entry IEEE-754 binary16 verification.
    const float* tbl = spirula::half_to_float_table();
    for (uint32_t h = 0; h < 65536u; ++h) {
        uint32_t sign = (h >> 15) & 1u;
        uint32_t exp = (h >> 10) & 0x1fu;
        uint32_t mant = h & 0x3ffu;
        float v = tbl[h];
        uint32_t bits = 0;
        std::memcpy(&bits, &v, 4);
        if ((bits >> 31) != sign) return false;
        if (exp == 31u) {
            if (mant == 0u) {
                if (!std::isinf(v)) return false;
            } else {
                if (!std::isnan(v)) return false;
            }
        } else {
            double expected = (exp == 0u)
                ? std::ldexp((double)mant, -24)
                : std::ldexp((double)(1024u + mant), (int)exp - 25);
            if (sign) expected = -expected;
            if ((double)v != expected) return false;
        }
    }

    // Tone-map monotonicity, non-negativity, and round-trip invertibility.
    for (int ti = 0; ti < colorspace::kNumTransfers; ++ti) {
        auto tr = (colorspace::Transfer)ti;
        float prev = -1.f;
        for (int k = -20; k <= 200; ++k) {
            float x = (float)k * 0.05f;
            float y = colorspace::tone_encode(x, tr);
            if (!std::isfinite(y) || y < -1e-6f || y < prev - 1e-6f) {
                std::fprintf(stderr, "  tone mono fail: tr=%d x=%g y=%g prev=%g\n", ti, x, y, prev);
                return false;
            }
            if (x <= 0.f && std::abs(y) > 1e-6f) {
                std::fprintf(stderr, "  tone zero fail: tr=%d x=%g y=%.9g\n", ti, x, y);
                return false;
            }
            prev = y;
        }
        float hi = (tr == colorspace::Transfer::SrgbClamped) ? 0.99f : 5.0f;
        for (int k = 1; k <= 50; ++k) {
            float x = 0.01f + (hi - 0.01f) * (float)k / 50.f;
            float rt = colorspace::tone_decode(colorspace::tone_encode(x, tr), tr);
            if (std::abs(rt - x) > 1e-4f * (x + 1.f)) {
                std::fprintf(stderr, "  tone rt fail: tr=%d x=%g enc=%g rt=%g\n",
                             ti, x, colorspace::tone_encode(x, tr), rt);
                return false;
            }
        }
    }

    // Every gamut maps (1,1,1) -> (1,1,1) and invert3x3(M) * M == I.
    for (const char* name : colorspace::kGamuts) {
        auto M = colorspace::gamut_to_rec709(name);
        auto Inv = colorspace::invert3x3(M);
        for (int r = 0; r < 3; ++r) {
            float row_sum = M[3 * r] + M[3 * r + 1] + M[3 * r + 2];
            if (std::abs(row_sum - 1.f) > 1e-4f) {
                std::fprintf(stderr, "  gamut white fail: %s row=%d sum=%g\n", name, r, row_sum);
                return false;
            }
            for (int c = 0; c < 3; ++c) {
                float p = M[3 * r] * Inv[c] + M[3 * r + 1] * Inv[3 + c] + M[3 * r + 2] * Inv[6 + c];
                if (std::abs(p - (r == c ? 1.f : 0.f)) > 1e-4f) {
                    std::fprintf(stderr, "  gamut inv fail: %s\n", name);
                    return false;
                }
            }
        }
    }

    // Distortion demote idempotence and promote(demote(t,c), t) == c (including in-place).
    std::uniform_real_distribution<float> cd(-0.5f, 0.5f);
    std::uniform_int_distribution<int> zero_pick(0, 2);
    for (int t = 0; t < 1000; ++t) {
        CameraDistortionType orig_tier = (t & 1) ? CameraDistortionType::ThinPrism
                                                 : CameraDistortionType::OpenCV;
        float c[kCameraDistortionParams] = {};
        int np = camera_distortion_num_params(orig_tier);
        for (int i = 0; i < np; ++i) c[i] = (zero_pick(rng) == 0) ? 0.f : cd(rng);
        float d1[kCameraDistortionParams], d2[kCameraDistortionParams], p[kCameraDistortionParams];
        std::copy(c, c + kCameraDistortionParams, d1);
        auto t1 = camera_distortion_demote(orig_tier, d1, d1);  // in-place
        auto t2 = camera_distortion_demote(t1, d1, d2);
        if (t1 != t2 || std::memcmp(d1, d2, sizeof(d1)) != 0) {
            std::fprintf(stderr, "  demote idemp fail t=%d\n", t);
            return false;
        }
        if (!camera_distortion_promote(t1, orig_tier, d1, p)) {
            std::fprintf(stderr, "  promote fail t=%d\n", t);
            return false;
        }
        if (std::memcmp(c, p, sizeof(c)) != 0) {
            std::fprintf(stderr, "  promote rt fail t=%d\n", t);
            return false;
        }
    }

    // Spherical-beta edge safety: fp32 dot > 1 rounding and extreme beta.
    double dir[3] = {0.5831029, 0.0, 0.8123983};
    // Make dot slightly > 1 to mirror fp32 rounding overshoot.
    double over_dir[3] = {dir[0] * 1.000001, 0.0, dir[2] * 1.000001};
    float lobe[spirula::sb::kLobeFloats] = {0.5f, 0.2f, 0.1f, 0.62203485f, 0.0f, 120.0f};
    double out[3] = {};
    spirula::sb::lobe_color(lobe, over_dir, out);
    for (double ch : out)
        if (!std::isfinite(ch) || ch < 0.0) return false;

    return true;
}

bool test_adapt_checkpoint_props(std::mt19937& rng) {
    // Build an in-memory checkpoint TAR with visit_counters, plain floats,
    // quantized SH (FPBO 8-bit), and a bilagrid encoding an exact affine field.
    const int64_t N_ck = 12, cur_ck = 10, N_new = 7;
    const int K_new = 8;
    const int L0 = 2, H0 = 3, W0 = 4, L1 = 4, H1 = 5, W1 = 6;
    std::vector<float> opacs((size_t)N_ck);
    std::vector<uint32_t> visits((size_t)N_ck);
    std::uniform_real_distribution<float> op_dist(-4.f, 4.f);
    for (int64_t i = 0; i < N_ck; ++i) {
        opacs[(size_t)i] = op_dist(rng);
        visits[(size_t)i] = (uint32_t)(1000u + i * 17u);
    }

    // Bilagrid [1, L0, H0, W0, 12] filled with affine function of normalized coords.
    std::vector<float> grid((size_t)(L0 * H0 * W0 * 12));
    auto affine_val = [](int ch, double nl, double nh, double nw) {
        return (double)(ch + 1) * 0.25 + 1.5 * nl - 0.75 * nh + 2.25 * nw;
    };
    for (int l = 0; l < L0; ++l)
        for (int h = 0; h < H0; ++h)
            for (int w = 0; w < W0; ++w)
                for (int ch = 0; ch < 12; ++ch) {
                    double nl = (double)l / (double)(L0 - 1);
                    double nh = (double)h / (double)(H0 - 1);
                    double nw = (double)w / (double)(W0 - 1);
                    size_t idx = (size_t)((((l * H0 + h) * W0 + w) * 12) + ch);
                    grid[idx] = (float)affine_val(ch, nl, nh, nw);
                }

    std::ostringstream in_tar;
    std::string state =
        R"({"step":42,"max_num_splats":12,"cur_num_splats":10,"num_sh_buffer":3,)"
        R"("sb_lobes":0,"bilagrid_rgb":{"enabled":1,"L":2,"H":3,"W":4,"C":12,"num_images":1}})";
    ckpt::tar_write_bytes(in_tar, "state.json", state.data(), state.size());
    auto write_npy = [&](const std::string& name, const char* descr,
                         const void* data, size_t count, size_t elem_bytes) {
        std::string npy = ckpt::npy_header(descr, count);
        npy.append(reinterpret_cast<const char*>(data), count * elem_bytes);
        ckpt::tar_write_bytes(in_tar, name, npy.data(), npy.size());
    };
    write_npy("world.opacities.npy", "<f4", opacs.data(), opacs.size(), sizeof(float));
    write_npy("eng.visit_counters.npy", "<u4", visits.data(), visits.size(), sizeof(uint32_t));
    write_npy("eng.bg.rgb.grids.npy", "<f4", grid.data(), grid.size(), sizeof(float));
    ckpt::tar_finish(in_tar);

    ckpt::TargetLayout target;
    target.max_num_splats = N_new;
    target.num_sh = K_new;
    target.sb_lobes = 0;
    target.num_images = 1;
    target.bilagrid_rgb = std::array<int, 3>{L1, H1, W1};

    std::istringstream iss(in_tar.str());
    std::ostringstream oss;
    if (!ckpt::detail::adapt_checkpoint_stream(iss, target, oss)) {
        std::fprintf(stderr, "  adapt returned false\n");
        return false;
    }

    // Parse adapted TAR and verify kept opacity/visit_counters + affine bilagrid.
    std::istringstream adapted(oss.str());
    std::unordered_map<std::string, ckpt::TarMember> members;
    for (const auto& m : ckpt::tar_index(adapted)) members.emplace(m.name, m);
    if (!members.count("world.opacities.npy") ||
        !members.count("eng.visit_counters.npy") ||
        !members.count("eng.bg.rgb.grids.npy")) {
        std::fprintf(stderr, "  adapt missing member (got %zu)\n", members.size());
        return false;
    }

    auto read_f32 = [&](const ckpt::TarMember& m, std::vector<float>& out) -> bool {
        auto info = ckpt::npy_locate(adapted, m.data_offset, m.size);
        if (info.descr != "<f4" || info.data_bytes % sizeof(float) != 0) return false;
        out.resize(info.data_bytes / sizeof(float));
        adapted.clear();
        adapted.seekg((std::streamoff)info.data_offset, std::ios::beg);
        return (bool)adapted.read(reinterpret_cast<char*>(out.data()),
                                  (std::streamsize)info.data_bytes);
    };
    auto read_u32 = [&](const ckpt::TarMember& m, std::vector<uint32_t>& out) -> bool {
        auto info = ckpt::npy_locate(adapted, m.data_offset, m.size);
        if (info.descr != "<u4" || info.data_bytes % sizeof(uint32_t) != 0) return false;
        out.resize(info.data_bytes / sizeof(uint32_t));
        adapted.clear();
        adapted.seekg((std::streamoff)info.data_offset, std::ios::beg);
        return (bool)adapted.read(reinterpret_cast<char*>(out.data()),
                                  (std::streamsize)info.data_bytes);
    };

    std::vector<float> out_op;
    std::vector<uint32_t> out_vis;
    std::vector<float> out_grid;
    if (!read_f32(members["world.opacities.npy"], out_op) ||
        !read_u32(members["eng.visit_counters.npy"], out_vis) ||
        !read_f32(members["eng.bg.rgb.grids.npy"], out_grid))
        return false;
    if ((int64_t)out_op.size() != N_new || (int64_t)out_vis.size() != N_new) return false;

    // Expected kept set: up to slack (N_ck - cur_ck) newest splats dropped
    // first, then lowest opacity among the remainder, ascending index order.
    const int64_t n_drop = cur_ck - N_new;
    const int64_t n_tail = std::min(n_drop, N_ck - cur_ck);
    std::vector<int64_t> ord((size_t)(cur_ck - n_tail));
    for (int64_t i = 0; i < cur_ck - n_tail; ++i) ord[(size_t)i] = i;
    std::stable_sort(ord.begin(), ord.end(),
                     [&](int64_t a, int64_t b) { return opacs[(size_t)a] > opacs[(size_t)b]; });
    ord.resize((size_t)N_new);
    std::sort(ord.begin(), ord.end());
    for (int64_t k = 0; k < N_new; ++k) {
        if (out_op[(size_t)k] != opacs[(size_t)ord[(size_t)k]]) return false;
        if (out_vis[(size_t)k] != visits[(size_t)ord[(size_t)k]]) return false;
    }

    if ((int)out_grid.size() != 12 * L1 * H1 * W1) {
        std::fprintf(stderr, "  adapt grid size=%zu want=%d\n", out_grid.size(), 12 * L1 * H1 * W1);
        return false;
    }
    for (int l = 0; l < L1; ++l)
        for (int h = 0; h < H1; ++h)
            for (int w = 0; w < W1; ++w)
                for (int ch = 0; ch < 12; ++ch) {
                    double nl = (double)l / (double)(L1 - 1);
                    double nh = (double)h / (double)(H1 - 1);
                    double nw = (double)w / (double)(W1 - 1);
                    size_t idx = (size_t)((((l * H1 + h) * W1 + w) * 12) + ch);
                    double want = affine_val(ch, nl, nh, nw);
                    if (std::abs((double)out_grid[idx] - want) > 1e-4) {
                        std::fprintf(stderr, "  adapt grid val ch=%d l=%d h=%d w=%d got=%g want=%g\n",
                                     ch, l, h, w, out_grid[idx], want);
                        return false;
                    }
                }
    return true;
}

}  // namespace

int main() {
    std::mt19937 rng(20261207u);
    check(test_qadam_props<4>(rng), "QuantizedAdamState<4> properties");
    check(test_qadam_props<8>(rng), "QuantizedAdamState<8> properties");
    check(test_qadam_props<16>(rng), "QuantizedAdamState<16> properties");
    check(test_qlog_props<4>(rng), "QuantizedTensorLog<4> properties");
    check(test_qlog_props<8>(rng), "QuantizedTensorLog<8> properties");
    check(test_qtensor_props<8>(rng), "QuantizedTensor<8> properties");
    check(test_qtensor_props<16>(rng), "QuantizedTensor<16> properties");
    check(test_sh_quant_addr(), "ShQuantAddr bijection & 64-bit addressing");
    check(test_aabb16_props(rng), "aabb16 conservative containment & monotonicity");
    check(test_edt_props(rng), "edt exact 2D/1D distance transform & morphology");
    check(test_half_colorspace_camera_sb(rng), "binary16 + colorspace + distortion lattice + sb edge safety");
    check(test_adapt_checkpoint_props(rng), "adapt_checkpoint_stream visit_counters & affine grid");
    return g_failures ? 1 : 0;
}
