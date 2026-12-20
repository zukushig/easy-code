package ink.inkweave.codetree.feature.ai

data class LoraAdapterManifest(
    val adapterId: String,
    val rank: Int,
    val alpha: Float,
    val sha256: String,
    val sizeBytes: Long,
)

object LoraAdapterManifestVerifier {
    private val hex64 = Regex("^[0-9a-f]{64}$")

    fun isValid(manifest: LoraAdapterManifest): Boolean =
        manifest.adapterId.isNotBlank() &&
            manifest.rank in 1..32 &&
            manifest.alpha > 0f &&
            hex64.matches(manifest.sha256) &&
            manifest.sizeBytes > 0L
}
