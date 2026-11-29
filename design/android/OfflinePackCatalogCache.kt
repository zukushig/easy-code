// 知识包目录索引内存缓存：支持按包 ID O(1) 检索、按领域分组与原子替换刷新。
package ink.inkweave.codetree.feature.packs

class OfflinePackCatalogCache {
    @Volatile
    private var byId: Map<String, CatalogPackSummary> = emptyMap()

    @Volatile
    private var byDomain: Map<String, List<CatalogPackSummary>> = emptyMap()

    fun replaceAll(entries: List<CatalogPackSummary>) {
        val sorted = entries.sortedBy { it.packId }
        byId = sorted.associateBy { it.packId }
        byDomain = sorted.groupBy { it.domain }
    }

    fun findById(packId: String): CatalogPackSummary? = byId[packId]

    fun listByDomain(domain: String): List<CatalogPackSummary> = byDomain[domain].orEmpty()

    fun totalTopics(): Int = byId.values.sumOf { it.topicCount }
}
