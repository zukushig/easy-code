// 知识包安装前依赖图拓扑排序与循环依赖/缺失依赖校验器。
package ink.inkweave.codetree.feature.packs

data class PackDependencyNode(
    val packId: String,
    val dependencies: List<String>,
)

data class DependencyCheckResult(
    val valid: Boolean,
    val installOrder: List<String>,
    val missingDependencies: List<String> = emptyList(),
    val cycleDetected: Boolean = false,
)

object PackDependencyResolver {
    fun resolveInstallOrder(nodes: List<PackDependencyNode>): DependencyCheckResult {
        val byId = nodes.associateBy { it.packId }
        val missing = nodes
            .flatMap { it.dependencies }
            .filter { it !in byId }
            .distinct()
            .sorted()
        if (missing.isNotEmpty()) {
            return DependencyCheckResult(
                valid = false,
                installOrder = emptyList(),
                missingDependencies = missing,
            )
        }

        val inDegree = nodes.associate { it.packId to it.dependencies.size }.toMutableMap()
        val dependents = mutableMapOf<String, MutableList<String>>()
        for (node in nodes) {
            for (dep in node.dependencies) {
                dependents.getOrPut(dep) { mutableListOf() }.add(node.packId)
            }
        }

        val queue = ArrayDeque(inDegree.filterValues { it == 0 }.keys.sorted())
        val order = mutableListOf<String>()
        while (queue.isNotEmpty()) {
            val cur = queue.removeFirst()
            order.add(cur)
            for (next in dependents[cur].orEmpty().sorted()) {
                val updated = (inDegree[next] ?: 0) - 1
                inDegree[next] = updated
                if (updated == 0) queue.addLast(next)
            }
        }

        val hasCycle = order.size != nodes.size
        return DependencyCheckResult(
            valid = !hasCycle,
            installOrder = if (hasCycle) emptyList() else order,
            cycleDetected = hasCycle,
        )
    }
}
