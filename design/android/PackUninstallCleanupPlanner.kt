package ink.inkweave.codetree.feature.packs

data class InstalledPackDeps(
    val packId: String,
    val sizeBytes: Long,
    val dependencies: List<String>
)

data class UninstallPlanResult(
    val allowed: Boolean,
    val blockingPackIds: List<String>,
    val reclaimedBytes: Long
)

object PackUninstallCleanupPlanner {
    fun plan(
        targetPackId: String,
        installedPacks: List<InstalledPackDeps>,
        force: Boolean = false
    ): UninstallPlanResult {
        val target = installedPacks.firstOrNull { it.packId == targetPackId }
            ?: return UninstallPlanResult(allowed = false, blockingPackIds = emptyList(), reclaimedBytes = 0L)

        val blockers = installedPacks
            .filter { it.packId != targetPackId && targetPackId in it.dependencies }
            .map { it.packId }
            .sorted()

        val allowed = force || blockers.isEmpty()
        return UninstallPlanResult(
            allowed = allowed,
            blockingPackIds = blockers,
            reclaimedBytes = if (allowed) target.sizeBytes.coerceAtLeast(0L) else 0L
        )
    }
}
