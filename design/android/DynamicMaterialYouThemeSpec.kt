package ink.inkweave.codetree.core.designsystem

data class ResolvedThemeMode(
    val useDynamicColor: Boolean,
    val darkTheme: Boolean
)

object DynamicMaterialYouThemeSpec {
    fun resolve(sdkInt: Int, darkTheme: Boolean, userPrefersDynamic: Boolean): ResolvedThemeMode {
        val supported = sdkInt >= 31 && userPrefersDynamic
        return ResolvedThemeMode(useDynamicColor = supported, darkTheme = darkTheme)
    }
}
