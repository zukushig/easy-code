package ink.inkweave.codetree.core.common

import java.security.MessageDigest

data class BundledAssetChecksumEntry(
    val path: String,
    val sha256: String,
    val sizeBytes: Long,
)

object OfflineAssetChecksumVerifier {
    fun sha256Hex(bytes: ByteArray): String =
        MessageDigest.getInstance("SHA-256")
            .digest(bytes)
            .joinToString("") { "%02x".format(it) }

    fun verifyEntry(entry: BundledAssetChecksumEntry, content: ByteArray): Boolean =
        content.size.toLong() == entry.sizeBytes &&
            sha256Hex(content).equals(entry.sha256, ignoreCase = true)

    fun verifyAll(entries: List<BundledAssetChecksumEntry>, loader: (String) -> ByteArray?): List<String> =
        entries.mapNotNull { entry ->
            val bytes = loader(entry.path)
            if (bytes == null || !verifyEntry(entry, bytes)) entry.path else null
        }
}
