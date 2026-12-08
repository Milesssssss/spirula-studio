#pragma once

#include "roma/model/Weights.h"

#include <array>
#include <functional>

namespace spirula::roma {

struct PredictionMaps {
    nn::Tensor warp, confidence;
};

using StageObserver = std::function<void(const char*, const PredictionMaps&)>;
using DescriptorFeatures = std::array<nn::Tensor, 2>;
using FineFeatures = std::array<nn::Tensor, 3>;

struct FineFeatureSlot {
    const FineFeatures* features = nullptr;
    bool* ready = nullptr;
};

// All inputs and caller-owned outputs are float32; observer tensors live only during the callback.
void forward(nn::vk::Arena& arena, const Weights& weights,
              const nn::Tensor& low_a, const nn::Tensor& low_b,
              const nn::Tensor& high_a, const nn::Tensor& high_b,
              const PredictionMaps& output_ab, const PredictionMaps& output_ba = {},
              const StageObserver& observer = {},
              const DescriptorFeatures* descriptor_a = nullptr,
              const DescriptorFeatures* descriptor_b = nullptr,
              FineFeatureSlot low_fine_a = {}, FineFeatureSlot low_fine_b = {},
              FineFeatureSlot high_fine_a = {}, FineFeatureSlot high_fine_b = {});

}  // namespace spirula::roma
