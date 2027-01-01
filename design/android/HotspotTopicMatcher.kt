package ink.inkweave.codetree.feature.learn

import ink.inkweave.codetree.feature.packs.TechHotspotItem

data class PackIndexSummary(
    val packId: String,
    val title: String,
    val domain: String,
)

object HotspotTopicMatcher {
    fun matchTopPacks(
        item: TechHotspotItem,
        catalog: List<PackIndexSummary>,
        limit: Int = 3,
    ): List<String> {
        val corpus = buildString {
            append(item.title.lowercase())
            append(' ')
            append(item.summary.lowercase())
            append(' ')
            append(item.tags.joinToString(" ") { it.lowercase() })
        }
        return catalog
            .map { pack ->
                var score = 0
                val tokens = pack.packId.replace('.', ' ').replace('-', ' ').split(' ')
                for (token in tokens) {
                    if (token.length >= 3 && token in corpus) score += 2
                }
                for (tag in item.tags) {
                    val t = tag.lowercase()
                    if (t in pack.packId.lowercase() || t in pack.title.lowercase()) score += 3
                }
                pack.packId to score
            }
            .filter { it.second >= 3 }
            .sortedWith(compareByDescending<Pair<String, Int>> { it.second }.thenBy { it.first })
            .take(limit)
            .map { it.first }
    }
}
