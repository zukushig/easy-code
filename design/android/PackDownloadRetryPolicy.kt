// 知识包下载与实时同步 HTTP 重试退避策略器，区分瞬态故障与永久失败。
package ink.inkweave.codetree.feature.packs

data class RetryDecision(
    val shouldRetry: Boolean,
    val delaySeconds: Long,
    val reason: String,
)

object PackDownloadRetryPolicy {
    fun evaluate(httpStatus: Int?, attemptIndex: Int, maxAttempts: Int = 4): RetryDecision {
        require(attemptIndex >= 0) { "attemptIndex must be non-negative" }
        if (attemptIndex >= maxAttempts) {
            return RetryDecision(false, 0L, "Exceeded maxAttempts ($maxAttempts)")
        }
        val transient = httpStatus == null || httpStatus == 429 || httpStatus in 500..599
        if (!transient) {
            return RetryDecision(false, 0L, "Permanent HTTP status $httpStatus")
        }
        val backoff = (5L shl attemptIndex.coerceAtMost(5)).coerceAtMost(120L)
        return RetryDecision(true, backoff, "Transient failure; backoff ${backoff}s")
    }
}
