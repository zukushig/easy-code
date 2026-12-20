package ink.inkweave.codetree.feature.learn

class HeavyLightPathPlanner(
    private val nodeCount: Int,
    adjacency: List<List<Int>>,
    root: Int = 0,
) {
    private val parent = IntArray(nodeCount) { -1 }
    private val depth = IntArray(nodeCount)
    private val heavy = IntArray(nodeCount) { -1 }
    private val head = IntArray(nodeCount)
    private val subSize = IntArray(nodeCount)

    init {
        dfsSize(root, -1, adjacency)
        dfsChain(root, root, adjacency)
    }

    private fun dfsSize(u: Int, p: Int, adj: List<List<Int>>): Int {
        parent[u] = p
        subSize[u] = 1
        var maxChildSize = 0
        for (v in adj[u]) {
            if (v == p) continue
            depth[v] = depth[u] + 1
            val sz = dfsSize(v, u, adj)
            subSize[u] += sz
            if (sz > maxChildSize) {
                maxChildSize = sz
                heavy[u] = v
            }
        }
        return subSize[u]
    }

    private fun dfsChain(u: Int, h: Int, adj: List<List<Int>>) {
        head[u] = h
        if (heavy[u] != -1) {
            dfsChain(heavy[u], h, adj)
        }
        for (v in adj[u]) {
            if (v != parent[u] && v != heavy[u]) {
                dfsChain(v, v, adj)
            }
        }
    }

    fun lca(a: Int, b: Int): Int {
        var u = a
        var v = b
        while (head[u] != head[v]) {
            if (depth[head[u]] < depth[head[v]]) {
                val tmp = u
                u = v
                v = tmp
            }
            u = parent[head[u]]
        }
        return if (depth[u] < depth[v]) u else v
    }
}
