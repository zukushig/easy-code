package ink.inkweave.codetree.core.common

data class VerificationStats(
    val totalExamples: Int,
    val executedCount: Int
) {
    val executedRatioPercent: Int
        get() = if (totalExamples <= 0) 0 else (executedCount * 100) / totalExamples
}

object PackExampleVerificationSummary {
    fun summarize(statuses: List<String>): VerificationStats {
        val executed = statuses.count { it == "executed" }
        return VerificationStats(totalExamples = statuses.size, executedCount = executed)
    }
}
