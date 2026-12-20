package ink.inkweave.codetree.feature.terminal

object TerminalWorkspacePathValidator {
    fun isWithinWorkspace(relativePath: String): Boolean {
        val trimmed = relativePath.trim()
        if (trimmed.isEmpty() || trimmed.startsWith("/")) return false
        val segments = trimmed.split('/', '\\')
        var depth = 0
        for (seg in segments) {
            when (seg) {
                "", "." -> Unit
                ".." -> {
                    depth -= 1
                    if (depth < 0) return false
                }
                else -> depth += 1
            }
        }
        return true
    }
}
