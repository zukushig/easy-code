package ink.inkweave.codetree.feature.terminal

object AndroidIdeSnippetExporter {
    fun sanitizeFileName(topicId: String): String {
        val safe = topicId.lowercase().replace(Regex("[^a-z0-9.-]"), "_")
        return "${safe.ifBlank { "snippet" }}.py"
    }
}
