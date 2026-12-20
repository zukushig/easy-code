package ink.inkweave.codetree.core.common

data class ManifestAuditReport(
    val missingFiles: List<String>,
    val corruptedFiles: List<String>
) {
    val isHealthy: Boolean get() = missingFiles.isEmpty() && corruptedFiles.isEmpty()
}

object PackChecksumManifestAuditor {
    fun audit(
        expectedSha256: Map<String, String>,
        actualSha256: Map<String, String>
    ): ManifestAuditReport {
        val missing = expectedSha256.keys.filter { it !in actualSha256 }.sorted()
        val corrupted = expectedSha256.keys
            .filter { path -> path in actualSha256 && actualSha256[path] != expectedSha256[path] }
            .sorted()
        return ManifestAuditReport(missing, corrupted)
    }
}
