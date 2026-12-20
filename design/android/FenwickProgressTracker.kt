package ink.inkweave.codetree.feature.learn

class FenwickProgressTracker(private val size: Int) {
    private val tree = IntArray(size + 1)

    fun add(oneBasedDay: Int, delta: Int) {
        require(oneBasedDay in 1..size) { "Day index out of bounds: $oneBasedDay" }
        var idx = oneBasedDay
        while (idx <= size) {
            tree[idx] += delta
            idx += idx and -idx
        }
    }

    fun prefixSum(oneBasedDay: Int): Int {
        require(oneBasedDay in 0..size) { "Day index out of bounds: $oneBasedDay" }
        var idx = oneBasedDay
        var sum = 0
        while (idx > 0) {
            sum += tree[idx]
            idx -= idx and -idx
        }
        return sum
    }

    fun rangeSum(startDay: Int, endDay: Int): Int {
        if (endDay < startDay) return 0
        return prefixSum(endDay) - prefixSum(startDay - 1)
    }
}
