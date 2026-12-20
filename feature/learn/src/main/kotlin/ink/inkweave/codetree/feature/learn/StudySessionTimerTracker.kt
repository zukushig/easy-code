// 前台有效学习时长累计器：自动剔除超过 5 分钟的挂机空闲间隔。
package ink.inkweave.codetree.feature.learn

data class SessionTickSummary(
    val activeSeconds: Long,
    val activeMinutesRounded: Int,
    val lastActiveEpochSeconds: Long,
)

class StudySessionTimerTracker(
    private val maxIdleGapSeconds: Long = 300L,
) {
    private var totalActiveSeconds: Long = 0L
    private var lastTickEpochSeconds: Long? = null

    fun recordHeartbeat(nowEpochSeconds: Long): SessionTickSummary {
        val prev = lastTickEpochSeconds
        if (prev != null && nowEpochSeconds > prev) {
            val delta = nowEpochSeconds - prev
            if (delta <= maxIdleGapSeconds) {
                totalActiveSeconds += delta
            }
        }
        lastTickEpochSeconds = nowEpochSeconds
        return SessionTickSummary(
            activeSeconds = totalActiveSeconds,
            activeMinutesRounded = ((totalActiveSeconds + 30L) / 60L).toInt(),
            lastActiveEpochSeconds = nowEpochSeconds,
        )
    }
}
