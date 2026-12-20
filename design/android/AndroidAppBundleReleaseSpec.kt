package ink.inkweave.codetree.app

enum class AndroidArtifactFormat {
    APK,
    AAB,
}

data class AppBundleSplitConfig(
    val languageSplit: Boolean = true,
    val densitySplit: Boolean = true,
    val abiSplit: Boolean = true,
    val baseModuleLimitMb: Double = 200.0,
) {
    fun resolveGradleTask(format: AndroidArtifactFormat, isRelease: Boolean): String = when (format) {
        AndroidArtifactFormat.APK -> if (isRelease) "assembleRelease" else "assembleDebug"
        AndroidArtifactFormat.AAB -> if (isRelease) "bundleRelease" else "bundleDebug"
    }

    fun fitsPlayBundleLimit(estimatedBaseMb: Double): Boolean = estimatedBaseMb <= baseModuleLimitMb
}

object AndroidAppBundleReleaseSpec {
    const val RELEASE_VERSION_CODE: Int = 100
    const val RELEASE_VERSION_NAME: String = "1.0.0"

    val defaultSplitConfig: AppBundleSplitConfig = AppBundleSplitConfig()
}
