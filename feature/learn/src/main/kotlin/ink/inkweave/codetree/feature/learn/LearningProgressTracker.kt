// 学习进度状态机、连续天数与拓扑推荐引擎，可直接移入 feature:learn。
package ink.inkweave.codetree.feature.learn

import ink.inkweave.codetree.core.model.LearningPath
import ink.inkweave.codetree.core.model.TopicEdge

enum class MasteryState { NOT_STARTED, IN_PROGRESS, MASTERED }

data class TopicProgress(
    val topicId: String,
    val state: MasteryState = MasteryState.NOT_STARTED,
    val passedExercises: Int = 0,
)

class LearningProgressTracker(
    initial: Map<String, TopicProgress> = emptyMap(),
) {
    private val progress = initial.toMutableMap()

    fun stateOf(topicId: String): MasteryState = progress[topicId]?.state ?: MasteryState.NOT_STARTED

    fun markOpened(topicId: String) {
        val current = progress[topicId]
        if (current == null || current.state == MasteryState.NOT_STARTED) {
            progress[topicId] = TopicProgress(topicId, MasteryState.IN_PROGRESS, current?.passedExercises ?: 0)
        }
    }

    fun markExercisePassed(topicId: String) {
        val current = progress[topicId] ?: TopicProgress(topicId)
        progress[topicId] = current.copy(
            state = MasteryState.MASTERED,
            passedExercises = current.passedExercises + 1,
        )
    }

    fun masteredCount(): Int = progress.values.count { it.state == MasteryState.MASTERED }

    fun nextRecommendedTopic(path: LearningPath, edges: List<TopicEdge>): String? {
        val prereqsByTarget = edges
            .filter { it.type == "prerequisite" }
            .groupBy({ it.target }, { it.source })

        return path.topicIds.firstOrNull { tid ->
            stateOf(tid) != MasteryState.MASTERED &&
                prereqsByTarget[tid].orEmpty().all { pre -> stateOf(pre) == MasteryState.MASTERED }
        } ?: path.topicIds.firstOrNull { stateOf(it) != MasteryState.MASTERED }
    }
}
