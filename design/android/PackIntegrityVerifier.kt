package ink.inkweave.codetree.feature.packs

import java.security.MessageDigest

data class PackFileManifestEntry(
    val path: String,
    val expectedSha256: String,
    val expectedSizeBytes: Long
)

data class PackVerificationReport(
    val valid: Boolean,
    val mismatchedPaths: List<String>,
    val missingPaths: List<String>
)

object PackIntegrityVerifier {
    fun sha256Hex(bytes: ByteArray): String {
        val digest = MessageDigest.getInstance("SHA-256").digest(bytes)
        return digest.joinToString("") { "%02x".format(it) }
    }

    fun verifyEntries(
        manifestEntries: List<PackFileManifestEntry>,
        actualFiles: Map<String, ByteArray>
    ): PackVerificationReport {
        val missing = mutableListOf<String>()
        val mismatched = mutableListOf<String>()

        for (entry in manifestEntries) {
            val data = actualFiles[entry.path]
            if (data == null) {
                missing += entry.path
                continue
            }
            if (data.size.toLong() != entry.expectedSizeBytes ||
                !sha256Hex(data).equals(entry.expectedSha256, ignoreCase = true)
            ) {
                mismatched += entry.path
            }
        }

        return PackVerificationReport(
            valid = missing.isEmpty() && mismatched.isEmpty(),
            mismatchedPaths = mismatched,
            missingPaths = missing
        )
    }
}
