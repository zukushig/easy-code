package ink.inkweave.codetree.feature.terminal

enum class SplitMode {
    SINGLE,
    VERTICAL_SPLIT,
    HORIZONTAL_SPLIT
}

data class IdeSplitEditorLayoutState(
    val mode: SplitMode = SplitMode.SINGLE,
    val primaryTabs: List<String> = listOf("main.py"),
    val secondaryTabs: List<String> = emptyList(),
    val activePane: Int = 0
) {
    fun toggleVerticalSplit(fallbackFile: String = "test_main.py"): IdeSplitEditorLayoutState {
        return if (mode == SplitMode.SINGLE) {
            val sec = if (secondaryTabs.isEmpty()) listOf(fallbackFile) else secondaryTabs
            copy(mode = SplitMode.VERTICAL_SPLIT, secondaryTabs = sec)
        } else {
            copy(mode = SplitMode.SINGLE, activePane = 0)
        }
    }

    fun moveTabToSecondary(file: String): IdeSplitEditorLayoutState {
        if (file !in primaryTabs || primaryTabs.size <= 1) return this
        return copy(
            mode = SplitMode.VERTICAL_SPLIT,
            primaryTabs = primaryTabs - file,
            secondaryTabs = (secondaryTabs + file).distinct(),
            activePane = 1
        )
    }
}
