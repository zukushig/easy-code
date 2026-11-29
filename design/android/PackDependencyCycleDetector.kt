package ink.inkweave.codetree.core.common

object PackDependencyCycleDetector {
    fun hasCycle(graph: Map<String, List<String>>): Boolean {
        val state = HashMap<String, Int>() // 0=unvisited, 1=visiting, 2=visited

        fun dfs(node: String): Boolean {
            when (state[node]) {
                1 -> return true
                2 -> return false
            }
            state[node] = 1
            for (next in graph[node].orEmpty()) {
                if (dfs(next)) return true
            }
            state[node] = 2
            return false
        }

        return graph.keys.any { state[it] == null && dfs(it) }
    }
}
