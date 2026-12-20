package ink.inkweave.codetree.feature.learn

class SegmentTreeMasteryRangeIndex(private val n: Int) {
    private val sumTree = IntArray(4 * n.coerceAtLeast(1))
    private val lazyTree = IntArray(4 * n.coerceAtLeast(1))

    fun rangeAdd(ql: Int, qr: Int, delta: Int) {
        if (n <= 0 || ql > qr) return
        update(1, 0, n - 1, ql.coerceAtLeast(0), qr.coerceAtMost(n - 1), delta)
    }

    fun rangeSum(ql: Int, qr: Int): Int {
        if (n <= 0 || ql > qr) return 0
        return query(1, 0, n - 1, ql.coerceAtLeast(0), qr.coerceAtMost(n - 1))
    }

    private fun pushDown(node: Int, left: Int, right: Int) {
        val tag = lazyTree[node]
        if (tag == 0 || left == right) return
        val mid = (left + right) ushr 1
        val lc = node shl 1
        val rc = lc or 1
        sumTree[lc] += tag * (mid - left + 1)
        lazyTree[lc] += tag
        sumTree[rc] += tag * (right - mid)
        lazyTree[rc] += tag
        lazyTree[node] = 0
    }

    private fun update(node: Int, left: Int, right: Int, ql: Int, qr: Int, delta: Int) {
        if (ql <= left && right <= qr) {
            sumTree[node] += delta * (right - left + 1)
            lazyTree[node] += delta
            return
        }
        pushDown(node, left, right)
        val mid = (left + right) ushr 1
        if (ql <= mid) update(node shl 1, left, mid, ql, qr, delta)
        if (qr > mid) update((node shl 1) or 1, mid + 1, right, ql, qr, delta)
        sumTree[node] = sumTree[node shl 1] + sumTree[(node shl 1) or 1]
    }

    private fun query(node: Int, left: Int, right: Int, ql: Int, qr: Int): Int {
        if (ql <= left && right <= qr) return sumTree[node]
        pushDown(node, left, right)
        val mid = (left + right) ushr 1
        var total = 0
        if (ql <= mid) total += query(node shl 1, left, mid, ql, qr)
        if (qr > mid) total += query((node shl 1) or 1, mid + 1, right, ql, qr)
        return total
    }
}
