package ink.inkweave.codetree.feature.terminal

object TerminalOutputTruncationHelper {
    fun tailLines(output: String, maxLines: Int = 200): List<String> {
        val limit = maxLines.coerceAtLeast(1)
        val lines = output.lines()
        return if (lines.size <= limit) lines else lines.takeLast(limit)
    }
}
