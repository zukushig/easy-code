package ink.inkweave.codetree.core.data

data class DataExtractionCheckResult(
    val valid: Boolean,
    val e2eeEnabled: Boolean,
    val missingRules: List<String>,
)

object DataExtractionRulesVerifier {
    private val REQUIRED_TOKENS = listOf(
        "<cloud-backup",
        "<device-transfer>",
        "keystore_auth_prefs.xml",
        "learning_progress.db",
    )

    fun verify(xmlContent: String): DataExtractionCheckResult {
        val e2eeEnabled = xmlContent.contains("disableIfNoEncryptionCapabilities=\"true\"")
        val missing = REQUIRED_TOKENS.filterNot { xmlContent.contains(it) }
        return DataExtractionCheckResult(
            valid = e2eeEnabled && missing.isEmpty(),
            e2eeEnabled = e2eeEnabled,
            missingRules = missing,
        )
    }
}
