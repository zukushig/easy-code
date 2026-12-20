package ink.inkweave.codetree.feature.learn

object MonotonicQueueWindowSolver {
    fun slidingWindowMax(values: IntArray, windowSize: Int): IntArray {
        require(windowSize > 0 && windowSize <= values.size) { "Invalid window size: $windowSize" }
        val result = IntArray(values.size - windowSize + 1)
        val deque = ArrayDeque<Int>()
        for (i in values.indices) {
            while (deque.isNotEmpty() && deque.first() <= i - windowSize) {
                deque.removeFirst()
            }
            while (deque.isNotEmpty() && values[deque.last()] <= values[i]) {
                deque.removeLast()
            }
            deque.addLast(i)
            if (i >= windowSize - 1) {
                result[i - windowSize + 1] = values[deque.first()]
            }
        }
        return result
    }
}
