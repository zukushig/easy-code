package ink.inkweave.codetree.feature.terminal

data class IdeTabBuffer(
    val path: String,
    val language: String,
    val content: String,
    val isDirty: Boolean = false
)

data class CursorPosition(
    val line: Int,
    val column: Int
)

class IdeEditorBufferEngine(initialTabs: List<IdeTabBuffer>) {
    private val tabs = initialTabs.toMutableList()
    private var activeIndex = 0
    private val undoStacks = HashMap<String, ArrayDeque<String>>()
    private val redoStacks = HashMap<String, ArrayDeque<String>>()

    fun activeTab(): IdeTabBuffer? = tabs.getOrNull(activeIndex)

    fun openOrSelectTab(path: String): IdeTabBuffer? {
        val idx = tabs.indexOfFirst { it.path == path }
        if (idx >= 0) activeIndex = idx
        return activeTab()
    }

    fun updateActiveContent(newContent: String) {
        val cur = activeTab() ?: return
        if (cur.content == newContent) return
        undoStacks.getOrPut(cur.path) { ArrayDeque() }.addLast(cur.content)
        redoStacks[cur.path]?.clear()
        tabs[activeIndex] = cur.copy(content = newContent, isDirty = true)
    }

    fun undo(): IdeTabBuffer? {
        val cur = activeTab() ?: return null
        val stack = undoStacks[cur.path] ?: return cur
        if (stack.isEmpty()) return cur
        redoStacks.getOrPut(cur.path) { ArrayDeque() }.addLast(cur.content)
        val prev = stack.removeLast()
        tabs[activeIndex] = cur.copy(content = prev, isDirty = true)
        return tabs[activeIndex]
    }

    fun redo(): IdeTabBuffer? {
        val cur = activeTab() ?: return null
        val stack = redoStacks[cur.path] ?: return cur
        if (stack.isEmpty()) return cur
        undoStacks.getOrPut(cur.path) { ArrayDeque() }.addLast(cur.content)
        val next = stack.removeLast()
        tabs[activeIndex] = cur.copy(content = next, isDirty = true)
        return tabs[activeIndex]
    }

    companion object {
        fun computeCursorPosition(text: String, offset: Int): CursorPosition {
            val clamped = offset.coerceIn(0, text.length)
            val prefix = text.substring(0, clamped)
            val lines = prefix.split('\n')
            return CursorPosition(line = lines.size, column = lines.last().length + 1)
        }

        fun smartNewlineIndent(currentLine: String): String {
            val spaces = currentLine.takeWhile { it == ' ' }.length
            val extra = if (currentLine.trimEnd().endsWith(":")) 4 else 0
            return " ".repeat(spaces + extra)
        }
    }
}
