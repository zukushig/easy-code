package ink.inkweave.codetree.feature.terminal

data class IdeShortcutBinding(
    val shortcut: String,
    val actionId: String,
    val labelZh: String
)

object IdeKeymapProfile {
    val desktopBindings: List<IdeShortcutBinding> = listOf(
        IdeShortcutBinding("Ctrl+S", "file.save", "保存当前文件"),
        IdeShortcutBinding("Ctrl+Shift+P", "workbench.command_palette", "打开命令面板"),
        IdeShortcutBinding("Ctrl+F", "search.find_in_workspace", "全局搜索"),
        IdeShortcutBinding("Shift+Alt+F", "editor.format_document", "格式化代码"),
        IdeShortcutBinding("F5", "debug.continue", "继续调试"),
        IdeShortcutBinding("F10", "debug.step_over", "单步跳过")
    )

    fun findAction(shortcut: String): String? {
        return desktopBindings.firstOrNull { it.shortcut.equals(shortcut.trim(), ignoreCase = true) }?.actionId
    }
}
