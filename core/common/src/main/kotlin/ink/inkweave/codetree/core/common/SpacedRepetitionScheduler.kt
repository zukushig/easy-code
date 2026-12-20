package ink.inkweave.codetree.core.common

data class RepetitionCardState(
    val repetitions: Int = 0,
    val intervalDays: Int = 0,
    val easeFactor: Float = 2.5f,
    val nextDueEpochDay: Long = 0L
)

object SpacedRepetitionScheduler {
    private const val MIN_EASE = 1.3f

    fun review(
        current: RepetitionCardState,
        qualityGrade: Int,
        todayEpochDay: Long
    ): RepetitionCardState {
        val q = qualityGrade.coerceIn(0, 5)
        val newEase = (current.easeFactor + (0.1f - (5 - q) * (0.08f + (5 - q) * 0.02f)))
            .coerceAtLeast(MIN_EASE)

        if (q < 3) {
            return RepetitionCardState(
                repetitions = 0,
                intervalDays = 1,
                easeFactor = newEase,
                nextDueEpochDay = todayEpochDay + 1L
            )
        }

        val nextReps = current.repetitions + 1
        val nextInterval = when (current.repetitions) {
            0 -> 1
            1 -> 6
            else -> kotlin.math.round(current.intervalDays * newEase).toInt().coerceAtLeast(1)
        }

        return RepetitionCardState(
            repetitions = nextReps,
            intervalDays = nextInterval,
            easeFactor = newEase,
            nextDueEpochDay = todayEpochDay + nextInterval.toLong()
        )
    }
}
