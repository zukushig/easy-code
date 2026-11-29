package ink.inkweave.codetree.core.common

object TopicAccessibilityLabelBuilder {
    fun buildNodeLabel(
        title: String,
        difficulty: String,
        masteryPercent: Int,
        isBookmarked: Boolean
    ): String {
        val clamped = masteryPercent.coerceIn(0, 100)
        val bookmarkPart = if (isBookmarked) "，已收藏" else ""
        return "$title，难度$difficulty，掌握度百分之$clamped$bookmarkPart"
    }
}
