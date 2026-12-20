// 间隔重复每日复习队列引擎：按逾期天数降序排列并限制每日复习上限。
package ink.inkweave.codetree.feature.learn

data class TopicReviewSchedule(
    val topicId: String,
    val topicTitleZh: String,
    val dueEpochDay: Long,
    val estimatedMinutes: Int,
)

data class ReviewQueueSummary(
    val dueTopics: List<TopicReviewSchedule>,
    val overdueCount: Int,
    val totalEstimatedMinutes: Int,
)

object ReviewQueueEngine {
    fun buildDailyQueue(
        schedules: List<TopicReviewSchedule>,
        todayEpochDay: Long,
        maxDailyItems: Int = 10,
    ): ReviewQueueSummary {
        require(maxDailyItems > 0) { "maxDailyItems must be positive" }
        val allDue = schedules
            .filter { it.dueEpochDay <= todayEpochDay }
            .sortedWith(
                compareBy<TopicReviewSchedule> { it.dueEpochDay }
                    .thenBy { it.topicId },
            )
        val overdueCount = allDue.count { it.dueEpochDay < todayEpochDay }
        val selected = allDue.take(maxDailyItems)
        return ReviewQueueSummary(
            dueTopics = selected,
            overdueCount = overdueCount,
            totalEstimatedMinutes = selected.sumOf { it.estimatedMinutes },
        )
    }
}
