package ink.inkweave.codetree.app

import ink.inkweave.codetree.core.designsystem.TalkBackAccessibilitySpec
import ink.inkweave.codetree.feature.packs.ResumablePackDownloadVerifier
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class ResumableAndA11ySpecTest {
    @Test
    fun buildsRangeHeaderAndChecksCompletion() {
        assertEquals("bytes=4096-", ResumablePackDownloadVerifier.buildRangeHeader(4096L))
        assertTrue(ResumablePackDownloadVerifier.isDownloadComplete(8192L, 8192L))
    }

    @Test
    fun formatsTalkBackAndChecksLocalesConfig() {
        val desc = TalkBackAccessibilitySpec.breakpointContentDescription(7, enabled = true)
        assertTrue("第 7 行" in desc && "已启用断点" in desc)
        val xml = "<locale-config><locale android:name=\"zh-CN\"/><locale android:name=\"en\"/></locale-config>"
        assertTrue(PerAppLocaleConfigSpec.supportsRequiredLocales(xml))
    }
}
