package ink.inkweave.codetree.feature.terminal

object TerminalExecutionQuotaGuard {
    private val allowedRuntimes = setOf("python3", "sqlite3", "jq")

    fun isRuntimeAllowed(runtime: String): Boolean =
        runtime.trim().lowercase() in allowedRuntimes

    fun truncateOutput(output: String, maxBytes: Int = 16384): String {
        val safeLimit = maxBytes.coerceAtLeast(64)
        return if (output.length <= safeLimit) output else output.take(safeLimit) + "\n...[truncated]"
    }
}
