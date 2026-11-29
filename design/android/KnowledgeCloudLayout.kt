// 知识云图确定性有界 BFS 布局算法，严格对应 docs/09-VISUAL-DESIGN.md 第 6.3 节。
package ink.inkweave.codetree.feature.learn

import ink.inkweave.codetree.core.designsystem.InkWeaveTokens
import ink.inkweave.codetree.core.model.TopicEdge
import kotlin.math.PI
import kotlin.math.cos
import kotlin.math.sin

data class CloudNodePlacement(
    val id: String,
    val ring: Int,
    val x: Float,
    val y: Float,
    val isAggregate: Boolean = false,
    val aggregateCount: Int = 0,
)

object KnowledgeCloudLayout {
    private val relationPriority = mapOf(
        "prerequisite" to 0,
        "related" to 1,
        "appliedIn" to 2,
        "confusedWith" to 3,
    )

    fun compute(
        rootId: String,
        edges: List<TopicEdge>,
        viewportShortSidePx: Float,
    ): List<CloudNodePlacement> {
        val placements = mutableListOf(CloudNodePlacement(id = rootId, ring = 0, x = 0f, y = 0f))
        val visited = hashSetOf(rootId)

        val primaryNeighbors = edges
            .mapNotNull { edge ->
                when {
                    edge.source == rootId -> edge.target to (relationPriority[edge.type] ?: 9)
                    edge.target == rootId -> edge.source to (relationPriority[edge.type] ?: 9)
                    else -> null
                }
            }
            .distinctBy { it.first }
            .sortedWith(compareBy({ it.second }, { it.first }))
            .map { it.first }

        val maxPrimary = InkWeaveTokens.Cloud.DEFAULT_PRIMARY_LIMIT
        val visiblePrimary = primaryNeighbors.take(maxPrimary)
        val overflowPrimary = (primaryNeighbors.size - visiblePrimary.size).coerceAtLeast(0)
        val primarySlots = visiblePrimary.size + if (overflowPrimary > 0) 1 else 0
        val r1 = viewportShortSidePx * InkWeaveTokens.Cloud.PRIMARY_RADIUS_FACTOR

        visiblePrimary.forEachIndexed { index, nodeId ->
            visited.add(nodeId)
            val angle = (-90.0 + 360.0 * index / primarySlots.coerceAtLeast(1)) * PI / 180.0
            placements += CloudNodePlacement(
                id = nodeId,
                ring = 1,
                x = (r1 * cos(angle)).toFloat(),
                y = (r1 * sin(angle)).toFloat(),
            )
        }
        if (overflowPrimary > 0) {
            val angle = (-90.0 + 360.0 * visiblePrimary.size / primarySlots) * PI / 180.0
            placements += CloudNodePlacement(
                id = "aggregate.ring1",
                ring = 1,
                x = (r1 * cos(angle)).toFloat(),
                y = (r1 * sin(angle)).toFloat(),
                isAggregate = true,
                aggregateCount = overflowPrimary,
            )
        }

        val secondaryCandidates = mutableListOf<String>()
        for (pId in visiblePrimary) {
            val next = edges
                .mapNotNull { edge ->
                    when {
                        edge.source == pId -> edge.target
                        edge.target == pId -> edge.source
                        else -> null
                    }
                }
                .filter { it !in visited }
                .distinct()
                .sorted()
            for (cand in next) {
                if (visited.add(cand)) {
                    secondaryCandidates += cand
                }
            }
        }

        val visibleSecondary = secondaryCandidates.take(InkWeaveTokens.Cloud.DEFAULT_SECONDARY_LIMIT)
        val r2 = viewportShortSidePx * InkWeaveTokens.Cloud.SECONDARY_RADIUS_FACTOR
        visibleSecondary.forEachIndexed { index, nodeId ->
            val angle = (-90.0 + 360.0 * index / visibleSecondary.size.coerceAtLeast(1)) * PI / 180.0
            placements += CloudNodePlacement(
                id = nodeId,
                ring = 2,
                x = (r2 * cos(angle)).toFloat(),
                y = (r2 * sin(angle)).toFloat(),
            )
        }

        return placements.take(InkWeaveTokens.Cloud.DEFAULT_VISIBLE_LIMIT)
    }
}
