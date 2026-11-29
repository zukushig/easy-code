// .ctpack 离线包 SAF 导入校验器：防 Zip-Slip 路径穿越、结构检查与 SHA-256 核验。
package ink.inkweave.codetree.feature.packs

import java.security.MessageDigest

data class CtpackEntryMeta(
    val entryPath: String,
    val payloadBytes: ByteArray,
)

data class ImportVerifyResult(
    val accepted: Boolean,
    val packId: String?,
    val verifiedFileCount: Int,
    val errorReason: String? = null,
)

object OfflinePackImporter {
    private val requiredFiles = setOf(
        "manifest.json",
        "content/topics.json",
        "content/edges.json",
        "content/terms.json",
        "content/examples.json",
        "content/paths.json",
    )

    fun isSafeEntryPath(entryPath: String): Boolean {
        if (entryPath.isBlank() || entryPath.startsWith("/") || entryPath.startsWith("\\")) return false
        val normalized = entryPath.replace('\\', '/')
        return normalized.split('/').none { it == ".." || it.isEmpty() }
    }

    fun sha256Hex(bytes: ByteArray): String {
        val digest = MessageDigest.getInstance("SHA-256").digest(bytes)
        return digest.joinToString("") { "%02x".format(it) }
    }

    fun verifyEntries(
        entries: List<CtpackEntryMeta>,
        expectedManifestDigests: Map<String, String>,
    ): ImportVerifyResult {
        for (entry in entries) {
            if (!isSafeEntryPath(entry.entryPath)) {
                return ImportVerifyResult(
                    accepted = false,
                    packId = null,
                    verifiedFileCount = 0,
                    errorReason = "Unsafe archive path detected: ${entry.entryPath}",
                )
            }
        }
        val byPath = entries.associateBy { it.entryPath }
        val missing = requiredFiles.filterNot { it in byPath }
        if (missing.isNotEmpty()) {
            return ImportVerifyResult(
                accepted = false,
                packId = null,
                verifiedFileCount = 0,
                errorReason = "Missing required files: ${missing.joinToString()}",
            )
        }
        for ((relPath, expectedHex) in expectedManifestDigests) {
            val actual = byPath[relPath]?.let { sha256Hex(it.payloadBytes) }
            if (actual == null || !actual.equals(expectedHex, ignoreCase = true)) {
                return ImportVerifyResult(
                    accepted = false,
                    packId = null,
                    verifiedFileCount = 0,
                    errorReason = "SHA-256 mismatch for $relPath",
                )
            }
        }
        return ImportVerifyResult(
            accepted = true,
            packId = "verified.ctpack",
            verifiedFileCount = expectedManifestDigests.size,
        )
    }
}
