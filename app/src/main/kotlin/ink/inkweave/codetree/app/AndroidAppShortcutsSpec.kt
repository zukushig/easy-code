package ink.inkweave.codetree.app

data class AppLauncherShortcut(
    val id: String,
    val shortLabelZh: String,
    val deepLinkUri: String
)

object AndroidAppShortcutsSpec {
    val staticShortcuts: List<AppLauncherShortcut> = listOf(
        AppLauncherShortcut("open_ide", "打开编程工作台", "codetree://ide?file=main.py"),
        AppLauncherShortcut("continue_study", "继续今日学习", "codetree://topic/kcoro.structured-scope"),
        AppLauncherShortcut("open_dict", "离线术语词典", "codetree://topic/fts5.posting-list")
    )
}
