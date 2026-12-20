package ink.inkweave.codetree.app

data class ApkSigningCredentials(
    val keystorePath: String,
    val storePassword: String,
    val keyAlias: String,
    val keyPassword: String
)

object ApkReleaseSigningConfig {
    val supportedAbis: List<String> = listOf("arm64-v8a", "armeabi-v7a", "x86_64")

    fun resolveFromEnv(env: Map<String, String>): ApkSigningCredentials? {
        val path = env["CODETREE_KEYSTORE_PATH"]?.trim().orEmpty()
        val storePw = env["CODETREE_STORE_PASSWORD"]?.trim().orEmpty()
        val alias = env["CODETREE_KEY_ALIAS"]?.trim().orEmpty()
        val keyPw = env["CODETREE_KEY_PASSWORD"]?.trim().orEmpty()
        if (path.isEmpty() || storePw.isEmpty() || alias.isEmpty() || keyPw.isEmpty()) {
            return null
        }
        return ApkSigningCredentials(path, storePw, alias, keyPw)
    }

    fun expectedApkNames(versionName: String): List<String> {
        return (supportedAbis + "universal").map { abi ->
            "codetree-$versionName-$abi-release.apk"
        }
    }
}
