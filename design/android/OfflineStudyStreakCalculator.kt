package ink.inkweave.codetree.core.common

data class StudyStreakSnapshot(
    val currentStreakDays: Int,
    val longestStreakDays: Int,
    val completedToday: Boolean,
    val freezeDaysUsed: Int
)

object OfflineStudyStreakCalculator {
    fun calculate(
        completedEpochDays: Collection<Long>,
        todayEpochDay: Long,
        availableFreezeDays: Int = 0
    ): StudyStreakSnapshot {
        val uniqueDays = completedEpochDays.toSortedSet()
        if (uniqueDays.isEmpty()) {
            return StudyStreakSnapshot(
                currentStreakDays = 0,
                longestStreakDays = 0,
                completedToday = false,
                freezeDaysUsed = 0
            )
        }

        val completedToday = todayEpochDay in uniqueDays
        val longest = computeLongestStreak(uniqueDays)

        var cursor = if (completedToday) todayEpochDay else todayEpochDay - 1
        var freezeRemaining = availableFreezeDays.coerceAtLeast(0)
        var freezeUsed = 0
        var current = 0

        while (true) {
            if (cursor in uniqueDays) {
                current += 1
                cursor -= 1
            } else if (freezeRemaining > 0 && current > 0) {
                freezeRemaining -= 1
                freezeUsed += 1
                cursor -= 1
            } else {
                break
            }
        }

        return StudyStreakSnapshot(
            currentStreakDays = current,
            longestStreakDays = maxOf(longest, current),
            completedToday = completedToday,
            freezeDaysUsed = freezeUsed
        )
    }

    private fun computeLongestStreak(sortedUniqueDays: Set<Long>): Int {
        var best = 0
        var run = 0
        var prev: Long? = null
        for (day in sortedUniqueDays) {
            run = if (prev != null && day == prev + 1) run + 1 else 1
            if (run > best) best = run
            prev = day
        }
        return best
    }
}
