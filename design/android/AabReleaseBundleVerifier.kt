package ink.inkweave.codetree.app

data class AabBundleConfig(
    val languageSplit: Boolean = true,
    val densitySplit: Boolean = true,
    val abiSplit: Boolean = true,
    val versionCode: Int = 93
)

object AabReleaseBundleVerifier {
    fun isPlayStoreReady(config: AabBundleConfig, previousVersionCode: Int): Boolean {
        return config.languageSplit &&
            config.densitySplit &&
            config.abiSplit &&
            config.versionCode > previousVersionCode
    }
}
