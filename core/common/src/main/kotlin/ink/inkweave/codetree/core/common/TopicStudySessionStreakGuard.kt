package ink.inkweave.codetree.core.common

data class StreakStatus(
    val streakDays: Int,
    val shieldConsumed: Boolean
)

object TopicStudySessionStreakGuard {
    fun evaluate(
        previousStreak: Int,
        daysSinceLastStudy: Int,
        hasShield: Boolean
    ): StreakStatus {
        val safePrev = previousStreak.coerceAtLeast(0)
        return when {
            daysSinceLastStudy <= 0 -> StreakStatus(safePrev, shieldConsumed = false)
            daysSinceLastStudy == 1 -> StreakStatus(safePrev + 1, shieldConsumed = false)
            daysSinceLastStudy == 2 && hasShield -> StreakStatus(safePrev + 1, shieldConsumed = true)
            else -> StreakStatus(1, shieldConsumed = false)
        }
    }
}
