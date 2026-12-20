package ink.inkweave.codetree.app

data class ApkReleaseSigningEnv(
    val keystorePath: String,
    val keyAlias: String,
    val storePasswordSet: Boolean,
    val keyPasswordSet: Boolean
) {
    fun isComplete(): Boolean {
        return keystorePath.isNotBlank() &&
            keyAlias.isNotBlank() &&
            storePasswordSet &&
            keyPasswordSet
    }
}

object ApkSigningAndManifestValidator {
    fun validateManifestXml(manifestXml: String): List<String> {
        val missing = mutableListOf<String>()
        val required = listOf(
            "@mipmap/ic_launcher",
            "@style/Theme.InkWeave",
            "android.intent.action.MAIN",
            "android.intent.category.LAUNCHER",
            "networkSecurityConfig"
        )
        for (token in required) {
            if (token !in manifestXml) missing.add(token)
        }
        return missing
    }
}
