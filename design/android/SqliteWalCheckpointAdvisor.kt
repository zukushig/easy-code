package ink.inkweave.codetree.core.common

enum class WalCheckpointMode {
    NONE,
    PASSIVE,
    TRUNCATE,
}

data class WalCheckpointPlan(
    val mode: WalCheckpointMode,
    val shouldRunIncrementalVacuum: Boolean,
    val reason: String,
)

object SqliteWalCheckpointAdvisor {
    fun advise(
        walPages: Int,
        autoCheckpointPages: Int = 1000,
        activeReaders: Int = 0,
        freelistPages: Int = 0,
        vacuumThresholdPages: Int = 256,
    ): WalCheckpointPlan {
        val needVacuum = freelistPages >= vacuumThresholdPages
        if (walPages < autoCheckpointPages) {
            return WalCheckpointPlan(
                mode = WalCheckpointMode.NONE,
                shouldRunIncrementalVacuum = needVacuum,
                reason = "WAL page count ($walPages) below threshold ($autoCheckpointPages)",
            )
        }
        return if (activeReaders == 0 && walPages >= autoCheckpointPages * 2) {
            WalCheckpointPlan(
                mode = WalCheckpointMode.TRUNCATE,
                shouldRunIncrementalVacuum = needVacuum,
                reason = "No active readers and WAL backlog >= 2x threshold; truncating WAL file",
            )
        } else {
            WalCheckpointPlan(
                mode = WalCheckpointMode.PASSIVE,
                shouldRunIncrementalVacuum = needVacuum,
                reason = "Running non-blocking PASSIVE checkpoint with $activeReaders active reader(s)",
            )
        }
    }
}
