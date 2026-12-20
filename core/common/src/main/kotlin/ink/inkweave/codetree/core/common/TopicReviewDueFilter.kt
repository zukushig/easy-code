package ink.inkweave.codetree.core.common

data class ScheduledReviewItem(
    val topicId: String,
    val state: RepetitionCardState
)

object TopicReviewDueFilter {
    fun selectDueTopics(
        items: List<ScheduledReviewItem>,
        todayEpochDay: Long,
        limit: Int = 20
    ): List<ScheduledReviewItem> {
        return items
            .filter { it.state.nextDueEpochDay <= todayEpochDay }
            .sortedWith(
                compareByDescending<ScheduledReviewItem> { todayEpochDay - it.state.nextDueEpochDay }
                    .thenBy { it.state.easeFactor }
                    .thenBy { it.topicId }
            )
            .take(limit.coerceAtLeast(0))
    }
}
