package ink.inkweave.codetree.core.data

enum class WalCheckpointMode {
    PASSIVE,
    FULL,
    RESTART,
    TRUNCATE,
}

data class WalCheckpointDecision(
    val mode: WalCheckpointMode,
    val reason: String,
)

object WalCheckpointCoordinator {
    fun decide(
        walFrames: Int,
        isAppIdle: Boolean,
        hasActiveReaders: Boolean,
        truncateThresholdFrames: Int = 1000,
    ): WalCheckpointDecision {
        if (isAppIdle && !hasActiveReaders && walFrames >= truncateThresholdFrames) {
            return WalCheckpointDecision(WalCheckpointMode.TRUNCATE, "idle_reclaim_wal")
        }
        if (walFrames >= truncateThresholdFrames) {
            return WalCheckpointDecision(WalCheckpointMode.PASSIVE, "non_blocking_flush")
        }
        return WalCheckpointDecision(WalCheckpointMode.PASSIVE, "below_threshold")
    }
}
