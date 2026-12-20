package ink.inkweave.codetree.core.data

data class VacuumPlan(
    val shouldRun: Boolean,
    val fragmentationRatio: Double,
    val pagesToReclaim: Int,
)

object IncrementalVacuumScheduler {
    fun plan(
        totalPages: Int,
        freelistPages: Int,
        minFragmentationRatio: Double = 0.20,
        maxBatchPages: Int = 64,
    ): VacuumPlan {
        if (totalPages <= 0 || freelistPages <= 0) {
            return VacuumPlan(shouldRun = false, fragmentationRatio = 0.0, pagesToReclaim = 0)
        }
        val ratio = freelistPages.toDouble() / totalPages.toDouble()
        if (ratio < minFragmentationRatio) {
            return VacuumPlan(shouldRun = false, fragmentationRatio = ratio, pagesToReclaim = 0)
        }
        return VacuumPlan(
            shouldRun = true,
            fragmentationRatio = ratio,
            pagesToReclaim = minOf(freelistPages, maxBatchPages.coerceAtLeast(1)),
        )
    }
}
