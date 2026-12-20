package ink.inkweave.codetree.feature.terminal

class TerminalCommandHistoryNavigator(private val history: List<String>) {
    private var cursor: Int = history.size
    private var draft: String = ""

    fun stepUp(currentInput: String): String {
        if (history.isEmpty()) return currentInput
        if (cursor == history.size) draft = currentInput
        if (cursor > 0) cursor -= 1
        return history[cursor]
    }

    fun stepDown(): String {
        if (history.isEmpty()) return draft
        if (cursor < history.size) cursor += 1
        return if (cursor == history.size) draft else history[cursor]
    }
}
