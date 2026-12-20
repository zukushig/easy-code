package ink.inkweave.codetree.feature.packs

data class PendingPackDelta(
    val packId: String,
    val deltaBytes: Long,
    val priority: Int,
)

data class DeltaQueueSchedule(
    val accepted: List<PendingPackDelta>,
    val deferred: List<PendingPackDelta>,
    val totalScheduledBytes: Long,
)

object OfflinePackDeltaQueue {
    fun scheduleWithinBudget(
        pending: List<PendingPackDelta>,
        availableBudgetBytes: Long,
    ): DeltaQueueSchedule {
        val sorted = pending.sortedWith(compareByDescending<PendingPackDelta> { it.priority }.thenBy { it.packId })
        val accepted = mutableListOf<PendingPackDelta>()
        val deferred = mutableListOf<PendingPackDelta>()
        var used = 0L
        for (item in sorted) {
            if (used + item.deltaBytes <= availableBudgetBytes) {
                accepted.add(item)
                used += item.deltaBytes
            } else {
                deferred.add(item)
            }
        }
        return DeltaQueueSchedule(accepted = accepted, deferred = deferred, totalScheduledBytes = used)
    }
}
