package ink.inkweave.codetree.feature.terminal

data class GlobalSearchMatch(
    val file: String,
    val line: Int,
    val preview: String
)

object IdeGlobalSearchEngine {
    fun search(
        files: Map<String, String>,
        query: String,
        caseSensitive: Boolean = false
    ): List<GlobalSearchMatch> {
        if (query.isEmpty()) return emptyList()
        val matches = mutableListOf<GlobalSearchMatch>()
        files.forEach { (name, content) ->
            content.lines().forEachIndexed { idx, line ->
                val hit = if (caseSensitive) query in line else line.contains(query, ignoreCase = true)
                if (hit) {
                    matches.add(GlobalSearchMatch(file = name, line = idx + 1, preview = line.trim()))
                }
            }
        }
        return matches
    }

    fun replaceAll(
        files: Map<String, String>,
        query: String,
        replacement: String
    ): Map<String, String> {
        if (query.isEmpty()) return files
        return files.mapValues { (_, content) -> content.replace(query, replacement) }
    }
}
