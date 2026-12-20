package ink.inkweave.codetree.core.designsystem

enum class IdeHapticEvent {
    BREAKPOINT_TOGGLE,
    QUIZ_PASSED,
    TEST_FAILED
}

object AndroidHapticFeedbackSpec {
    fun constantName(event: IdeHapticEvent): String {
        return when (event) {
            IdeHapticEvent.BREAKPOINT_TOGGLE -> "KEYBOARD_TAP"
            IdeHapticEvent.QUIZ_PASSED -> "CONFIRM"
            IdeHapticEvent.TEST_FAILED -> "REJECT"
        }
    }
}
