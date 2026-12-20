// 后台周期性知识包完整性巡检器，核对本地文件 SHA-256 摘要并标记损坏包。
package ink.inkweave.codetree.feature.packs

data class PackFileAuditItem(
    val packId: String,
    val relativePath: String,
    val expectedSha256: String,
    val actualBytes: ByteArray?,
)

data class AuditSummary(
    val checkedFiles: Int,
    val corruptedPacks: List<String>,
    val allHealthy: Boolean,
)

object PackIntegrityAuditWorker {
    fun audit(items: List<PackFileAuditItem>): AuditSummary {
        val badPacks = linkedSetOf<String>()
        for (item in items) {
            val bytes = item.actualBytes
            if (bytes == null) {
                badPacks.add(item.packId)
                continue
            }
            val actualHex = OfflinePackImporter.sha256Hex(bytes)
            if (!actualHex.equals(item.expectedSha256, ignoreCase = true)) {
                badPacks.add(item.packId)
            }
        }
        return AuditSummary(
            checkedFiles = items.size,
            corruptedPacks = badPacks.toList(),
            allHealthy = badPacks.isEmpty(),
        )
    }
}
