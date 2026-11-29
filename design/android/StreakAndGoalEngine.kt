// 连续学习天数、每日经验目标与里程碑徽章计算引擎（基于 EpochDay 无时区漂移）。
package ink.inkweave.codetree.feature.learn

data class DailyActivityLog(
    val epochDay: Long,
    val xpEarned: Int,
    val topicsCompleted: Int,
)

data class StreakEvaluation(
    val currentStreakDays: Int,
    val longestStreakDays: Int,
    val todayGoalMet: Boolean,
    val unlockedMilestones: List<String>,
)

object StreakAndGoalEngine {
    fun evaluate(
        logs: List<DailyActivityLog>,
        todayEpochDay: Long,
        dailyXpGoal: Int = 50,
    ): StreakEvaluation {
        require(dailyXpGoal > 0) { "dailyXpGoal must be positive" }
        val activeDays = logs.filter { it.xpEarned > 0 }.map { it.epochDay }.toSortedSet()
        val todayXp = logs.filter { it.epochDay == todayEpochDay }.sumOf { it.xpEarned }
        val todayGoalMet = todayXp >= dailyXpGoal

        var currentStreak = 0
        var cursor = if (todayEpochDay in activeDays) todayEpochDay else todayEpochDay - 1
        while (cursor in activeDays) {
            currentStreak += 1
            cursor -= 1
        }

        var longest = 0
        var run = 0
        var prev: Long? = null
        for (day in activeDays) {
            run = if (prev != null && day == prev + 1) run + 1 else 1
            if (run > longest) longest = run
            prev = day
        }

        val totalTopics = logs.sumOf { it.topicsCompleted }
        val milestones = buildList {
            if (currentStreak >= 3) add("STREAK_3")
            if (currentStreak >= 7) add("STREAK_7")
            if (totalTopics >= 10) add("TOPICS_10")
            if (totalTopics >= 50) add("TOPICS_50")
        }

        return StreakEvaluation(
            currentStreakDays = currentStreak,
            longestStreakDays = longest,
            todayGoalMet = todayGoalMet,
            unlockedMilestones = milestones,
        )
    }
}
