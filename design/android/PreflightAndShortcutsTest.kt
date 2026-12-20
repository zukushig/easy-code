package ink.inkweave.codetree.app

import ink.inkweave.codetree.core.designsystem.ComposeEdgeToEdgeSpec
import ink.inkweave.codetree.core.designsystem.SystemBarInsetsDp
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class PreflightAndShortcutsTest {
    @Test
    fun preflightDetectsCompleteApkScaffold() {
        val present = ApkPreflightChecker.requiredProjectPaths.toSet()
        assertTrue(ApkPreflightChecker.missingEntries(present).isEmpty())
        assertEquals(3, AndroidAppShortcutsSpec.staticShortcuts.size)
        assertTrue(AndroidAppShortcutsSpec.staticShortcuts.all { it.deepLinkUri.startsWith("codetree://") })
    }

    @Test
    fun edgeToEdgeComputesStatusIconsAndInsets() {
        assertTrue(ComposeEdgeToEdgeSpec.shouldUseLightStatusIcons(darkTheme = true))
        assertEquals(40, ComposeEdgeToEdgeSpec.contentBottomPaddingDp(SystemBarInsetsDp(28, 24), 16))
    }
}
