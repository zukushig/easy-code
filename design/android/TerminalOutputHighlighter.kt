package ink.inkweave.codetree.feature.terminal

enum class TerminalLineKind {
    INFO,
    SUCCESS,
    WARNING,
    ERROR_TRACE
}

data class HighlightedTerminalLine(
    val lineIndex: Int,
    val text: String,
    val kind: TerminalLineKind,
    val sourceLineNumber: Int? = null
)

object TerminalOutputHighlighter {
    private val lineRefRegex = Regex("""line\s+(\d+)""", RegexOption.IGNORE_CASE)

    fun classifyLine(lineIndex: Int, rawLine: String): HighlightedTerminalLine {
        val trimmed = rawLine.trim()
        val match = lineRefRegex.find(trimmed)
        val srcLine = match?.groupValues?.getOrNull(1)?.toIntOrNull()
        val kind = when {
            trimmed.startsWith("Traceback") ||
                trimmed.contains("Error:") ||
                trimmed.contains("Exception:") ||
                trimmed.startsWith("FAILED") -> TerminalLineKind.ERROR_TRACE
            trimmed.startsWith("WARN") || trimmed.startsWith("DeprecationWarning") ->
                TerminalLineKind.WARNING
            trimmed.startsWith("OK") || trimmed.contains("PASSED") || trimmed == "0" ->
                TerminalLineKind.SUCCESS
            else -> TerminalLineKind.INFO
        }
        return HighlightedTerminalLine(
            lineIndex = lineIndex,
            text = rawLine,
            kind = kind,
            sourceLineNumber = srcLine
        )
    }

    fun highlightAll(output: String): List<HighlightedTerminalLine> {
        if (output.isEmpty()) return emptyList()
        return output.lines().mapIndexed { idx, line -> classifyLine(idx, line) }
    }
}
