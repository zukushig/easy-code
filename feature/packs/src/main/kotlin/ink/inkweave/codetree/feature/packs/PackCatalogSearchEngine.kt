// 知识包目录双语检索引擎与安装包体积格式化工具。
package ink.inkweave.codetree.feature.packs

data class CatalogPackSummary(
    val packId: String,
    val titleZh: String,
    val titleEn: String,
    val domain: String,
    val topicCount: Int,
    val totalBytes: Long,
    val installed: Boolean,
)

object PackCatalogSearchEngine {
    fun search(
        catalog: List<CatalogPackSummary>,
        query: String,
        domainFilter: String? = null,
    ): List<CatalogPackSummary> {
        val q = query.trim().lowercase()
        return catalog
            .filter { item ->
                val matchesDomain = domainFilter == null || item.domain.equals(domainFilter, ignoreCase = true)
                val matchesQuery = q.isEmpty() ||
                    item.packId.lowercase().contains(q) ||
                    item.titleZh.lowercase().contains(q) ||
                    item.titleEn.lowercase().contains(q) ||
                    item.domain.lowercase().contains(q)
                matchesDomain && matchesQuery
            }
            .sortedWith(
                compareByDescending<CatalogPackSummary> { it.installed }
                    .thenBy { it.packId },
            )
    }

    fun formatSizeReadable(bytes: Long): String {
        if (bytes < 1024L) return "$bytes B"
        val kb = bytes / 1024.0
        if (kb < 1024.0) return "%.1f KB".format(kb)
        return "%.2f MB".format(kb / 1024.0)
    }
}
