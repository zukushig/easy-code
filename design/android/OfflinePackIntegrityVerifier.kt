package ink.inkweave.codetree.feature.learn

import java.security.MessageDigest

data class PackFileDigestSpec(
    val relativePath: String,
    val expectedSha256: String,
    val expectedSizeBytes: Long
)

object OfflinePackIntegrityVerifier {
    fun sha256Hex(bytes: ByteArray): String {
        val digest = MessageDigest.getInstance("SHA-256").digest(bytes)
        return digest.joinToString("") { "%02x".format(it) }
    }

    fun verifyFile(spec: PackFileDigestSpec, actualBytes: ByteArray): Boolean {
        if (actualBytes.size.toLong() != spec.expectedSizeBytes) return false
        return sha256Hex(actualBytes) == spec.expectedSha256.lowercase()
    }
}
