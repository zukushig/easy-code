package ink.inkweave.codetree.feature.packs

data class ApkBundledAssetSummary(
    val hasSeedManifest: Boolean,
    val hasCatalogIndex: Boolean,
    val bundledPackIds: List<String>
)

object OfflinePackAssetLoader {
    fun inspectAssetPaths(assetPaths: Set<String>): ApkBundledAssetSummary {
        val packIds = assetPaths
            .filter { it.startsWith("packs/") && it.endsWith("/manifest.json") }
            .map { it.removePrefix("packs/").removeSuffix("/manifest.json") }
            .sorted()
        return ApkBundledAssetSummary(
            hasSeedManifest = "seed/core.seed/manifest.json" in assetPaths,
            hasCatalogIndex = "catalog-index.json" in assetPaths,
            bundledPackIds = packIds
        )
    }
}
