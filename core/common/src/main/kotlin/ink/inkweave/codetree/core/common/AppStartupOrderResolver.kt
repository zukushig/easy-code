package ink.inkweave.codetree.core.common

object AppStartupOrderResolver {
    fun resolveOrder(dependencies: Map<String, List<String>>): List<String> {
        val inDegree = HashMap<String, Int>()
        val dependents = HashMap<String, MutableList<String>>()
        for ((node, deps) in dependencies) {
            inDegree.putIfAbsent(node, 0)
            for (dep in deps) {
                inDegree.putIfAbsent(dep, 0)
                dependents.getOrPut(dep) { ArrayList() }.add(node)
                inDegree[node] = (inDegree[node] ?: 0) + 1
            }
        }
        val queue = ArrayDeque<String>()
        for (node in inDegree.keys.sorted()) {
            if (inDegree[node] == 0) queue.addLast(node)
        }
        val order = ArrayList<String>(inDegree.size)
        while (queue.isNotEmpty()) {
            val cur = queue.removeFirst()
            order.add(cur)
            for (next in dependents[cur].orEmpty()) {
                val updated = (inDegree[next] ?: 0) - 1
                inDegree[next] = updated
                if (updated == 0) queue.addLast(next)
            }
        }
        require(order.size == inDegree.size) { "Cycle detected in App Startup initializer graph" }
        return order
    }
}
