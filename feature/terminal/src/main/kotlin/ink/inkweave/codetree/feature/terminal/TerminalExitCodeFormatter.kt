package ink.inkweave.codetree.feature.terminal

object TerminalExitCodeFormatter {
    fun format(exitCode: Int): String = when (exitCode) {
        0 -> "执行成功 (exit 0)"
        124 -> "执行超时被沙盒中止 (exit 124)"
        137 -> "进程因内存超限或 SIGKILL 被终止 (exit 137)"
        else -> "执行异常退出 (exit $exitCode)"
    }
}
