package ink.inkweave.codetree.feature.learn

data class OfflineReleaseAssetManifest(
    val applicationId: String,
    val versionCode: Int,
    val versionName: String,
    val bundledPackCount: Int,
    val releaseChannel: String = "stable",
) {
    fun isReleaseReady(expectedMinimumPacks: Int = 1): Boolean =
        applicationId == "ink.inkweave.codetree" &&
            versionCode >= 100 &&
            versionName.isNotBlank() &&
            bundledPackCount >= expectedMinimumPacks
}
