// Feature matching parity, pair-selection recall, and --bench timing harness.
#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <numeric>
#include <random>
#include <set>
#include <string>
#include <utility>
#include <vector>

#include "sfm/core/Camera.h"
#include "sfm/core/Features.h"
#include "sfm/core/Matches.h"
#include "sfm/feature/Matcher.h"
#include "sfm/feature/PairSelection.h"
#include "sfm/feature/Verification.h"
#include "sfm/geometry/TwoView.h"
#include "sfm/tests/TestMain.h"

using namespace sfm;

namespace {

int g_fails = 0;

void check(bool ok, const char* msg) {
    std::printf("%s: %s\n", ok ? "PASS" : "FAIL", msg);
    if (!ok) g_fails++;
}

FeatureSet makeU8Feats(uint32_t count, uint32_t dim, uint32_t seed, bool extreme = false) {
    FeatureSet f;
    f.width = 1600;
    f.height = 1200;
    f.dim = dim;
    f.dtype = DType::U8;
    f.keypoints.resize(count);
    f.descriptors.resize((size_t)count * dim);
    std::mt19937 rng(seed);
    for (uint32_t i = 0; i < count; i++) {
        f.keypoints[i] = {(float)(rng() % 1600), (float)(rng() % 1200),
                          1.0f + (float)(rng() % 4096) / 256.0f, 0.0f, 0.0f};
        uint8_t* dst = f.descriptors.data() + (size_t)i * dim;
        if (extreme && (i & 3u) == 0) {
            for (uint32_t d = 0; d < dim; d++) dst[d] = (uint8_t)((rng() & 1u) ? 255 : 254);
        } else {
            for (uint32_t d = 0; d < dim; d++) dst[d] = (uint8_t)(rng() & 0xffu);
        }
    }
    return f;
}

FeatureSet perturbU8(const FeatureSet& base, uint32_t count, uint32_t seed, int amp) {
    FeatureSet f;
    f.width = base.width;
    f.height = base.height;
    f.dim = base.dim;
    f.dtype = DType::U8;
    f.keypoints.resize(count);
    f.descriptors.resize((size_t)count * f.dim);
    std::mt19937 rng(seed);
    for (uint32_t i = 0; i < count; i++) {
        uint32_t src_i = i < base.count() ? i : (rng() % std::max(1u, base.count()));
        f.keypoints[i] = base.keypoints[src_i];
        const uint8_t* s = base.descriptors.data() + (size_t)src_i * f.dim;
        uint8_t* d = f.descriptors.data() + (size_t)i * f.dim;
        for (uint32_t k = 0; k < f.dim; k++) {
            int delta = amp > 0 ? (int)(rng() % (uint32_t)(2 * amp + 1)) - amp : 0;
            int v = (int)s[k] + delta;
            d[k] = (uint8_t)std::max(0, std::min(255, v));
        }
    }
    return f;
}

std::vector<FeatureMatch> refMatchU8(const FeatureSet& a, const FeatureSet& b,
                                     float ratio, bool cross_check) {
    const uint32_t na = a.count(), nb = b.count(), dim = a.dim;
    auto d2 = [&](uint32_t i, uint32_t j) -> uint64_t {
        const uint8_t* pa = a.descriptors.data() + (size_t)i * dim;
        const uint8_t* pb = b.descriptors.data() + (size_t)j * dim;
        uint64_t s = 0;
        for (uint32_t k = 0; k < dim; k++) {
            int64_t e = (int64_t)pa[k] - (int64_t)pb[k];
            s += (uint64_t)(e * e);
        }
        return s;
    };
    std::vector<uint32_t> bestB(nb, 0xffffffffu);
    if (cross_check) {
        for (uint32_t j = 0; j < nb; j++) {
            uint64_t bd = UINT64_MAX;
            for (uint32_t i = 0; i < na; i++) {
                uint64_t v = d2(i, j);
                if (v < bd) { bd = v; bestB[j] = i; }
            }
        }
    }
    std::vector<FeatureMatch> out;
    const float r2 = ratio * ratio;
    for (uint32_t i = 0; i < na; i++) {
        uint64_t b1 = UINT64_MAX, b2 = UINT64_MAX;
        uint32_t bj = 0xffffffffu;
        for (uint32_t j = 0; j < nb; j++) {
            uint64_t v = d2(i, j);
            if (v < b1) { b2 = b1; b1 = v; bj = j; }
            else if (v < b2) { b2 = v; }
        }
        if (bj >= nb) continue;
        if (b2 != UINT64_MAX && (float)b1 >= r2 * (float)b2) continue;
        if (cross_check && bestB[bj] != i) continue;
        out.push_back({i, bj});
    }
    return out;
}

void testMatcherExactParity(int device) {
    // Test awkward sizes + extreme 255-valued descriptors (exact int32 ceiling).
    const std::pair<uint32_t, uint32_t> sizes[] = {
        {300, 280}, {129, 257}, {64, 64}, {63, 65}, {7, 13}, {1, 1}};
    for (uint32_t dim : {128u, 256u}) {
        for (bool cc : {true, false}) {
            MatchOptions mo;
            mo.device = device;
            mo.max_ratio = 0.85f;
            mo.cross_check = cc;
            mo.max_num_matches = 0;
            BruteForceMatcher matcher(mo);
            bool all_ok = true;
            for (auto [na, nb] : sizes) {
                FeatureSet a = makeU8Feats(na, dim, 1000u + na * 31u + dim, true);
                FeatureSet b = perturbU8(a, nb, 2000u + nb * 17u + dim, 12);
                auto got = matcher.match(a, b);
                auto ref = refMatchU8(a, b, mo.max_ratio, cc);
                if (got.size() != ref.size()) {
                    std::printf("  size mismatch dim=%u cc=%d (%u,%u): got=%zu ref=%zu\n",
                                dim, (int)cc, na, nb, got.size(), ref.size());
                    all_ok = false;
                    break;
                }
                for (size_t k = 0; k < ref.size(); k++) {
                    if (got[k].idx1 != ref[k].idx1 || got[k].idx2 != ref[k].idx2) {
                        std::printf("  elem mismatch dim=%u cc=%d (%u,%u) @%zu: (%u,%u) vs (%u,%u)\n",
                                    dim, (int)cc, na, nb, k, got[k].idx1, got[k].idx2,
                                    ref[k].idx1, ref[k].idx2);
                        all_ok = false;
                        break;
                    }
                }
                if (!all_ok) break;
                // Also verify countBatch matches exact size.
                std::vector<const FeatureSet*> view{&a, &b};
                std::vector<std::pair<uint32_t, uint32_t>> one{{0u, 1u}};
                std::vector<uint32_t> cnt;
                matcher.countBatch(view, one, 0, 1, cnt);
                if (cnt.size() != 1 || cnt[0] != ref.size()) {
                    all_ok = false;
                    break;
                }
            }
            char label[128];
            std::snprintf(label, sizeof label,
                          "matcher exact bit-parity (dim=%u, cross_check=%d, extreme u8)",
                          dim, (int)cc);
            check(all_ok, label);
        }
    }
}

struct SyntheticClusterScene {
    std::vector<FeatureSet> feats;
    std::set<std::pair<uint32_t, uint32_t>> truth_edges;
};

// Realistic multi-view feature graph: N images along a closed loop + cross-links.
// Adjacent images share ~18% of landmarks with realistic descriptor noise.
SyntheticClusterScene makeOverlapScene(uint32_t n_images, uint32_t n_feats, uint32_t seed,
                                       int noise_amp = 8, uint32_t shared_per_offset = 22,
                                       uint32_t dim = 128, DType dtype = DType::U8) {
    SyntheticClusterScene sc;
    std::mt19937 rng(seed);
    const uint32_t lm_stride = std::max(40u, shared_per_offset + 4u);
    const uint32_t n_landmarks = n_images * lm_stride;
    std::vector<float> lm((size_t)n_landmarks * dim);
    for (uint32_t i = 0; i < n_landmarks; i++) {
        float sq = 0;
        for (uint32_t d = 0; d < dim; d++) {
            float v = (float)(rng() & 0xffu);
            v = v * v / 255.0f;
            lm[(size_t)i * dim + d] = v;
            sq += v * v;
        }
        float inv = 512.0f / std::sqrt(std::max(sq, 1.0f));
        for (uint32_t d = 0; d < dim; d++)
            lm[(size_t)i * dim + d] = std::min(255.0f, std::round(lm[(size_t)i * dim + d] * inv));
    }

    const uint32_t dsz = dim * dtypeSize(dtype);
    sc.feats.resize(n_images);
    for (uint32_t img = 0; img < n_images; img++) {
        FeatureSet& f = sc.feats[img];
        f.width = 1600;
        f.height = 1200;
        f.dim = dim;
        f.dtype = dtype;
        f.keypoints.resize(n_feats);
        f.descriptors.resize((size_t)n_feats * dsz);
        uint32_t pos = 0;
        for (int off = -4; off <= 4 && pos < n_feats; off++) {
            uint32_t base_img = (uint32_t)(((int)img + off + (int)n_images) % (int)n_images);
            for (uint32_t k = 0; k < shared_per_offset && pos < n_feats; k++, pos++) {
                uint32_t lid = base_img * lm_stride + k;
                f.keypoints[pos] = {(float)(rng() % 1600), (float)(rng() % 1200),
                                    8.0f + (float)(rng() % 2048) / 256.0f, 0.0f, 0.0f};
                const float* src = lm.data() + (size_t)lid * dim;
                if (dtype == DType::U8) {
                    uint8_t* dst = f.descriptors.data() + (size_t)pos * dim;
                    for (uint32_t d = 0; d < dim; d++) {
                        int v = (int)src[d] + (int)(rng() % (uint32_t)(2 * noise_amp + 1)) - noise_amp;
                        dst[d] = (uint8_t)std::max(0, std::min(255, v));
                    }
                } else {
                    float* dst = reinterpret_cast<float*>(f.descriptors.data()) + (size_t)pos * dim;
                    float sq = 0;
                    for (uint32_t d = 0; d < dim; d++) {
                        float v = src[d] + (float)((int)(rng() % (uint32_t)(2 * noise_amp + 1)) - noise_amp);
                        v = std::max(0.0f, v);
                        dst[d] = v;
                        sq += v * v;
                    }
                    float inv = 1.0f / std::sqrt(std::max(sq, 1e-12f));
                    for (uint32_t d = 0; d < dim; d++) dst[d] *= inv;
                }
            }
        }
        for (; pos < n_feats; pos++) {
            f.keypoints[pos] = {(float)(rng() % 1600), (float)(rng() % 1200),
                                1.0f + (float)(rng() % 1536) / 256.0f, 0.0f, 0.0f};
            std::vector<float> tmp(dim);
            float sq = 0;
            for (uint32_t d = 0; d < dim; d++) {
                float v = (float)(rng() & 0xffu);
                v = v * v / 255.0f;
                tmp[d] = v;
                sq += v * v;
            }
            if (dtype == DType::U8) {
                uint8_t* dst = f.descriptors.data() + (size_t)pos * dim;
                float inv = 512.0f / std::sqrt(std::max(sq, 1.0f));
                for (uint32_t d = 0; d < dim; d++)
                    dst[d] = (uint8_t)std::min(255.0f, std::round(tmp[d] * inv));
            } else {
                float* dst = reinterpret_cast<float*>(f.descriptors.data()) + (size_t)pos * dim;
                float inv = 1.0f / std::sqrt(std::max(sq, 1e-12f));
                for (uint32_t d = 0; d < dim; d++) dst[d] = tmp[d] * inv;
            }
        }
    }
    for (uint32_t i = 0; i < n_images; i++) {
        for (int off = 1; off <= 4; off++) {
            uint32_t j = (i + (uint32_t)off) % n_images;
            sc.truth_edges.emplace(std::min(i, j), std::max(i, j));
        }
    }
    return sc;
}

void testPairSelectionRecall(int device) {
    auto sc = makeOverlapScene(220, 1024, 9001u, 8);
    PairSelectionOptions po;
    po.device = device;
    po.num_features = 512;
    po.num_neighbors = 16;
    po.coarse_features = 256;
    po.coarse_neighbors = 64;
    po.coarse_min_images = 100;
    std::vector<uint32_t> scores_mt, scores_1t;
    auto t0 = std::chrono::steady_clock::now();
    auto pairs = prefilterPairs(sc.feats, po, nullptr, &scores_mt);
    double ms = std::chrono::duration<double, std::milli>(
                    std::chrono::steady_clock::now() - t0).count();
    std::set<std::pair<uint32_t, uint32_t>> got(pairs.begin(), pairs.end());
    size_t hits = 0;
    for (const auto& e : sc.truth_edges)
        if (got.count(e)) hits++;
    double recall = (double)hits / (double)sc.truth_edges.size();
    std::printf("  pair selection (220 imgs x 1024): %.1f ms, kept %zu pairs, truth recall %zu/%zu (%.2f%%)\n",
                ms, pairs.size(), hits, sc.truth_edges.size(), 100.0 * recall);
    check(recall >= 0.98, "pair selection recall >= 98% on 220-image ring");

    po.num_threads = 1;
    auto pairs_1t = prefilterPairs(sc.feats, po, nullptr, &scores_1t);
    check(pairs == pairs_1t && scores_mt == scores_1t,
          "pair selection 1-thread vs multi-thread exact determinism");

    // Hard viewpoint noise (+-24 u8 per bin) recall check.
    auto hard = makeOverlapScene(220, 1024, 9002u, 24);
    po.num_threads = 0;
    auto hard_pairs = prefilterPairs(hard.feats, po);
    std::set<std::pair<uint32_t, uint32_t>> hgot(hard_pairs.begin(), hard_pairs.end());
    size_t hhits = 0;
    for (const auto& e : hard.truth_edges)
        if (hgot.count(e)) hhits++;
    double hrecall = (double)hhits / (double)hard.truth_edges.size();
    std::printf("  pair selection hard-noise (+-24 u8, 220 imgs): truth recall %zu/%zu (%.2f%%)\n",
                hhits, hard.truth_edges.size(), 100.0 * hrecall);
    check(hrecall >= 0.98, "pair selection recall >= 98% under heavy descriptor noise");

    // Weak overlap (8 shared/offset) + extreme noise (+-30 u8), plus 256-D and F32 coverage.
    auto weak = makeOverlapScene(120, 1024, 9003u, 30, 8, 128, DType::U8);
    auto wpairs = prefilterPairs(weak.feats, po);
    std::set<std::pair<uint32_t, uint32_t>> wgot(wpairs.begin(), wpairs.end());
    size_t whits = 0;
    for (const auto& e : weak.truth_edges)
        if (wgot.count(e)) whits++;
    double wrecall = (double)whits / (double)weak.truth_edges.size();
    std::printf("  pair selection weak-overlap+extreme-noise (120 imgs): truth recall %zu/%zu (%.2f%%)\n",
                whits, weak.truth_edges.size(), 100.0 * wrecall);
    check(wrecall >= 0.98, "pair selection recall >= 98% under weak overlap + extreme noise");

    auto d256 = makeOverlapScene(120, 512, 9004u, 16, 16, 256, DType::U8);
    auto p256 = prefilterPairs(d256.feats, po);
    std::set<std::pair<uint32_t, uint32_t>> g256(p256.begin(), p256.end());
    size_t h256 = 0;
    for (const auto& e : d256.truth_edges)
        if (g256.count(e)) h256++;
    check((double)h256 / (double)d256.truth_edges.size() >= 0.98,
          "pair selection recall >= 98% on 256-D descriptors");

    auto f32 = makeOverlapScene(120, 512, 9005u, 16, 16, 128, DType::F32);
    auto pf32 = prefilterPairs(f32.feats, po);
    std::set<std::pair<uint32_t, uint32_t>> gf32(pf32.begin(), pf32.end());
    size_t hf32 = 0;
    for (const auto& e : f32.truth_edges)
        if (gf32.count(e)) hf32++;
    check((double)hf32 / (double)f32.truth_edges.size() >= 0.98,
          "pair selection recall >= 98% on F32 descriptors");
}

void runBench(int device) {
    std::printf("\n=== GPU BruteForceMatcher Benchmark ===\n");
    {
        FeatureSet a8 = makeU8Feats(8192, 128, 7001u);
        FeatureSet b8 = perturbU8(a8, 8192, 7002u, 15);
        for (bool cc : {true, false}) {
            MatchOptions mo;
            mo.device = device;
            mo.cross_check = cc;
            BruteForceMatcher matcher(mo);
            std::vector<FeatureSet> pair{a8, b8};
            std::vector<std::pair<uint32_t, uint32_t>> one{{0u, 1u}};
            std::vector<std::vector<FeatureMatch>> out;
            matcher.matchBatch(pair, one, 0, 1, out);  // warmup + upload
            const int reps = 5;
            auto t0 = std::chrono::steady_clock::now();
            for (int r = 0; r < reps; r++) matcher.matchBatch(pair, one, 0, 1, out);
            double ms = std::chrono::duration<double, std::milli>(
                            std::chrono::steady_clock::now() - t0).count() / reps;
            std::printf("  8192x8192 128-D (cc=%d): %.2f ms/pair  (%zu matches)\n",
                        (int)cc, ms, out[0].size());
        }
    }
    {
        const uint32_t M = 12;
        std::vector<FeatureSet> imgs;
        imgs.reserve(M);
        imgs.push_back(makeU8Feats(4096, 128, 8000u));
        for (uint32_t i = 1; i < M; i++) imgs.push_back(perturbU8(imgs[0], 4096, 8000u + i, 18));
        std::vector<std::pair<uint32_t, uint32_t>> pairs;
        for (uint32_t i = 0; i < M; i++)
            for (uint32_t j = i + 1; j < M; j++) pairs.emplace_back(i, j);
        MatchOptions mo;
        mo.device = device;
        mo.cross_check = true;
        BruteForceMatcher matcher(mo);
        std::vector<std::vector<FeatureMatch>> out;
        matcher.matchBatch(imgs, pairs, 0, 1, out);  // warmup
        auto t0 = std::chrono::steady_clock::now();
        matcher.matchBatch(imgs, pairs, 0, pairs.size(), out);
        double ms = std::chrono::duration<double, std::milli>(
                        std::chrono::steady_clock::now() - t0).count();
        std::printf("  4096x4096 128-D batch (%zu pairs, cc=1): %.1f ms total (%.2f ms/pair)\n",
                    pairs.size(), ms, ms / (double)pairs.size());
    }

    std::printf("\n=== PairSelection Benchmark (500 & 1500 imgs x 2048 feats) ===\n");
    for (uint32_t n_imgs : {500u, 1500u}) {
        auto sc = makeOverlapScene(n_imgs, 2048, 9500u + n_imgs);
        PairSelectionOptions po;
        po.device = device;
        po.num_features = 512;
        po.num_neighbors = 32;
        po.coarse_features = 256;
        po.coarse_neighbors = 128;
        po.coarse_min_images = 200;
        // Measure coarse inverted-index alone first.
        std::vector<FeatureSet> owned(n_imgs);
        detail::gatherTopScaleSubsets(sc.feats, po.num_features, 0, po.num_threads, owned);
        auto tc0 = std::chrono::steady_clock::now();
        auto cand = detail::invertedIndexShortlist(owned, po.coarse_features,
                                                   po.coarse_neighbors, po.num_threads);
        double cms = std::chrono::duration<double, std::milli>(
                         std::chrono::steady_clock::now() - tc0).count();
        auto t0 = std::chrono::steady_clock::now();
        auto pairs = prefilterPairs(sc.feats, po);
        double ms = std::chrono::duration<double, std::milli>(
                        std::chrono::steady_clock::now() - t0).count();
        std::set<std::pair<uint32_t, uint32_t>> got(pairs.begin(), pairs.end());
        size_t hits = 0;
        for (const auto& e : sc.truth_edges)
            if (got.count(e)) hits++;
        std::printf("  prefilterPairs(%ux2048): %.1f ms total (coarse inv-index %.1f ms, %zu cand), "
                    "kept %zu pairs, truth recall %zu/%zu (%.2f%%)\n",
                    n_imgs, ms, cms, cand.size(), pairs.size(), hits, sc.truth_edges.size(),
                    100.0 * (double)hits / (double)sc.truth_edges.size());
    }
}

int run(int argc, char** argv) {
    int device = -1;
    bool bench = false;
    for (int i = 0; i < argc; i++) {
        std::string a = argv[i];
        if (a == "--bench") bench = true;
        else if (a == "--device" && i + 1 < argc) device = std::stoi(argv[++i]);
    }
    testMatcherExactParity(device);
    testPairSelectionRecall(device);
    if (bench) runBench(device);
    return g_fails == 0 ? 0 : 1;
}

}  // namespace

int main(int argc, char** argv) {
    return sfmTestMain(argc - 1, argv + 1, run);
}
