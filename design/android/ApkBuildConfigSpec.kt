package ink.inkweave.codetree.app

data class ApkBuildConfigSpec(
    val applicationId: String = "ink.inkweave.codetree",
    val versionCode: Int = 85,
    val versionName: String = "0.85.0",
    val minSdk: Int = 26,
    val targetSdk: Int = 35,
    val requiredAssetPaths: List<String> = listOf(
        "seed/core.seed/manifest.json",
        "catalog-index.json"
    )
) {
    fun isReleaseReady(): Boolean {
        return applicationId.isNotBlank() &&
            versionCode > 0 &&
            minSdk in 24..targetSdk &&
            requiredAssetPaths.isNotEmpty()
    }
}
