package ink.inkweave.codetree.core.common

object TopicReviewScheduleCalculator {
    fun nextIntervalDays(currentIntervalDays: Int, qualityScore: Int): Int {
        val safeInterval = currentIntervalDays.coerceAtLeast(1)
        return when {
            qualityScore < 3 -> 1
            qualityScore == 3 -> (safeInterval * 1.5f).toInt().coerceAtLeast(safeInterval + 1)
            else -> (safeInterval * 2).coerceAtMost(90)
        }
    }
}
