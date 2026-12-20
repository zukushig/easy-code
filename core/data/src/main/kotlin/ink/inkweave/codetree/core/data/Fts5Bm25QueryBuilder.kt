package ink.inkweave.codetree.core.data

object Fts5Bm25QueryBuilder {
    fun escapeMatchToken(raw: String): String {
        val cleaned = raw.trim().replace("\"", "\"\"")
        return if (cleaned.isEmpty()) "" else "\"$cleaned\""
    }

    fun buildPrefixMatch(rawPrefix: String): String {
        val tokens = rawPrefix.trim()
            .split(Regex("\\s+"))
            .filter { it.isNotEmpty() }
        if (tokens.isEmpty()) return ""
        return tokens.joinToString(" ") { token ->
            val safe = token.replace(Regex("[^\\p{L}\\p{N}_-]"), "")
            if (safe.length >= 2) "$safe*" else safe
        }.trim()
    }

    fun buildWeightedSelectSql(tableName: String = "fts_topics", limit: Int = 20): String =
        "SELECT rowid, bm25($tableName, 10.0, 3.0, 1.0) AS rank " +
            "FROM $tableName WHERE $tableName MATCH ? " +
            "ORDER BY rank ASC LIMIT ${limit.coerceIn(1, 100)}"
}
