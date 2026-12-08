// Apple Silicon Metal simdgroup_matrix backend for BruteForceMatcher.
// Bit-exact integer squared L2 distance for 128-D and 256-D uint8 descriptors.
#pragma once

#include <cstddef>
#include <cstdint>
#include <memory>
#include <utility>
#include <vector>

#include "sfm/core/Features.h"
#include "sfm/core/Matches.h"

namespace sfm {

struct MatchOptions;

class MetalMatcherBackend {
public:
    static bool available();

    explicit MetalMatcherBackend(const MatchOptions& opt);
    ~MetalMatcherBackend();

    MetalMatcherBackend(const MetalMatcherBackend&) = delete;
    MetalMatcherBackend& operator=(const MetalMatcherBackend&) = delete;

    void matchBatch(const std::vector<const FeatureSet*>& feats,
                    const std::vector<std::pair<uint32_t, uint32_t>>& pairs,
                    size_t begin, size_t end,
                    std::vector<std::vector<FeatureMatch>>& out);

    void countBatch(const std::vector<const FeatureSet*>& feats,
                    const std::vector<std::pair<uint32_t, uint32_t>>& pairs,
                    size_t begin, size_t end,
                    std::vector<uint32_t>& out);

private:
    struct Impl;
    std::unique_ptr<Impl> impl_;
};

}  // namespace sfm
