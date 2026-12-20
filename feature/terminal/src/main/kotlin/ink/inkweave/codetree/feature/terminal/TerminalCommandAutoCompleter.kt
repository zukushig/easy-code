package ink.inkweave.codetree.feature.terminal

object TerminalCommandAutoCompleter {
    private val defaultCommands = listOf(
        "python3", "pytest", "git status", "git diff", "git log --oneline",
        "ls -la", "cat", "grep -rn", "find . -name", "sqlite3", "jq", "clear", "help"
    )

    fun suggest(
        prefix: String,
        candidates: List<String> = defaultCommands,
        limit: Int = 5
    ): List<String> {
        val normalized = prefix.trim().lowercase()
        if (normalized.isEmpty()) return candidates.take(limit)
        return candidates
            .filter { it.lowercase().startsWith(normalized) }
            .sorted()
            .take(limit)
    }
}
