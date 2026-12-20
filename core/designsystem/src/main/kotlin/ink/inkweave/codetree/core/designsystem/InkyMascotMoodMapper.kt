// 墨猫吉祥物「墨迹（Inky）」状态文案与无障碍语义映射器。
package ink.inkweave.codetree.core.designsystem

enum class InkyMood {
    CURIOUS_IDLE,
    PROUD_STREAK,
    CALM_OFFLINE,
    ALERT_ERROR,
    CELEBRATE_QUIZ,
}

data class InkyPresentation(
    val mood: InkyMood,
    val captionZh: String,
    val contentDescriptionZh: String,
)

object InkyMascotMoodMapper {
    fun mapState(
        isOffline: Boolean,
        hasSyncError: Boolean,
        quizJustPassed: Boolean,
        streakDays: Int,
    ): InkyPresentation {
        return when {
            hasSyncError -> InkyPresentation(
                mood = InkyMood.ALERT_ERROR,
                captionZh = "墨迹发现同步异常，离线知识库仍可安心使用",
                contentDescriptionZh = "墨猫墨迹提示同步异常",
            )
            quizJustPassed -> InkyPresentation(
                mood = InkyMood.CELEBRATE_QUIZ,
                captionZh = "漂亮！这一关已经稳稳收入囊中",
                contentDescriptionZh = "墨猫墨迹庆祝测验通过",
            )
            isOffline -> InkyPresentation(
                mood = InkyMood.CALM_OFFLINE,
                captionZh = "当前处于离线模式，本地知识包随时可读",
                contentDescriptionZh = "墨猫墨迹处于安静离线状态",
            )
            streakDays >= 3 -> InkyPresentation(
                mood = InkyMood.PROUD_STREAK,
                captionZh = "已连续学习 $streakDays 天，手感正热",
                contentDescriptionZh = "墨猫墨迹为连续学习点赞",
            )
            else -> InkyPresentation(
                mood = InkyMood.CURIOUS_IDLE,
                captionZh = "挑一个节点，我们一起拆解代码结构",
                contentDescriptionZh = "墨猫墨迹等待开始学习",
            )
        }
    }
}
