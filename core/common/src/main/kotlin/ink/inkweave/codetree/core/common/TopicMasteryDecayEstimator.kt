package ink.inkweave.codetree.core.common

import kotlin.math.exp

object TopicMasteryDecayEstimator {
    fun estimateRetention(
        daysSinceLastReview: Int,
        stabilityDays: Float = 7.0f
    ): Float {
        if (daysSinceLastReview <= 0) return 1.0f
        val safeStability = stabilityDays.coerceAtLeast(1.0f)
        return exp(-daysSinceLastReview.toFloat() / safeStability).coerceIn(0.0f, 1.0f)
    }
}
