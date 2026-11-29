package ink.inkweave.codetree.feature.packs

data class SearchablePackItem(
    val packId: String,
    val titleZh: String,
    val titleEn: String,
    val domain: String,
    val installed: Boolean
)

data class RankedPackMatch(
    val item: SearchablePackItem,
    val score: Int
)

object PackSearchRanker {
    fun rank(
        items: List<SearchablePackItem>,
        query: String,
        limit: Int = 20
    ): List<RankedPackMatch> {
        val q = query.trim().lowercase()
        if (q.isEmpty()) {
            return items
                .sortedWith(compareByDescending<SearchablePackItem> { it.installed }.thenBy { it.packId })
                .take(limit.coerceAtLeast(0))
                .map { RankedPackMatch(it, score = if (it.installed) 10 else 1) }
        }

        return items.mapNotNull { item ->
            val score = scoreItem(item, q)
            if (score > 0) RankedPackMatch(item, score) else null
        }
            .sortedWith(
                compareByDescending<RankedPackMatch> { it.score }
                    .thenByDescending { it.item.installed }
                    .thenBy { it.item.packId }
            )
            .take(limit.coerceAtLeast(0))
    }

    private fun scoreItem(item: SearchablePackItem, q: String): Int {
        val id = item.packId.lowercase()
        val zh = item.titleZh.lowercase()
        val en = item.titleEn.lowercase()
        val dom = item.domain.lowercase()
        var score = 0
        if (id == q) score += 100
        else if (id.startsWith(q)) score += 60
        else if (id.contains(q)) score += 35

        if (zh.startsWith(q) || en.startsWith(q)) score += 50
        else if (zh.contains(q) || en.contains(q)) score += 30

        if (dom == q) score += 20
        if (score > 0 && item.installed) score += 8
        return score
    }
}
