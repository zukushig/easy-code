package ink.inkweave.codetree.app

object DataExtractionPolicyVerifier {
    fun excludesSensitiveVault(xmlText: String): Boolean {
        return "<exclude" in xmlText && "secret_vault.db" in xmlText
    }
}
