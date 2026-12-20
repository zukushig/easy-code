package ink.inkweave.codetree.feature.packs

data class SyncNotificationChannelSpec(
    val channelId: String = "codetree_pack_sync",
    val channelNameZh: String = "离线知识包同步",
    val importanceLevel: Int = 2,
    val showProgressBar: Boolean = true
) {
    fun formatProgressText(completed: Int, total: Int): String {
        val safeTotal = total.coerceAtLeast(1)
        val pct = (completed.coerceIn(0, safeTotal) * 100) / safeTotal
        return "正在同步知识包：$completed/$safeTotal ($pct%)"
    }
}
