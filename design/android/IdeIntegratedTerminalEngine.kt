package ink.inkweave.codetree.feature.terminal

data class TerminalLine(
    val text: String,
    val isError: Boolean = false
)

data class TerminalSessionState(
    val cwd: String = "~/codetree-workspace",
    val history: List<String> = emptyList(),
    val outputLines: List<TerminalLine> = listOf(
        TerminalLine("InkWeave Integrated Terminal v0.82.0 (type 'help')")
    )
)

object IdeIntegratedTerminalEngine {
    fun execute(
        state: TerminalSessionState,
        rawCommand: String,
        files: List<String> = listOf("main.py", "test_main.py", "README.md")
    ): TerminalSessionState {
        val cmd = rawCommand.trim()
        if (cmd.isEmpty()) return state
        val nextHistory = state.history + cmd
        if (cmd == "clear") {
            return state.copy(history = nextHistory, outputLines = emptyList())
        }
        val promptLine = TerminalLine("${state.cwd}$ $cmd")
        val reply = when {
            cmd == "help" -> listOf(TerminalLine("Commands: help, ls, pwd, pytest, clear, git status"))
            cmd == "pwd" -> listOf(TerminalLine(state.cwd))
            cmd == "ls" -> listOf(TerminalLine(files.joinToString("  ")))
            cmd == "git status" -> listOf(TerminalLine("On branch main · working tree clean"))
            cmd.startsWith("pytest") -> listOf(
                TerminalLine("collected 3 items"),
                TerminalLine("test_main.py::test_binary_search PASSED"),
                TerminalLine("3 passed in 0.04s")
            )
            else -> listOf(TerminalLine("command not found: $cmd", isError = true))
        }
        return state.copy(history = nextHistory, outputLines = state.outputLines + promptLine + reply)
    }
}
