package ink.inkweave.codetree.core.designsystem

data class SystemBarInsetsDp(
    val statusBarTop: Int,
    val navigationBarBottom: Int
)

object ComposeEdgeToEdgeSpec {
    fun shouldUseLightStatusIcons(darkTheme: Boolean): Boolean = darkTheme

    fun contentBottomPaddingDp(insets: SystemBarInsetsDp, extraDp: Int = 16): Int {
        return insets.navigationBarBottom.coerceAtLeast(0) + extraDp.coerceAtLeast(0)
    }
}
