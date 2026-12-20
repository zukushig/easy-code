package ink.inkweave.codetree.feature.ui

enum class IdeWindowSizeClass {
    COMPACT_PHONE,
    MEDIUM_FOLDABLE,
    EXPANDED_TABLET_PC
}

object AdaptiveTabletIdeScaffold {
    fun classifyWidth(widthDp: Int): IdeWindowSizeClass {
        return when {
            widthDp >= 840 -> IdeWindowSizeClass.EXPANDED_TABLET_PC
            widthDp >= 600 -> IdeWindowSizeClass.MEDIUM_FOLDABLE
            else -> IdeWindowSizeClass.COMPACT_PHONE
        }
    }

    fun visiblePaneCount(sizeClass: IdeWindowSizeClass): Int {
        return when (sizeClass) {
            IdeWindowSizeClass.COMPACT_PHONE -> 1
            IdeWindowSizeClass.MEDIUM_FOLDABLE -> 2
            IdeWindowSizeClass.EXPANDED_TABLET_PC -> 3
        }
    }
}
