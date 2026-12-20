// 知识云局部子图（k-hop Ego Subgraph）提取器，用于移动端聚焦渲染选中节点邻域。
package ink.inkweave.codetree.feature.learn

import ink.inkweave.codetree.core.model.KnowledgeEdge

data class SubgraphResult(
    val centerTopicId: String,
    val visibleTopicIds: Set<String>,
    val visibleEdges: List<KnowledgeEdge>,
)

object TopicGraphSubtreeExtractor {
    fun extractNeighborhood(
        centerTopicId: String,
        allEdges: List<KnowledgeEdge>,
        maxHops: Int = 2,
        maxNodes: Int = 24,
    ): SubgraphResult {
        require(maxHops >= 0) { "maxHops must be non-negative" }
        require(maxNodes >= 1) { "maxNodes must be >= 1" }

        val adj = mutableMapOf<String, MutableSet<String>>()
        for (edge in allEdges) {
            adj.getOrPut(edge.source) { mutableSetOf() }.add(edge.target)
            adj.getOrPut(edge.target) { mutableSetOf() }.add(edge.source)
        }

        val visited = linkedSetOf(centerTopicId)
        val queue = ArrayDeque<Pair<String, Int>>()
        queue.addLast(centerTopicId to 0)

        while (queue.isNotEmpty() && visited.size < maxNodes) {
            val (cur, depth) = queue.removeFirst()
            if (depth >= maxHops) continue
            for (nxt in adj[cur].orEmpty().sorted()) {
                if (nxt !in visited && visited.size < maxNodes) {
                    visited.add(nxt)
                    queue.addLast(nxt to (depth + 1))
                }
            }
        }

        val subEdges = allEdges.filter { it.source in visited && it.target in visited }
        return SubgraphResult(
            centerTopicId = centerTopicId,
            visibleTopicIds = visited,
            visibleEdges = subEdges,
        )
    }
}
