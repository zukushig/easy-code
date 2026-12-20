package ink.inkweave.codetree.feature.terminal

object TerminalCommandAliasResolver {
    private val defaultAliases = mapOf(
        "ll" to "ls -la",
        "py" to "python3",
        "gs" to "git status",
        "gd" to "git diff"
    )

    fun resolve(commandLine: String, aliases: Map<String, String> = defaultAliases): String {
        val trimmed = commandLine.trim()
        if (trimmed.isEmpty()) return ""
        val parts = trimmed.split(Regex("\\s+"), limit = 2)
        val expanded = aliases[parts[0]] ?: return trimmed
        return if (parts.size == 1) expanded else "$expanded ${parts[1]}"
    }
}
