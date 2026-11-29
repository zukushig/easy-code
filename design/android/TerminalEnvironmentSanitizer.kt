package ink.inkweave.codetree.feature.terminal

object TerminalEnvironmentSanitizer {
    private val allowedKeys = setOf("LANG", "LC_ALL", "TERM", "PATH", "HOME", "CODETREE_MODE")

    fun sanitize(rawEnv: Map<String, String>): Map<String, String> =
        rawEnv.filterKeys { it in allowedKeys }
}
