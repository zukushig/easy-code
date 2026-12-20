package ink.inkweave.codetree.feature.learn

data class MinCostMaxFlowResult(
    val maxFlow: Int,
    val minCost: Int,
)

class MinCostMaxFlowSpfaSolver(private val nodeCount: Int) {
    private data class Edge(
        val to: Int,
        val rev: Int,
        var cap: Int,
        val cost: Int,
    )

    private val graph = Array(nodeCount) { mutableListOf<Edge>() }

    fun addEdge(from: Int, to: Int, cap: Int, cost: Int) {
        val fwd = Edge(to = to, rev = graph[to].size, cap = cap, cost = cost)
        val rev = Edge(to = from, rev = graph[from].size, cap = 0, cost = -cost)
        graph[from].add(fwd)
        graph[to].add(rev)
    }

    fun solve(source: Int, sink: Int): MinCostMaxFlowResult {
        var totalFlow = 0
        var totalCost = 0
        val dist = IntArray(nodeCount)
        val parentNode = IntArray(nodeCount)
        val parentEdge = IntArray(nodeCount)
        val inQueue = BooleanArray(nodeCount)
        val queue = ArrayDeque<Int>()

        while (true) {
            dist.fill(Int.MAX_VALUE / 4)
            inQueue.fill(false)
            queue.clear()

            dist[source] = 0
            queue.addLast(source)
            inQueue[source] = true

            while (queue.isNotEmpty()) {
                val u = queue.removeFirst()
                inQueue[u] = false
                for (i in graph[u].indices) {
                    val e = graph[u][i]
                    if (e.cap > 0 && dist[u] + e.cost < dist[e.to]) {
                        dist[e.to] = dist[u] + e.cost
                        parentNode[e.to] = u
                        parentEdge[e.to] = i
                        if (!inQueue[e.to]) {
                            queue.addLast(e.to)
                            inQueue[e.to] = true
                        }
                    }
                }
            }

            if (dist[sink] >= Int.MAX_VALUE / 4) break

            var push = Int.MAX_VALUE
            var v = sink
            while (v != source) {
                val u = parentNode[v]
                val e = graph[u][parentEdge[v]]
                push = minOf(push, e.cap)
                v = u
            }

            v = sink
            while (v != source) {
                val u = parentNode[v]
                val e = graph[u][parentEdge[v]]
                e.cap -= push
                graph[v][e.rev].cap += push
                v = u
            }

            totalFlow += push
            totalCost += push * dist[sink]
        }

        return MinCostMaxFlowResult(maxFlow = totalFlow, minCost = totalCost)
    }
}
