package ink.inkweave.codetree.core.common

object TopicLearningHeatmapCalculator {
    fun intensityLevel(completedTopics: Int): Int = when {
        completedTopics <= 0 -> 0
        completedTopics == 1 -> 1
        completedTopics <= 3 -> 2
        completedTopics <= 5 -> 3
        else -> 4
    }

    fun buildLevels(dailyCounts: List<Int>): List<Int> =
        dailyCounts.map { intensityLevel(it) }
}
