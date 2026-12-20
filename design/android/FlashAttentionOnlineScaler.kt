package ink.inkweave.codetree.feature.ai

import kotlin.math.exp
import kotlin.math.max

data class OnlineSoftmaxState(
    val maxLogit: Double,
    val normalizerSum: Double,
)

object FlashAttentionOnlineScaler {
    fun updateTile(prev: OnlineSoftmaxState, tileLogits: List<Double>): OnlineSoftmaxState {
        require(tileLogits.isNotEmpty()) { "Tile logits must not be empty" }
        val tileMax = tileLogits.max()
        val newMax = max(prev.maxLogit, tileMax)
        val prevScale = if (prev.normalizerSum == 0.0) 0.0 else exp(prev.maxLogit - newMax)
        val tileSum = tileLogits.sumOf { exp(it - newMax) }
        return OnlineSoftmaxState(
            maxLogit = newMax,
            normalizerSum = prev.normalizerSum * prevScale + tileSum,
        )
    }

    fun normalize(logits: List<Double>, tileSize: Int = 4): List<Double> {
        require(logits.isNotEmpty()) { "Logits must not be empty" }
        require(tileSize > 0) { "Tile size must be positive" }
        var state = OnlineSoftmaxState(maxLogit = Double.NEGATIVE_INFINITY, normalizerSum = 0.0)
        for (start in logits.indices step tileSize) {
            val end = minOf(start + tileSize, logits.size)
            state = updateTile(state, logits.subList(start, end))
        }
        return logits.map { exp(it - state.maxLogit) / state.normalizerSum }
    }
}
