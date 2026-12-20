package ink.inkweave.codetree.feature.terminal

data class PersistedIdeWorkspace(
    val activeFile: String = "main.py",
    val openTabs: List<String> = listOf("main.py"),
    val breakpoints: Set<Int> = emptySet(),
    val fontSizeSp: Int = 14
)

object AndroidIdeWorkspacePersistence {
    fun encode(state: PersistedIdeWorkspace): String {
        val tabs = state.openTabs.joinToString(",")
        val bps = state.breakpoints.sorted().joinToString(",")
        return "${state.activeFile}|$tabs|$bps|${state.fontSizeSp}"
    }

    fun decode(raw: String): PersistedIdeWorkspace {
        val parts = raw.split("|")
        if (parts.size != 4) return PersistedIdeWorkspace()
        val tabs = parts[1].split(",").filter { it.isNotBlank() }.ifEmpty { listOf("main.py") }
        val bps = parts[2].split(",").mapNotNull { it.toIntOrNull() }.toSet()
        val font = parts[3].toIntOrNull()?.coerceIn(10, 28) ?: 14
        return PersistedIdeWorkspace(
            activeFile = parts[0].ifBlank { tabs.first() },
            openTabs = tabs,
            breakpoints = bps,
            fontSizeSp = font
        )
    }
}
