// 无障碍触控热区下限与减弱动效（Reduce Motion）时长策略工具。
package ink.inkweave.codetree.core.designsystem

data class MotionSpec(
    val durationMillis: Int,
    val minTouchTargetDp: Int,
    val allowSpringBounce: Boolean,
)

object AccessibilityAndMotionPolicy {
    const val MIN_TOUCH_TARGET_DP = 48

    fun resolveMotion(reduceMotion: Boolean, defaultDurationMillis: Int = 280): MotionSpec {
        return if (reduceMotion) {
            MotionSpec(
                durationMillis = 0,
                minTouchTargetDp = MIN_TOUCH_TARGET_DP,
                allowSpringBounce = false,
            )
        } else {
            MotionSpec(
                durationMillis = defaultDurationMillis.coerceAtLeast(0),
                minTouchTargetDp = MIN_TOUCH_TARGET_DP,
                allowSpringBounce = true,
            )
        }
    }
}
