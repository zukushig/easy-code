package ink.inkweave.codetree.app

import ink.inkweave.codetree.core.designsystem.AppLocaleTag
import ink.inkweave.codetree.core.designsystem.BilingualLocaleSwitchSpec
import ink.inkweave.codetree.feature.terminal.AndroidIdeSnippetExporter
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class ReleaseBundleAndLocaleTest {
    @Test
    fun verifiesAabSplitsAndVersionMonotonicity() {
        assertTrue(AabReleaseBundleVerifier.isPlayStoreReady(AabBundleConfig(versionCode = 93), previousVersionCode = 92))
        assertEquals(AppLocaleTag.ZH_CN, BilingualLocaleSwitchSpec.resolveTag("zh-Hans-CN"))
        assertEquals(AppLocaleTag.EN, BilingualLocaleSwitchSpec.resolveTag("en-US"))
        assertEquals("kcoro.structured-scope.py", AndroidIdeSnippetExporter.sanitizeFileName("kcoro.structured-scope"))
    }
}
