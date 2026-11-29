// 安全终端白名单命令引擎与私有沙箱边界，对应 docs/07-SECURITY-RELEASE.md。
package ink.inkweave.codetree.feature.terminal

import ink.inkweave.codetree.core.common.LiveSyncVerifier

sealed interface TerminalResult {
    data class Output(val stdout: String, val exitCode: Int, val elapsedMs: Long) : TerminalResult
    data class Rejected(val reason: String) : TerminalResult
}

class SafeTerminalEngine(
    private val sandboxFiles: Map<String, String> = emptyMap(),
) {
    private val allowedCommands = setOf("help", "ls", "cat", "run", "clear")
    private val maxOutputChars = 8_192

    fun execute(rawCommand: String): TerminalResult {
        val parts = rawCommand.trim().split(Regex("\\s+")).filter { it.isNotEmpty() }
        if (parts.isEmpty()) return TerminalResult.Output("", 0, 0)

        val cmd = parts.first()
        if (cmd !in allowedCommands) {
            return TerminalResult.Rejected("命令 '$cmd' 不在安全白名单中（允许：${allowedCommands.joinToString(", ")}）")
        }

        return when (cmd) {
            "help" -> TerminalResult.Output("可用白名单命令：help, ls, cat <file>, run <example>, clear", 0, 1)
            "ls" -> TerminalResult.Output(sandboxFiles.keys.sorted().joinToString("\n"), 0, 2)
            "clear" -> TerminalResult.Output("", 0, 1)
            "cat" -> {
                val target = parts.getOrNull(1)
                    ?: return TerminalResult.Rejected("用法：cat <相对路径>")
                if (!LiveSyncVerifier.isSafeRelativePath(target)) {
                    return TerminalResult.Rejected("禁止访问沙箱外路径：$target")
                }
                val content = sandboxFiles[target]
                    ?: return TerminalResult.Rejected("沙箱中找不到文件：$target")
                TerminalResult.Output(content.take(maxOutputChars), 0, 2)
            }
            "run" -> {
                val target = parts.getOrNull(1)
                    ?: return TerminalResult.Rejected("用法：run <示例文件名>")
                if (!LiveSyncVerifier.isSafeRelativePath(target)) {
                    return TerminalResult.Rejected("禁止运行沙箱外文件：$target")
                }
                TerminalResult.Output("已调度受控沙箱执行：$target（无网络、无外部写入）", 0, 5)
            }
            else -> TerminalResult.Rejected("不支持的命令：$cmd")
        }
    }
}
