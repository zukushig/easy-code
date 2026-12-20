package ink.inkweave.codetree.feature.terminal

object TerminalCommandSafetyFilter {
    private val blockedTokens = setOf("rm -rf /", "curl ", "wget ", "nc ", "chmod 777", "mkfs")

    fun isSafe(commandLine: String): Boolean {
        val normalized = commandLine.trim().lowercase()
        if (normalized.isEmpty()) return false
        return blockedTokens.none { normalized.contains(it) }
    }
}
