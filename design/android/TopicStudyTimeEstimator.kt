package ink.inkweave.codetree.feature.ui

data class StudyPaceEstimate(
    val remainingTopics: Int,
    val remainingMinutes: Int,
    val estimatedDays: Int
)

object TopicStudyTimeEstimator {
    fun estimate(
        topicMinutes: List<Int>,
        completedIndices: Set<Int>,
        dailyBudgetMinutes: Int = 30
    ): StudyPaceEstimate {
        val safeBudget = dailyBudgetMinutes.coerceAtLeast(5)
        var remTopics = 0
        var remMinutes = 0
        topicMinutes.forEachIndexed { idx, mins ->
            if (idx !in completedIndices) {
                remTopics += 1
                remMinutes += mins.coerceAtLeast(1)
            }
        }
        val days = if (remMinutes == 0) 0 else (remMinutes + safeBudget - 1) / safeBudget
        return StudyPaceEstimate(
            remainingTopics = remTopics,
            remainingMinutes = remMinutes,
            estimatedDays = days
        )
    }
}
