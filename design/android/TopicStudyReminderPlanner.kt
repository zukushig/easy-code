package ink.inkweave.codetree.core.common

data class ReminderScheduleDecision(
    val shouldNotify: Boolean,
    val title: String,
    val body: String
)

object TopicStudyReminderPlanner {
    fun evaluate(
        dueTopicsCount: Int,
        currentHour24: Int,
        quietStartHour: Int = 22,
        quietEndHour: Int = 8
    ): ReminderScheduleDecision {
        if (dueTopicsCount <= 0) {
            return ReminderScheduleDecision(false, "", "")
        }
        val hour = currentHour24.coerceIn(0, 23)
        val inQuietHours = if (quietStartHour > quietEndHour) {
            hour >= quietStartHour || hour < quietEndHour
        } else {
            hour in quietStartHour until quietEndHour
        }
        if (inQuietHours) {
            return ReminderScheduleDecision(false, "", "")
        }
        return ReminderScheduleDecision(
            shouldNotify = true,
            title = "墨迹复习提醒",
            body = "今天有 $dueTopicsCount 个知识点到期，花 10 分钟巩固一下吧"
        )
    }
}
