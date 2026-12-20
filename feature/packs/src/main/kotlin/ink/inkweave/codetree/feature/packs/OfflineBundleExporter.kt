// 本地 .ctpack 离线归档清单构建器，按路径排序并计算确定性 SHA-256 摘要。
package ink.inkweave.codetree.feature.packs

data class BundleEntryInput(
    val relativePath: String,
    val contentBytes: ByteArray,
)

data class BundleEntryDigest(
    val relativePath: String,
    val sha256: String,
    val sizeBytes: Int,
)

data class OfflineBundleManifestResult(
    val packId: String,
    val version: String,
    val totalBytes: Int,
    val entries: List<BundleEntryDigest>,
)

object OfflineBundleExporter {
    fun buildManifest(
        packId: String,
        version: String,
        files: List<BundleEntryInput>,
    ): OfflineBundleManifestResult {
        require(packId.isNotBlank()) { "packId must not be blank" }
        val digests = files
            .sortedBy { it.relativePath }
            .map { input ->
                require(OfflinePackImporter.isSafeEntryPath(input.relativePath)) {
                    "Unsafe relative path: ${input.relativePath}"
                }
                BundleEntryDigest(
                    relativePath = input.relativePath,
                    sha256 = OfflinePackImporter.sha256Hex(input.contentBytes),
                    sizeBytes = input.contentBytes.size,
                )
            }
        return OfflineBundleManifestResult(
            packId = packId,
            version = version,
            totalBytes = digests.sumOf { it.sizeBytes },
            entries = digests,
        )
    }
}
