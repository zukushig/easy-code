package ink.inkweave.codetree.app

import ink.inkweave.codetree.feature.terminal.BackNavigationAction
import ink.inkweave.codetree.feature.terminal.PredictiveBackHandlerSpec
import ink.inkweave.codetree.feature.ui.AdaptiveTabletIdeScaffold
import ink.inkweave.codetree.feature.ui.IdeWindowSizeClass
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class AdaptiveLayoutAndShareTest {
    @Test
    fun buildsSafeFileProviderContentUri() {
        assertEquals(
            "content://ink.inkweave.codetree.fileprovider/ide_exports/main.py",
            AndroidFileShareProvider.buildExportContentUri("ink.inkweave.codetree", "main.py")
        )
        assertNull(AndroidFileShareProvider.buildExportContentUri("ink.inkweave.codetree", "../secret.db"))
    }

    @Test
    fun classifiesTabletBreakpointsAndPredictiveBack() {
        assertEquals(3, AdaptiveTabletIdeScaffold.visiblePaneCount(AdaptiveTabletIdeScaffold.classifyWidth(1024)))
        assertEquals(IdeWindowSizeClass.MEDIUM_FOLDABLE, AdaptiveTabletIdeScaffold.classifyWidth(720))
        assertEquals(BackNavigationAction.POP_IMMEDIATELY, PredictiveBackHandlerSpec.evaluateBackPress(emptySet()))
        assertEquals(BackNavigationAction.PROMPT_SAVE_DIRTY_BUFFER, PredictiveBackHandlerSpec.evaluateBackPress(setOf("main.py")))
    }
}
