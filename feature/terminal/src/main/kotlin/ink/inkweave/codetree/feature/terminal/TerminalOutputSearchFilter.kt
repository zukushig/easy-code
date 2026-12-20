package ink.inkweave.codetree.feature.terminal

data class MatchedOutputLine(
    val lineNumber: Int,
    val text: String
)

object TerminalOutputSearchFilter {
    fun filterLines(output: String, query: String): List<MatchedOutputLine> {
        val needle = query.trim().lowercase()
        val lines = output.lines()
        if (needle.isEmpty()) {
            return lines.mapIndexed { idx, line -> MatchedOutputLine(idx + 1, line) }
        }
        return lines.mapIndexedNotNull { idx, line ->
            if (line.lowercase().contains(needle)) MatchedOutputLine(idx + 1, line) else null
        }
    }
}
