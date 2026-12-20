package ink.inkweave.codetree.core.common

data class IncrementalSyncPlan(
    val filesToDownload: List<String>,
    val filesToDelete: List<String>
) {
    val hasChanges: Boolean get() = filesToDownload.isNotEmpty() || filesToDelete.isNotEmpty()
}

object PackIncrementalSyncPlanner {
    fun plan(
        localSha256: Map<String, String>,
        remoteSha256: Map<String, String>
    ): IncrementalSyncPlan {
        val toDownload = remoteSha256.keys
            .filter { path -> localSha256[path] != remoteSha256[path] }
            .sorted()
        val toDelete = localSha256.keys
            .filter { path -> path !in remoteSha256 }
            .sorted()
        return IncrementalSyncPlan(toDownload, toDelete)
    }
}
