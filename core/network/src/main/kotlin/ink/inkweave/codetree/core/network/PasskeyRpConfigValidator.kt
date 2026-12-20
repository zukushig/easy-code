package ink.inkweave.codetree.core.network

data class PasskeyRpConfig(
    val rpId: String,
    val packageName: String,
    val userVerification: String,
    val allowedCredentials: List<String>,
)

object PasskeyRpConfigValidator {
    fun validate(config: PasskeyRpConfig, expectedPackage: String = "ink.inkweave.codetree"): Boolean =
        config.rpId.isNotBlank() &&
            !config.rpId.contains("://") &&
            config.packageName == expectedPackage &&
            config.userVerification == "required" &&
            "public-key" in config.allowedCredentials
}
