// 每日学习提醒与免打扰时段（Quiet Hours）延迟计算器，供 WorkManager 调度使用。
package ink.inkweave.codetree.feature.learn

data class ReminderPolicy(
    val targetHour: Int = 20,
    val quietStartHour: Int = 22,
    val quietEndHour: Int = 8,
    val enabled: Boolean = true,
)

data class ScheduledWindow(
    val shouldSchedule: Boolean,
    val delayMinutes: Int,
    val deferredForQuietHours: Boolean,
)

object StudyReminderScheduler {
    fun computeNextDelay(currentHour: Int, currentMinute: Int, policy: ReminderPolicy): ScheduledWindow {
        require(currentHour in 0..23) { "currentHour must be 0..23" }
        require(currentMinute in 0..59) { "currentMinute must be 0..59" }
        if (!policy.enabled) {
            return ScheduledWindow(shouldSchedule = false, delayMinutes = 0, deferredForQuietHours = false)
        }

        val inQuiet = isQuietHour(currentHour, policy.quietStartHour, policy.quietEndHour)
        val nowTotal = currentHour * 60 + currentMinute
        val targetTotal = policy.targetHour * 60
        var delay = targetTotal - nowTotal
        if (delay <= 0) delay += 24 * 60

        val scheduledHour = ((nowTotal + delay) / 60) % 24
        val deferred = isQuietHour(scheduledHour, policy.quietStartHour, policy.quietEndHour) || inQuiet
        if (isQuietHour(scheduledHour, policy.quietStartHour, policy.quietEndHour)) {
            val wakeTotal = policy.quietEndHour * 60
            delay = wakeTotal - nowTotal
            if (delay <= 0) delay += 24 * 60
        }
        return ScheduledWindow(shouldSchedule = true, delayMinutes = delay, deferredForQuietHours = deferred)
    }

    internal fun isQuietHour(hour: Int, start: Int, end: Int): Boolean {
        return if (start <= end) {
            hour in start until end
        } else {
            hour >= start || hour < end
        }
    }
}
