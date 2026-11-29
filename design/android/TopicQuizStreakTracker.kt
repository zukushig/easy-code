package ink.inkweave.codetree.feature.ui

data class QuizComboState(
    val currentCombo: Int = 0,
    val maxCombo: Int = 0,
    val totalXp: Int = 0
) {
    val multiplier: Float
        get() = when {
            currentCombo >= 5 -> 1.5f
            currentCombo >= 3 -> 1.25f
            else -> 1.0f
        }
}

class TopicQuizStreakTracker(
    private val baseXpPerCorrect: Int = 10
) {
    private var state = QuizComboState()

    fun recordAnswer(correct: Boolean): QuizComboState {
        state = if (correct) {
            val nextCombo = state.currentCombo + 1
            val nextMax = maxOf(state.maxCombo, nextCombo)
            val preview = state.copy(currentCombo = nextCombo, maxCombo = nextMax)
            val earned = (baseXpPerCorrect.coerceAtLeast(1) * preview.multiplier).toInt()
            preview.copy(totalXp = state.totalXp + earned)
        } else {
            state.copy(currentCombo = 0)
        }
        return state
    }

    fun snapshot(): QuizComboState = state
}
