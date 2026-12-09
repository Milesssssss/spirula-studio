// Subgroup + single-barrier workgroup sum for PPISP parameter reductions.
static const uint kPprMaxWaves = 32u;  // 256 / 8
groupshared float _ppr_scratch[kPprMaxWaves];

[ForceInline]
float ppisp_reduce_sum(float value, uint tid) {
    const uint width = WaveGetLaneCount();
    const uint nwaves = kPpispReduceThreads / width;
    float wsum = WaveActiveSum(value);
    if (nwaves <= 1u) return wsum;
    GroupMemoryBarrierWithGroupSync();
    if (WaveIsFirstLane()) _ppr_scratch[tid / width] = wsum;
    GroupMemoryBarrierWithGroupSync();
    float total = 0.0f;
    if (tid == 0u) {
        for (uint w = 0u; w < nwaves; w++) total += _ppr_scratch[w];
    }
    return total;
}
