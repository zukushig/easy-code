// 知识包增量文件差异计算器，仅拉取 SHA-256 发生变化的资源文件以节省流量。
package ink.inkweave.codetree.feature.packs

data class ManifestFileRef(
    val path: String,
    val sha256: String,
    val sizeBytes: Long,
)

data class PackDiffPlan(
    val filesToDownload: List<ManifestFileRef>,
    val unchangedFiles: List<String>,
    val filesToDelete: List<String>,
    val downloadBytes: Long,
)

object OfflinePackDiffCalculator {
    fun computeDelta(
        localFiles: List<ManifestFileRef>,
        remoteFiles: List<ManifestFileRef>,
    ): PackDiffPlan {
        val localByPath = localFiles.associateBy { it.path }
        val remotePaths = remoteFiles.map { it.path }.toSet()

        val toDownload = mutableListOf<ManifestFileRef>()
        val unchanged = mutableListOf<String>()
        for (remote in remoteFiles.sortedBy { it.path }) {
            val local = localByPath[remote.path]
            if (local != null && local.sha256.equals(remote.sha256, ignoreCase = true)) {
                unchanged.add(remote.path)
            } else {
                toDownload.add(remote)
            }
        }
        val toDelete = localByPath.keys.filter { it !in remotePaths }.sorted()
        return PackDiffPlan(
            filesToDownload = toDownload,
            unchangedFiles = unchanged,
            filesToDelete = toDelete,
            downloadBytes = toDownload.sumOf { it.sizeBytes },
        )
    }
}
