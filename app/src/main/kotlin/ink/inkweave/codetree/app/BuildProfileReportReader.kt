package ink.inkweave.codetree.app

data class BuildProfileReport(
    val applicationId: String,
    val versionCode: Int,
    val versionName: String,
    val minSdk: Int,
    val targetSdk: Int,
    val abiTargets: List<String>,
    val pageSize16KbAligned: Boolean,
    val bundledPackCount: Int,
) {
    fun isStoreReleaseCompliant(): Boolean =
        applicationId == "ink.inkweave.codetree" &&
            versionCode >= 201 &&
            targetSdk >= 35 &&
            minSdk >= 26 &&
            pageSize16KbAligned &&
            abiTargets.contains("arm64-v8a") &&
            bundledPackCount >= 1
}
