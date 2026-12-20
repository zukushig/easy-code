package ink.inkweave.codetree.feature.learn

object MonotonicWindowMasteryTracker {
    fun slidingWindowMax(values: IntArray, windowSize: Int): IntArray {
        require(windowSize > 0) { "windowSize must be positive" }
        if (values.size < windowSize) return intArrayOf()
        val dq = ArrayDeque<Int>()
        val result = IntArray(values.size - windowSize + 1)
        var outIdx = 0
        for (i in values.indices) {
            while (dq.isNotEmpty() && dq.first() <= i - windowSize) {
                dq.removeFirst()
            }
            while (dq.isNotEmpty() && values[dq.last()] <= values[i]) {
                dq.removeLast()
            }
            dq.addLast(i)
            if (i >= windowSize - 1) {
                result[outIdx++] = values[dq.first()]
            }
        }
        return result
    }
}
