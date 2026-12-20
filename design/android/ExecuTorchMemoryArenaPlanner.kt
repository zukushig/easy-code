package ink.inkweave.codetree.feature.ai

data class TensorLiveness(
    val startStep: Int,
    val endStep: Int,
    val sizeBytes: Long,
)

object ExecuTorchMemoryArenaPlanner {
    fun computePeakArenaBytes(tensors: List<TensorLiveness>): Long {
        if (tensors.isEmpty()) return 0L
        val events = ArrayList<Pair<Int, Long>>(tensors.size * 2)
        for (t in tensors) {
            require(t.startStep <= t.endStep && t.sizeBytes >= 0L)
            events.add(t.startStep to t.sizeBytes)
            events.add((t.endStep + 1) to -t.sizeBytes)
        }
        events.sortWith(compareBy<Pair<Int, Long>> { it.first }.thenBy { it.second })
        var current = 0L
        var peak = 0L
        for ((_, delta) in events) {
            current += delta
            if (current > peak) peak = current
        }
        return peak
    }
}
