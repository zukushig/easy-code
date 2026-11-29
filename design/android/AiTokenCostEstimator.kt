package ink.inkweave.codetree.feature.ai

data class TokenEstimateResult(
    val estimatedTokens: Int,
    val withinBudget: Boolean
)

object AiTokenCostEstimator {
    fun estimate(text: String, maxBudgetTokens: Int = 1024): TokenEstimateResult {
        if (text.isEmpty()) {
            return TokenEstimateResult(estimatedTokens = 0, withinBudget = true)
        }
        var cjkChars = 0
        var otherChars = 0
        for (ch in text) {
            if (ch.code in 0x4E00..0x9FFF) {
                cjkChars += 1
            } else {
                otherChars += 1
            }
        }
        val tokens = (cjkChars * 1.5 + otherChars / 4.0).toInt().coerceAtLeast(1)
        return TokenEstimateResult(
            estimatedTokens = tokens,
            withinBudget = tokens <= maxBudgetTokens.coerceAtLeast(1)
        )
    }
}
