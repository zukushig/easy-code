package ink.inkweave.codetree.feature.terminal

object TerminalOutputLineWrapper {
    fun wrap(text: String, maxColumns: Int = 80): List<String> {
        val width = maxColumns.coerceAtLeast(8)
        val result = ArrayList<String>()
        for (rawLine in text.lines()) {
            if (rawLine.length <= width) {
                result.add(rawLine)
            } else {
                var idx = 0
                while (idx < rawLine.length) {
                    val end = (idx + width).coerceAtMost(rawLine.length)
                    result.add(rawLine.substring(idx, end))
                    idx = end
                }
            }
        }
        return result
    }
}
