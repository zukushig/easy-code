package ink.inkweave.codetree.feature.packs

data class PackDeltaPlan(
    val toDownload: List<PackFileManifestEntry>,
    val unchangedPaths: List<String>,
    val toDeletePaths: List<String>
)

object PackFeedDeltaPlanner {
    fun plan(
        localFiles: Map<String, PackFileManifestEntry>,
        remoteFiles: List<PackFileManifestEntry>
    ): PackDeltaPlan {
        val remoteByPath = remoteFiles.associateBy { it.path }
        val toDownload = mutableListOf<PackFileManifestEntry>()
        val unchanged = mutableListOf<String>()

        for (remote in remoteFiles) {
            val local = localFiles[remote.path]
            if (local != null &&
                local.expectedSizeBytes == remote.expectedSizeBytes &&
                local.expectedSha256.equals(remote.expectedSha256, ignoreCase = true)
            ) {
                unchanged += remote.path
            } else {
                toDownload += remote
            }
        }

        val toDelete = localFiles.keys
            .filter { it !in remoteByPath }
            .sorted()

        return PackDeltaPlan(
            toDownload = toDownload,
            unchangedPaths = unchanged,
            toDeletePaths = toDelete
        )
    }
}
