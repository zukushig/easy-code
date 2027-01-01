package ink.inkweave.codetree.feature.dict

data class DictionaryEntry(
    val termId: String,
    val displayName: String,
    val aliases: List<String>
)

data class DictionaryMatch(
    val entry: DictionaryEntry,
    val distance: Int,
    val exactOrPrefix: Boolean
)

object DictionaryFuzzyMatcher {
    fun search(
        entries: List<DictionaryEntry>,
        query: String,
        maxDistance: Int = 2,
        limit: Int = 15
    ): List<DictionaryMatch> {
        val q = query.trim().lowercase()
        if (q.isEmpty()) return emptyList()

        return entries.mapNotNull { entry ->
            val candidates = listOf(entry.displayName) + entry.aliases +
                entry.displayName.split(Regex("\\s+")).filter { it.isNotBlank() }
            var bestDist = Int.MAX_VALUE
            var isPrefix = false
            for (raw in candidates) {
                val cand = raw.trim().lowercase()
                if (cand.isEmpty()) continue
                if (cand.startsWith(q) || cand.contains(q)) {
                    isPrefix = true
                    bestDist = minOf(bestDist, if (cand == q) 0 else 1)
                } else {
                    val d = levenshtein(q, cand)
                    if (d <= maxDistance) {
                        bestDist = minOf(bestDist, d)
                    }
                }
            }
            if (isPrefix || bestDist <= maxDistance) {
                DictionaryMatch(entry, bestDist, isPrefix)
            } else {
                null
            }
        }
            .sortedWith(
                compareByDescending<DictionaryMatch> { it.exactOrPrefix }
                    .thenBy { it.distance }
                    .thenBy { it.entry.termId }
            )
            .take(limit.coerceAtLeast(0))
    }

    fun levenshtein(a: String, b: String): Int {
        if (a == b) return 0
        if (a.isEmpty()) return b.length
        if (b.isEmpty()) return a.length
        var prev = IntArray(b.length + 1) { it }
        var curr = IntArray(b.length + 1)
        for (i in 1..a.length) {
            curr[0] = i
            for (j in 1..b.length) {
                val cost = if (a[i - 1] == b[j - 1]) 0 else 1
                curr[j] = minOf(
                    prev[j] + 1,
                    curr[j - 1] + 1,
                    prev[j - 1] + cost
                )
            }
            val tmp = prev
            prev = curr
            curr = tmp
        }
        return prev[b.length]
    }
}
