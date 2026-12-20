package ink.inkweave.codetree.feature.terminal

data class SandboxRunGuardResult(
    val exitCode: Int,
    val output: String,
    val truncated: Boolean,
    val timedOut: Boolean
)

object SandboxExecutionTimeoutGuard {
    fun evaluate(
        rawOutput: String,
        elapsedMs: Long,
        timeoutMs: Long = 3_000L,
        maxOutputChars: Int = 8_192,
        exitCode: Int = 0
    ): SandboxRunGuardResult {
        val timedOut = elapsedMs > timeoutMs.coerceAtLeast(100L)
        val safeMax = maxOutputChars.coerceAtLeast(64)
        val truncated = rawOutput.length > safeMax
        val clipped = if (truncated) {
            rawOutput.take(safeMax) + "\n...[输出已截断]"
        } else {
            rawOutput
        }
        val effectiveExit = if (timedOut && exitCode == 0) 124 else exitCode
        return SandboxRunGuardResult(
            exitCode = effectiveExit,
            output = clipped,
            truncated = truncated,
            timedOut = timedOut
        )
    }
}
