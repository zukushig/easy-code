package ink.inkweave.codetree.feature.terminal

data class DebugWatchVariable(
    val name: String,
    val value: String,
    val typeName: String
)

data class IdeDebugSession(
    val breakpoints: Set<Int> = emptySet(),
    val pausedLine: Int? = null,
    val callStack: List<String> = emptyList(),
    val variables: List<DebugWatchVariable> = emptyList()
) {
    fun toggleBreakpoint(lineNumber: Int): IdeDebugSession {
        if (lineNumber <= 0) return this
        val next = if (lineNumber in breakpoints) breakpoints - lineNumber else breakpoints + lineNumber
        return copy(breakpoints = next)
    }

    fun stepTo(lineNumber: Int, vars: List<DebugWatchVariable>): IdeDebugSession =
        copy(pausedLine = lineNumber, variables = vars)

    fun resume(): IdeDebugSession =
        copy(pausedLine = null, callStack = emptyList(), variables = emptyList())
}
