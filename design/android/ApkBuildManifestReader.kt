package ink.inkweave.codetree.app

data class ApkBuildMetadata(
    val applicationId: String,
    val versionCode: Int,
    val versionName: String,
    val bundledPackCount: Int
)

object ApkBuildManifestReader {
    fun summarize(meta: ApkBuildMetadata): String {
        return "${meta.applicationId} v${meta.versionName} (${meta.versionCode}) · ${meta.bundledPackCount} packs"
    }
}
