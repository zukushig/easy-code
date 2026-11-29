// 首次使用新手引导清单状态机：选包、运行首个示例与设定每日目标。
package ink.inkweave.codetree.feature.learn

enum class OnboardingStep(val titleZh: String) {
    PICK_FIRST_PACK("选择你的第一套知识包"),
    RUN_OFFLINE_EXAMPLE("在沙盒中运行一个示例"),
    SET_DAILY_GOAL("设定每日学习目标"),
}

data class OnboardingChecklistSummary(
    val completedSteps: Set<OnboardingStep>,
    val nextStep: OnboardingStep?,
    val completionFraction: Float,
    val allFinished: Boolean,
)

object OnboardingChecklistState {
    fun evaluate(completed: Set<OnboardingStep>): OnboardingChecklistSummary {
        val ordered = OnboardingStep.entries
        val next = ordered.firstOrNull { it !in completed }
        val fraction = completed.size.toFloat() / ordered.size.toFloat()
        return OnboardingChecklistSummary(
            completedSteps = completed,
            nextStep = next,
            completionFraction = fraction.coerceIn(0f, 1f),
            allFinished = next == null,
        )
    }
}
