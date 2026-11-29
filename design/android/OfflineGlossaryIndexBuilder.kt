package ink.inkweave.codetree.feature.dict

class OfflineGlossaryIndex(
    private val prefixBuckets: Map<String, List<DictionaryEntry>>
) {
    fun lookupPrefix(prefix: String, limit: Int = 20): List<DictionaryEntry> {
        val norm = prefix.trim().lowercase()
        if (norm.isEmpty()) return emptyList()
        val key = norm.take(2)
        val bucket = prefixBuckets[key].orEmpty()
        return bucket
            .filter { entry ->
                entry.displayName.lowercase().startsWith(norm) ||
                    entry.aliases.any { it.lowercase().startsWith(norm) }
            }
            .distinctBy { it.termId }
            .take(limit.coerceAtLeast(0))
    }
}

object OfflineGlossaryIndexBuilder {
    fun build(entries: List<DictionaryEntry>): OfflineGlossaryIndex {
        val buckets = linkedMapOf<String, MutableList<DictionaryEntry>>()
        for (entry in entries) {
            val keys = buildSet {
                val main = entry.displayName.trim().lowercase()
                if (main.isNotEmpty()) {
                    add(main.take(1))
                    if (main.length >= 2) add(main.take(2))
                }
                for (alias in entry.aliases) {
                    val norm = alias.trim().lowercase()
                    if (norm.isNotEmpty()) {
                        add(norm.take(1))
                        if (norm.length >= 2) add(norm.take(2))
                    }
                }
            }
            for (k in keys) {
                buckets.getOrPut(k) { mutableListOf() }.add(entry)
            }
        }
        return OfflineGlossaryIndex(buckets)
    }
}
