package ink.inkweave.codetree.feature.terminal

sealed interface TerminalCommand {
    data class RunPythonInline(val code: String) : TerminalCommand
    data class RunFile(val path: String) : TerminalCommand
    data object Clear : TerminalCommand
    data object Help : TerminalCommand
    data object ResetSandbox : TerminalCommand
    data class BlockedOffline(val command: String) : TerminalCommand
    data class Unknown(val raw: String) : TerminalCommand
}

object TerminalInputCommandParser {
    private val blockedNetworkTools = setOf("curl", "wget", "ssh", "scp", "nc", "ping", "pip")

    fun parse(rawInput: String): TerminalCommand {
        val trimmed = rawInput.trim()
        if (trimmed.isEmpty()) return TerminalCommand.Unknown("")
        val parts = trimmed.split(Regex("\\s+"), limit = 2)
        val cmd = parts[0].lowercase()
        val arg = parts.getOrElse(1) { "" }.trim()

        if (cmd in blockedNetworkTools) {
            return TerminalCommand.BlockedOffline(cmd)
        }

        return when (cmd) {
            "clear", "cls" -> TerminalCommand.Clear
            "help", "?" -> TerminalCommand.Help
            "reset" -> TerminalCommand.ResetSandbox
            "run" -> if (arg.isNotEmpty()) TerminalCommand.RunFile(arg) else TerminalCommand.Unknown(trimmed)
            "python", "python3" -> {
                if (arg.startsWith("-c ")) {
                    val code = arg.removePrefix("-c ").trim().trim('"', '\'')
                    TerminalCommand.RunPythonInline(code)
                } else if (arg.isNotEmpty()) {
                    TerminalCommand.RunFile(arg)
                } else {
                    TerminalCommand.Unknown(trimmed)
                }
            }
            else -> TerminalCommand.Unknown(trimmed)
        }
    }
}
