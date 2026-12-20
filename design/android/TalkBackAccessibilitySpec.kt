package ink.inkweave.codetree.core.designsystem

object TalkBackAccessibilitySpec {
    fun breakpointContentDescription(lineNumber: Int, enabled: Boolean): String {
        val state = if (enabled) "已启用断点" else "未设置断点"
        return "第 $lineNumber 行，$state，双击可切换"
    }

    fun topicNodeDescription(title: String, completed: Boolean): String {
        val suffix = if (completed) "已完成" else "待学习"
        return "$title，$suffix"
    }
}
