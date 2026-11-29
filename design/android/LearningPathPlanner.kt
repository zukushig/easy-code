// 学习路径前置依赖解锁与剩余学习时长规划引擎。
package ink.inkweave.codetree.feature.learn

import ink.inkweave.codetree.core.model.EdgeType
import ink.inkweave.codetree.core.model.KnowledgeEdge
import ink.inkweave.codetree.core.model.LearningPath
import ink.inkweave.codetree.core.model.Topic

enum class PathStepState {
    COMPLETED,
    UNLOCKED,
    LOCKED,
}

data class PlannedPathSummary(
    val pathId: String,
    val stepStates: Map<String, PathStepState>,
    val nextRecommendedTopicId: String?,
    val remainingMinutes: Int,
)

object LearningPathPlanner {
    fun plan(
        path: LearningPath,
        topicsById: Map<String, Topic>,
        edges: List<KnowledgeEdge>,
        masteredTopicIds: Set<String>,
    ): PlannedPathSummary {
        val prereqsByTarget = edges
            .filter { it.type == EdgeType.PREREQUISITE }
            .groupBy { it.target }
            .mapValues { (_, list) -> list.map { it.source }.toSet() }

        val states = linkedMapOf<String, PathStepState>()
        var nextRecommended: String? = null
        var remainingMinutes = 0

        for (tid in path.topicIds) {
            val isDone = tid in masteredTopicIds
            val prereqs = prereqsByTarget[tid].orEmpty()
            val allPrereqsDone = prereqs.all { it in masteredTopicIds }
            val state = when {
                isDone -> PathStepState.COMPLETED
                allPrereqsDone -> PathStepState.UNLOCKED
                else -> PathStepState.LOCKED
            }
            states[tid] = state
            if (!isDone) {
                remainingMinutes += topicsById[tid]?.estimatedMinutes ?: 10
                if (nextRecommended == null && state == PathStepState.UNLOCKED) {
                    nextRecommended = tid
                }
            }
        }
        return PlannedPathSummary(
            pathId = path.id,
            stepStates = states,
            nextRecommendedTopicId = nextRecommended,
            remainingMinutes = remainingMinutes,
        )
    }
}
