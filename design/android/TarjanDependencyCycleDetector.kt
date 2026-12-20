package ink.inkweave.codetree.feature.learn

class TarjanDependencyCycleDetector(private val nodeCount: Int) {
    fun findCycleComponents(adjacency: List<List<Int>>): List<List<Int>> {
        val dfn = IntArray(nodeCount)
        val low = IntArray(nodeCount)
        val onStack = BooleanArray(nodeCount)
        val stack = ArrayDeque<Int>()
        val sccs = ArrayList<List<Int>>()
        var timer = 0

        fun dfs(u: Int) {
            timer++
            dfn[u] = timer
            low[u] = timer
            stack.addLast(u)
            onStack[u] = true
            for (v in adjacency[u]) {
                if (dfn[v] == 0) {
                    dfs(v)
                    if (low[v] < low[u]) low[u] = low[v]
                } else if (onStack[v]) {
                    if (dfn[v] < low[u]) low[u] = dfn[v]
                }
            }
            if (low[u] == dfn[u]) {
                val comp = ArrayList<Int>()
                while (true) {
                    val x = stack.removeLast()
                    onStack[x] = false
                    comp.add(x)
                    if (x == u) break
                }
                if (comp.size > 1 || (comp.size == 1 && comp[0] in adjacency[comp[0]])) {
                    sccs.add(comp)
                }
            }
        }

        for (i in 0 until nodeCount) {
            if (dfn[i] == 0) dfs(i)
        }
        return sccs
    }
}
