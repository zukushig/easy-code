package ink.inkweave.codetree.feature.terminal

class TerminalSnippetHistoryRing(private val capacity: Int = 50) {
    private val buffer = ArrayList<String>()

    fun record(command: String) {
        val clean = command.trim()
        if (clean.isEmpty()) return
        if (buffer.lastOrNull() == clean) return
        if (buffer.size >= capacity) {
            buffer.removeAt(0)
        }
        buffer.add(clean)
    }

    fun recent(limit: Int = 10): List<String> =
        buffer.takeLast(limit.coerceAtLeast(0)).reversed()
}
