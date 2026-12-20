// 个性化下一节点推荐引擎：综合前置解锁、同领域延续与逾期复习权重排序。
package ink.inkweave.codetree.feature.learn

import ink.inkweave.codetree.core.model.EdgeType
import ink.inkweave.codetree.core.model.KnowledgeEdge
import ink.inkweave.codetree.core.model.Topic

enum class RecommendationReason {
    PREREQUISITE_UNLOCKED,
    CONTINUE_DOMAIN,
    OVERDUE_REVIEW,
}

data class TopicRecommendation(
    val topicId: String,
    val score: Int,
    val reason: RecommendationReason,
)

object TopicRecommendationEngine {
    fun recommendTop(
        topics: List<Topic>,
        edges: List<KnowledgeEdge>,
        masteredIds: Set<String>,
        overdueIds: Set<String>,
        preferredDomain: String?,
        limit: Int = 3,
    ): List<TopicRecommendation> {
        val prereqs = edges
            .filter { it.type == EdgeType.PREREQUISITE }
            .groupBy { it.target }
            .mapValues { (_, list) -> list.map { it.source }.toSet() }

        return topics
            .filter { it.id !in masteredIds || it.id in overdueIds }
            .mapNotNull { t ->
                val reqs = prereqs[t.id].orEmpty()
                if (t.id !in masteredIds && !reqs.all { it in masteredIds }) {
                    return@mapNotNull null
                }
                val (score, reason) = when {
                    t.id in overdueIds -> 100 to RecommendationReason.OVERDUE_REVIEW
                    preferredDomain != null && t.domain == preferredDomain -> 80 to RecommendationReason.CONTINUE_DOMAIN
                    else -> 60 to RecommendationReason.PREREQUISITE_UNLOCKED
                }
                TopicRecommendation(t.id, score, reason)
            }
            .sortedWith(compareByDescending<TopicRecommendation> { it.score }.thenBy { it.topicId })
            .take(limit)
    }
}
