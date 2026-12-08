#pragma once

#include "nn/WeightStore.h"
#include "nn/io/TorchCheckpoint.h"

#include <cstdint>
#include <functional>
#include <string>
#include <unordered_map>
#include <vector>

namespace spirula::roma {

class Weights {
public:
    Weights() = default;
    ~Weights() { release(); }
    Weights(const Weights&) = delete;
    Weights& operator=(const Weights&) = delete;
    // `progress(done, total)` counts checkpoint tensors.
    void load(const std::string& path, bool mixed = false,
              const std::function<void(uint64_t, uint64_t)>& progress = {});
    bool mixedPrecision() const { return mixed_; }
    void release();
    nn::Tensor get(const std::string& name) const { return store_.get(name); }
    bool has(const std::string& name) const { return store_.has(name); }
    uint64_t bytes() const { return store_.deviceBytes() + cached_bytes_; }
    const std::vector<float>& descriptorPeriods() const { return descriptor_periods_; }
    const std::vector<float>& matcherPeriods() const { return matcher_periods_; }
    const std::vector<float>& matcherOmega() const { return matcher_omega_; }
    float matcherScale() const { return matcher_scale_; }
    float matcherTemperature() const { return matcher_temperature_; }
    nn::Tensor descriptorFreqs(int height, int width) const;
    nn::Tensor matcherFreqs(int height, int width) const;
    nn::Tensor matcherBasis(int height, int width) const;
    static void validate(const nn::TorchCheckpoint& checkpoint);

private:
    struct CachedTable {
        nn::vk::DevicePtr ptr = 0;
        nn::Tensor tensor;
        uint64_t bytes = 0;
    };
    nn::Tensor cachedTable(uint64_t key, const std::vector<int64_t>& shape,
                           const std::function<std::vector<float>()>& build) const;
    bool mixed_ = false;
    nn::WeightStore store_;
    mutable std::unordered_map<uint64_t, CachedTable> tables_;
    mutable uint64_t cached_bytes_ = 0;
    std::vector<float> descriptor_periods_, matcher_periods_;
    std::vector<float> matcher_omega_;
    float matcher_scale_ = 0, matcher_temperature_ = 0;
};

}  // namespace spirula::roma
