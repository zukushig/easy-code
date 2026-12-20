package ink.inkweave.codetree.core.data

data class BackupRuleEntry(
    val domain: String,
    val path: String,
    val included: Boolean,
)

data class BackupPolicyReport(
    val valid: Boolean,
    val missingExclusions: List<String>,
    val missingInclusions: List<String>,
)

object AndroidBackupExclusionPolicy {
    private val REQUIRED_EXCLUSIONS = listOf(
        "sharedpref:keystore_auth_prefs.xml",
        "file:secrets/",
    )

    private val REQUIRED_INCLUSIONS = listOf(
        "database:learning_progress.db",
        "file:hotspot_cache/",
    )

    fun evaluate(entries: List<BackupRuleEntry>): BackupPolicyReport {
        val excludedKeys = entries.filter { !it.included }.map { "${it.domain}:${it.path}" }.toSet()
        val includedKeys = entries.filter { it.included }.map { "${it.domain}:${it.path}" }.toSet()

        val missingExclusions = REQUIRED_EXCLUSIONS.filterNot { it in excludedKeys }
        val missingInclusions = REQUIRED_INCLUSIONS.filterNot { it in includedKeys }

        return BackupPolicyReport(
            valid = missingExclusions.isEmpty() && missingInclusions.isEmpty(),
            missingExclusions = missingExclusions,
            missingInclusions = missingInclusions,
        )
    }
}
