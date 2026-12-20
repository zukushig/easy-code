package ink.inkweave.codetree.app

data class StudyGlanceWidgetState(
    val streakDays: Int,
    val todayTopicTitle: String,
    val deepLinkUri: String
) {
    fun streakBadgeText(): String = "连续学习 $streakDays 天"
}
