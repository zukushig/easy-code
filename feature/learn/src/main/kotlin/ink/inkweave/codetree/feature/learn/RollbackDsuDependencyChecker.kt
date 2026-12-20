package ink.inkweave.codetree.feature.learn

class RollbackDsuDependencyChecker(nodeCount: Int) {
    private val parent = IntArray(nodeCount) { it }
    private val size = IntArray(nodeCount) { 1 }
    private val history = ArrayDeque<Triple<Int, Int, Int>>()
    var componentCount: Int = nodeCount
        private set

    fun find(x: Int): Int {
        var cur = x
        while (parent[cur] != cur) {
            cur = parent[cur]
        }
        return cur
    }

    fun union(a: Int, b: Int): Boolean {
        var ra = find(a)
        var rb = find(b)
        if (ra == rb) return false
        if (size[ra] < size[rb]) {
            val tmp = ra
            ra = rb
            rb = tmp
        }
        history.addLast(Triple(rb, parent[rb], size[ra]))
        parent[rb] = ra
        size[ra] += size[rb]
        componentCount -= 1
        return true
    }

    fun snapshot(): Int = history.size

    fun rollbackTo(mark: Int) {
        while (history.size > mark) {
            val (child, oldParent, oldSize) = history.removeLast()
            val bigRoot = parent[child]
            size[bigRoot] = oldSize
            parent[child] = oldParent
            componentCount += 1
        }
    }
}
