package ink.inkweave.codetree.app

import ink.inkweave.codetree.feature.learn.StudyActivityHeatmapAggregator
import ink.inkweave.codetree.feature.terminal.HardwareKeyboardShortcutDispatcher
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class HeatmapAndKeyboardTest {
    @Test
    fun aggregatesHeatmapAndDispatchesHardwareKeys() {
        val cells = StudyActivityHeatmapAggregator.buildCells(mapOf("2026-12-05" to 0, "2026-12-06" to 6))
        assertEquals(0, cells[0].level)
        assertEquals(4, cells[1].level)

        assertEquals("workbench.command_palette", HardwareKeyboardShortcutDispatcher.dispatch(ctrl = true, shift = true, keyName = "p"))
        assertEquals("file.save", HardwareKeyboardShortcutDispatcher.dispatch(ctrl = true, shift = false, keyName = "s"))
    }

    @Test
    fun verifiesFoldableManifestContinuity() {
        val xml = "<application android:hardwareAccelerated=\"true\"><activity android:configChanges=\"orientation|screenSize|screenLayout|smallestScreenSize|keyboardHidden\"/></application>"
        assertTrue(ApkManifestContinuityVerifier.supportsFoldableAndHardwareKeyboard(xml))
    }
}
