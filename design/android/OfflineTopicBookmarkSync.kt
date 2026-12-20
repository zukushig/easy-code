package ink.inkweave.codetree.feature.learn

data class TopicBookmarkItem(
    val topicId: String,
    val dueAtEpochMs: Long,
    val masteryLevel: Int
)

object OfflineTopicBookmarkSync {
    fun dueReviewQueue(items: List<TopicBookmarkItem>, nowEpochMs: Long): List<TopicBookmarkItem> {
        return items
            .filter { it.dueAtEpochMs <= nowEpochMs }
            .sortedWith(compareBy<TopicBookmarkItem> { it.masteryLevel }.thenBy { it.dueAtEpochMs })
    }
}
