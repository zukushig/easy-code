package ink.inkweave.codetree.feature.learn

class HeavyLightPathQuerySolver(
    private val nodeValues: IntArray,
    edges: List<Pair<Int, Int>>,
    root: Int = 0,
) {
    private val n = nodeValues.size
    private val adj = Array(n) { mutableListOf<Int>() }
    private val parent = IntArray(n) { -1 }
    private val depth = IntArray(n)
    private val size = IntArray(n)
    private val heavy = IntArray(n) { -1 }
    private val head = IntArray(n)
    private val pos = IntArray(n)
    private val flatValues = IntArray(n)
    private var timer = 0

    init {
        for ((u, v) in edges) {
            adj[u].add(v)
            adj[v].add(u)
        }
        dfsSize(root, -1, 0)
        dfsDecompose(root, root)
    }

    private fun dfsSize(u: Int, p: Int, d: Int): Int {
        parent[u] = p
        depth[u] = d
        size[u] = 1
        var maxChildSize = 0
        for (v in adj[u]) {
            if (v == p) continue
            val childSize = dfsSize(v, u, d + 1)
            size[u] += childSize
            if (childSize > maxChildSize) {
                maxChildSize = childSize
                heavy[u] = v
            }
        }
        return size[u]
    }

    private fun dfsDecompose(u: Int, chainHead: Int) {
        head[u] = chainHead
        pos[u] = timer
        flatValues[timer] = nodeValues[u]
        timer += 1
        val h = heavy[u]
        if (h != -1) {
            dfsDecompose(h, chainHead)
        }
        for (v in adj[u]) {
            if (v != parent[u] && v != h) {
                dfsDecompose(v, v)
            }
        }
    }

    fun queryPathSum(startU: Int, startV: Int): Int {
        var u = startU
        var v = startV
        var sum = 0
        while (head[u] != head[v]) {
            if (depth[head[u]] < depth[head[v]]) {
                val tmp = u
                u = v
                v = tmp
            }
            for (i in pos[head[u]]..pos[u]) {
                sum += flatValues[i]
            }
            u = parent[head[u]]
        }
        if (depth[u] > depth[v]) {
            val tmp = u
            u = v
            v = tmp
        }
        for (i in pos[u]..pos[v]) {
            sum += flatValues[i]
        }
        return sum
    }
}
