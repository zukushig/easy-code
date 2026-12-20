package ink.inkweave.codetree.app

data class AppShortcutSpec(
    val id: String,
    val shortLabel: String,
    val deepLinkUri: String,
    val rank: Int,
)

object AppShortcutsRegistry {
    val DEFAULT_SHORTCUTS = listOf(
        AppShortcutSpec(
            id = "open_hotspots",
            shortLabel = "科技热点",
            deepLinkUri = "codetree://hotspots",
            rank = 0,
        ),
        AppShortcutSpec(
            id = "open_packs",
            shortLabel = "离线知识包",
            deepLinkUri = "codetree://packs",
            rank = 1,
        ),
        AppShortcutSpec(
            id = "open_terminal",
            shortLabel = "Python 终端",
            deepLinkUri = "codetree://terminal",
            rank = 2,
        ),
    )

    fun validateXml(shortcutsXml: String): Boolean =
        DEFAULT_SHORTCUTS.all { spec ->
            shortcutsXml.contains("android:shortcutId=\"${spec.id}\"") &&
                shortcutsXml.contains("android:data=\"${spec.deepLinkUri}\"")
        }
}
