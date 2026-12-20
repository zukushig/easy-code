package ink.inkweave.codetree.feature.ai

data class ThermalRateLimit(
    val threadCount: Int,
    val maxBatchTokens: Int,
    val shouldPauseBackgroundWarmup: Boolean,
)

object ThermalHeadroomRateLimiter {
    fun computeLimit(
        headroom: Float,
        batterySaverEnabled: Boolean,
        maxThreads: Int = 4,
    ): ThermalRateLimit {
        require(maxThreads > 0) { "maxThreads must be positive" }
        if (batterySaverEnabled || headroom >= 0.95f) {
            return ThermalRateLimit(threadCount = 1, maxBatchTokens = 16, shouldPauseBackgroundWarmup = true)
        }
        if (headroom >= 0.80f) {
            return ThermalRateLimit(
                threadCount = (maxThreads / 2).coerceAtLeast(1),
                maxBatchTokens = 64,
                shouldPauseBackgroundWarmup = true,
            )
        }
        return ThermalRateLimit(
            threadCount = maxThreads,
            maxBatchTokens = 256,
            shouldPauseBackgroundWarmup = false,
        )
    }
}
