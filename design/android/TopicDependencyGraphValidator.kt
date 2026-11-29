package ink.inkweave.codetree.core.common

data class TopicEdgeSpec(
    val fromTopicId: String,
    val toTopicId: String,
    val relation: String = "prerequisite"
)

data class GraphValidationResult(
    val isValidDag: Boolean,
    val topologicalOrder: List<String>,
    val missingNodeIds: List<String>,
    val cycleNodeIds: List<String>
)

object TopicDependencyGraphValidator {
    fun validate(
        topicIds: Collection<String>,
        edges: Collection<TopicEdgeSpec>
    ): GraphValidationResult {
        val nodeSet = topicIds.toSortedSet()
        val missing = sortedSetOf<String>()
        val adj = nodeSet.associateWith { mutableListOf<String>() }
        val inDegree = nodeSet.associateWith { 0 }.toMutableMap()

        for (edge in edges) {
            if (edge.fromTopicId !in nodeSet) missing += edge.fromTopicId
            if (edge.toTopicId !in nodeSet) missing += edge.toTopicId
            if (edge.fromTopicId in nodeSet && edge.toTopicId in nodeSet) {
                adj.getValue(edge.fromTopicId).add(edge.toTopicId)
                inDegree[edge.toTopicId] = inDegree.getValue(edge.toTopicId) + 1
            }
        }

        val queue = ArrayDeque<String>()
        for (id in nodeSet) {
            if (inDegree.getValue(id) == 0) queue.addLast(id)
        }

        val order = mutableListOf<String>()
        while (queue.isNotEmpty()) {
            val current = queue.removeFirst()
            order += current
            for (next in adj.getValue(current).sorted()) {
                val updated = inDegree.getValue(next) - 1
                inDegree[next] = updated
                if (updated == 0) queue.addLast(next)
            }
        }

        val remaining = nodeSet.filter { it !in order }
        return GraphValidationResult(
            isValidDag = missing.isEmpty() && remaining.isEmpty(),
            topologicalOrder = if (remaining.isEmpty()) order else emptyList(),
            missingNodeIds = missing.toList(),
            cycleNodeIds = remaining
        )
    }
}
