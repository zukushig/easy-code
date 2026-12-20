package ink.inkweave.codetree.feature.learn

import kotlin.random.Random

class FhqTreapIntervalSequence(seed: Int = 20320) {
    private class Node(
        val value: Int,
        val priority: Int,
        var size: Int = 1,
        var reversed: Boolean = false,
        var left: Node? = null,
        var right: Node? = null,
    )

    private val rng = Random(seed)
    private var root: Node? = null

    private fun sizeOf(n: Node?): Int = n?.size ?: 0

    private fun pull(n: Node) {
        n.size = 1 + sizeOf(n.left) + sizeOf(n.right)
    }

    private fun push(n: Node?) {
        if (n == null || !n.reversed) return
        val tmp = n.left
        n.left = n.right
        n.right = tmp
        n.left?.let { it.reversed = !it.reversed }
        n.right?.let { it.reversed = !it.reversed }
        n.reversed = false
    }

    private fun splitBySize(n: Node?, k: Int): Pair<Node?, Node?> {
        if (n == null) return null to null
        push(n)
        val leftSize = sizeOf(n.left)
        return if (k <= leftSize) {
            val (ll, lr) = splitBySize(n.left, k)
            n.left = lr
            pull(n)
            ll to n
        } else {
            val (rl, rr) = splitBySize(n.right, k - leftSize - 1)
            n.right = rl
            pull(n)
            n to rr
        }
    }

    private fun merge(a: Node?, b: Node?): Node? {
        if (a == null) return b
        if (b == null) return a
        push(a)
        push(b)
        return if (a.priority > b.priority) {
            a.right = merge(a.right, b)
            pull(a)
            a
        } else {
            b.left = merge(a, b.left)
            pull(b)
            b
        }
    }

    fun append(value: Int) {
        root = merge(root, Node(value = value, priority = rng.nextInt()))
    }

    fun reverseRange(leftInclusive: Int, rightInclusive: Int) {
        require(leftInclusive in 0..rightInclusive && rightInclusive < sizeOf(root)) {
            "Invalid range [$leftInclusive, $rightInclusive]"
        }
        val (a, bc) = splitBySize(root, leftInclusive)
        val (b, c) = splitBySize(bc, rightInclusive - leftInclusive + 1)
        b?.let { it.reversed = !it.reversed }
        root = merge(a, merge(b, c))
    }

    fun toList(): List<Int> {
        val out = mutableListOf<Int>()
        fun dfs(n: Node?) {
            if (n == null) return
            push(n)
            dfs(n.left)
            out.add(n.value)
            dfs(n.right)
        }
        dfs(root)
        return out
    }
}
