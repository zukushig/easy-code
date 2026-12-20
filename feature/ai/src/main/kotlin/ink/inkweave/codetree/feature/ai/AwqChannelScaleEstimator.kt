package ink.inkweave.codetree.feature.ai

import kotlin.math.pow

object AwqChannelScaleEstimator {
    fun computeChannelScales(
        activationMeans: DoubleArray,
        alpha: Double = 0.5,
    ): DoubleArray {
        require(activationMeans.isNotEmpty()) { "activationMeans must not be empty" }
        require(alpha in 0.0..1.0) { "alpha must be in [0, 1]" }
        var sum = 0.0
        for (v in activationMeans) {
            require(v >= 0.0) { "activationMeans must be non-negative" }
            sum += v
        }
        val globalMean = (sum / activationMeans.size).coerceAtLeast(1e-6)
        return DoubleArray(activationMeans.size) { i ->
            val ratio = (activationMeans[i] / globalMean).coerceAtLeast(1e-6)
            ratio.pow(alpha)
        }
    }
}
