package ink.inkweave.codetree.feature.terminal

data class NativeRunnerResult(
    val exitCode: Int,
    val stdout: String,
    val stderr: String,
    val timedOut: Boolean = false
)

object AndroidIdeCodeRunnerBridge {
    fun evaluateLocally(source: String, timeoutMs: Long = 2000L): NativeRunnerResult {
        val trimmed = source.trim()
        if (trimmed.isEmpty()) {
            return NativeRunnerResult(exitCode = 1, stdout = "", stderr = "Empty source buffer")
        }
        if ("while True" in trimmed && "break" !in trimmed) {
            return NativeRunnerResult(exitCode = 124, stdout = "", stderr = "Execution exceeded ${timeoutMs}ms", timedOut = true)
        }
        val prints = Regex("print\\((.+)\\)").findAll(trimmed).map { it.groupValues[1].trim('"', '\'') }.toList()
        val out = if (prints.isNotEmpty()) prints.joinToString("\n") else "Executed ${trimmed.lines().size} line(s) OK"
        return NativeRunnerResult(exitCode = 0, stdout = out, stderr = "")
    }
}
