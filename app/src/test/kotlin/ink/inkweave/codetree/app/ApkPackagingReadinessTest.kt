package ink.inkweave.codetree.app

import ink.inkweave.codetree.feature.terminal.IdeCodeFormatterEngine
import ink.inkweave.codetree.feature.terminal.IdeKeymapProfile
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class ApkPackagingReadinessTest {
    @Test
    fun apkBuildConfigMeetsReleaseConstraints() {
        val spec = ApkBuildConfigSpec()
        assertTrue(spec.isReleaseReady())
        assertEquals("ink.inkweave.codetree", spec.applicationId)
        assertEquals(35, spec.targetSdk)
    }

    @Test
    fun formatterAndDesktopKeymapWork() {
        val raw = "def add(a, b):   
	return a + b   



"
        val formatted = IdeCodeFormatterEngine.formatPython(raw)
        assertEquals("def add(a, b):
    return a + b
", formatted)
        assertEquals("editor.format_document", IdeKeymapProfile.findAction("Shift+Alt+F"))
    }
}
