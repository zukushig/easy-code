package ink.inkweave.codetree.feature.learn

class DinicFlowGraphSolver(private val nodeCount: Int) {
    private class Edge(val to: Int, val rev: Int, var cap: Int)

    private val graph = Array(nodeCount) { ArrayList<Edge>() }
    private val level = IntArray(nodeCount)
    private val curArc = IntArray(nodeCount)

    fun addEdge(from: Int, to: Int, capacity: Int) {
        require(capacity >= 0)
        val fwd = Edge(to, graph[to].size, capacity)
        val rev = Edge(from, graph[from].size, 0)
        graph[from].add(fwd)
        graph[to].add(rev)
    }

    private fun bfs(source: Int, sink: Int): Boolean {
        level.fill(-1)
        val queue = ArrayDeque<Int>()
        level[source] = 0
        queue.addLast(source)
        while (queue.isNotEmpty()) {
            val u = queue.removeFirst()
            for (e in graph[u]) {
                if (e.cap > 0 && level[e.to] < 0) {
                    level[e.to] = level[u] + 1
                    queue.addLast(e.to)
                }
            }
        }
        return level[sink] >= 0
    }

    private fun dfs(u: Int, sink: Int, pushed: Int): Int {
        if (pushed == 0 || u == sink) return pushed
        while (curArc[u] < graph[u].size) {
            val e = graph[u][curArc[u]]
            if (e.cap > 0 && level[e.to] == level[u] + 1) {
                val tr = dfs(e.to, sink, minOf(pushed, e.cap))
                if (tr > 0) {
                    e.cap -= tr
                    graph[e.to][e.rev].cap += tr
                    return tr
                }
            }
            curArc[u]++
        }
        return 0
    }

    fun maxFlow(source: Int, sink: Int): Int {
        var total = 0
        while (bfs(source, sink)) {
            curArc.fill(0)
            while (true) {
                val pushed = dfs(source, sink, Int.MAX_VALUE)
                if (pushed == 0) break
                total += pushed
            }
        }
        return total
    }
}
