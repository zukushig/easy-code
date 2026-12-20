package ink.inkweave.codetree.feature.learn

data class ReviewCadencePlan(
    val dueTopicIds: List<String>,
    val dailyTargetTopics: Int,
    val dailyGoalMet: Boolean,
)

object OfflineReviewCadencePlanner {
    fun planNextSession(
        lastReviewedDayByTopic: Map<String, Long>,
        todayEpochDay: Long,
        intervalDays: Long = 3L,
        completedToday: Int = 0,
        dailyTarget: Int = 3,
    ): ReviewCadencePlan {
        val due = lastReviewedDayByTopic
            .filterValues { lastDay -> todayEpochDay - lastDay >= intervalDays }
            .keys
            .sorted()
        return ReviewCadencePlan(
            dueTopicIds = due,
            dailyTargetTopics = dailyTarget,
            dailyGoalMet = completedToday >= dailyTarget,
        )
    }
}
