package ink.inkweave.codetree.feature.ai

import kotlin.math.ln
import kotlin.math.pow

object RopeYarnFrequencyScaler {
    fun attentionMscale(contextScale: Double): Double {
        require(contextScale >= 1.0) { "Context scale must be >= 1.0" }
        return if (contextScale <= 1.0) 1.0 else 0.1 * ln(contextScale) + 1.0
    }

    fun blendInverseFrequency(
        dimIndex: Int,
        headDim: Int,
        baseTheta: Double = 10000.0,
        contextScale: Double = 4.0,
        rampLowFactor: Double = 0.0,
        rampHighFactor: Double = 1.0,
    ): Double {
        require(headDim > 0 && dimIndex in 0 until headDim) { "Invalid dimension index" }
        val exponent = (2.0 * (dimIndex / 2)) / headDim.toDouble()
        val origInvFreq = 1.0 / baseTheta.pow(exponent)
        val interpInvFreq = origInvFreq / contextScale
        val ratio = dimIndex.toDouble() / (headDim - 1).coerceAtLeast(1)
        val gamma = when {
            ratio <= rampLowFactor -> 0.0
            ratio >= rampHighFactor -> 1.0
            else -> (ratio - rampLowFactor) / (rampHighFactor - rampLowFactor)
        }
        return (1.0 - gamma) * origInvFreq + gamma * interpInvFreq
    }
}
