package ink.inkweave.codetree.app

data class SigningConfigDecision(
    val signingConfigName: String,
    val usesReleaseKeystore: Boolean,
    val missingKeys: List<String>,
)

object ReleaseSigningEnvValidator {
    val requiredEnvKeys: List<String> = listOf(
        "CODETREE_KEYSTORE_PATH",
        "CODETREE_STORE_PASSWORD",
        "CODETREE_KEY_ALIAS",
        "CODETREE_KEY_PASSWORD",
    )

    fun evaluate(env: Map<String, String?>): SigningConfigDecision {
        val missing = requiredEnvKeys.filter { key -> env[key].isNullOrBlank() }
        val usesRelease = missing.isEmpty()
        return SigningConfigDecision(
            signingConfigName = if (usesRelease) "release" else "debug",
            usesReleaseKeystore = usesRelease,
            missingKeys = missing,
        )
    }
}
