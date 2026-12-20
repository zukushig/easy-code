package ink.inkweave.codetree.core.common

enum class ThermalAction {
    NORMAL,
    REDUCE_BATCH_AND_THREADS,
    SUSPEND_HEAVY_INFERENCE,
}

data class ThermalDispatchPlan(
    val action: ThermalAction,
    val maxWorkerThreads: Int,
    val maxBatchSize: Int,
)

object ThermalThrottlingGovernor {
    fun evaluate(
        skinTempCelsius: Double,
        isPowerSaveMode: Boolean = false,
        maxSkinTempCelsius: Double = 42.0,
        criticalShutdownCelsius: Double = 46.0,
        defaultThreads: Int = 4,
        defaultBatchSize: Int = 8,
    ): ThermalDispatchPlan {
        if (skinTempCelsius >= criticalShutdownCelsius) {
            return ThermalDispatchPlan(
                action = ThermalAction.SUSPEND_HEAVY_INFERENCE,
                maxWorkerThreads = 1,
                maxBatchSize = 1,
            )
        }
        if (skinTempCelsius >= maxSkinTempCelsius || isPowerSaveMode) {
            return ThermalDispatchPlan(
                action = ThermalAction.REDUCE_BATCH_AND_THREADS,
                maxWorkerThreads = maxOf(1, defaultThreads / 2),
                maxBatchSize = maxOf(1, defaultBatchSize / 2),
            )
        }
        return ThermalDispatchPlan(
            action = ThermalAction.NORMAL,
            maxWorkerThreads = defaultThreads,
            maxBatchSize = defaultBatchSize,
        )
    }
}
