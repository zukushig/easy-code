package ink.inkweave.codetree.feature.terminal

data class IdeCommandAction(
    val id: String,
    val title: String,
    val shortcut: String
)

object IdeCommandPaletteEngine {
    val defaultActions = listOf(
        IdeCommandAction("run", "运行当前文件 (Run Active File)", "Ctrl+Enter"),
        IdeCommandAction("format", "格式化代码 (Format Document)", "Shift+Alt+F"),
        IdeCommandAction("toggle_explorer", "切换文件树 (Toggle Explorer)", "Ctrl+B"),
        IdeCommandAction("toggle_outline", "切换符号大纲 (Toggle Outline)", "Ctrl+Shift+O"),
        IdeCommandAction("split_diff", "查看预期输出对比 (Split Diff)", "Ctrl+K D"),
        IdeCommandAction("reset", "重置为初始示例 (Reset Buffer)", "Ctrl+Shift+R")
    )

    fun search(query: String, actions: List<IdeCommandAction> = defaultActions): List<IdeCommandAction> {
        val needle = query.trim().lowercase()
        if (needle.isEmpty()) return actions
        return actions.filter {
            it.title.lowercase().contains(needle) || it.id.lowercase().contains(needle)
        }
    }
}
