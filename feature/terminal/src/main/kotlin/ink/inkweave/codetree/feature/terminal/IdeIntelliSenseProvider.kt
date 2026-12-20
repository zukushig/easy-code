package ink.inkweave.codetree.feature.terminal

data class CompletionSuggestion(
    val label: String,
    val kind: String
)

object IdeIntelliSenseProvider {
    private val pythonBuiltins = listOf(
        CompletionSuggestion("def", "keyword"),
        CompletionSuggestion("return", "keyword"),
        CompletionSuggestion("for", "keyword"),
        CompletionSuggestion("while", "keyword"),
        CompletionSuggestion("print", "function"),
        CompletionSuggestion("len", "function"),
        CompletionSuggestion("enumerate", "function"),
        CompletionSuggestion("sorted", "function"),
        CompletionSuggestion("range", "function")
    )

    fun complete(prefix: String, sourceCode: String, limit: Int = 6): List<CompletionSuggestion> {
        val needle = prefix.trim().lowercase()
        if (needle.isEmpty()) return emptyList()
        val localSymbols = IdeSymbolOutlineParser.parse(sourceCode)
            .map { CompletionSuggestion(it.name, it.kind) }
        val pool = (localSymbols + pythonBuiltins).distinctBy { it.label }
        return pool
            .filter { it.label.lowercase().startsWith(needle) }
            .sortedWith(compareBy<CompletionSuggestion> { it.kind == "keyword" }.thenBy { it.label })
            .take(limit)
    }
}
