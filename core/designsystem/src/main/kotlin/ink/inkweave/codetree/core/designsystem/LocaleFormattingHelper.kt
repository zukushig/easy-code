// 中英双语时长、经验值与节点数量文案格式化工具。
package ink.inkweave.codetree.core.designsystem

object LocaleFormattingHelper {
    fun formatMinutes(minutes: Int, isZhCn: Boolean): String {
        val safe = minutes.coerceAtLeast(0)
        return if (isZhCn) "$safe 分钟" else "$safe min"
    }

    fun formatXp(xp: Int, isZhCn: Boolean): String {
        val safe = xp.coerceAtLeast(0)
        return if (isZhCn) "+$safe 经验" else "+$safe XP"
    }

    fun formatNodeCount(count: Int, isZhCn: Boolean): String {
        val safe = count.coerceAtLeast(0)
        return if (isZhCn) "$safe 个知识节点" else if (safe == 1) "1 topic" else "$safe topics"
    }
}
