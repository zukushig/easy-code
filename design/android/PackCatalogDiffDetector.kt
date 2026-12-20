package ink.inkweave.codetree.core.common

data class CatalogDiffResult(
    val newPackIds: List<String>,
    val upgradablePackIds: List<String>,
    val removedPackIds: List<String>
)

object PackCatalogDiffDetector {
    fun diff(
        installedVersions: Map<String, String>,
        remoteVersions: Map<String, String>
    ): CatalogDiffResult {
        val newPacks = remoteVersions.keys.filter { it !in installedVersions }.sorted()
        val removed = installedVersions.keys.filter { it !in remoteVersions }.sorted()
        val upgradable = remoteVersions.keys
            .filter { id -> id in installedVersions && installedVersions[id] != remoteVersions[id] }
            .sorted()
        return CatalogDiffResult(newPacks, upgradable, removed)
    }
}
