package ink.inkweave.codetree.app

import ink.inkweave.codetree.feature.packs.SyncNotificationChannelSpec
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class DeepLinkAndApkBudgetTest {
    @Test
    fun resolvesTopicAndIdeDeepLinks() {
        assertEquals(
            DeepLinkDestination.TopicDetail("kcoro.structured-scope"),
            AndroidDeepLinkRouter.resolve("codetree://topic/kcoro.structured-scope")
        )
        assertEquals(
            DeepLinkDestination.IdeFile("main.py"),
            AndroidDeepLinkRouter.resolve("codetree://ide?file=main.py")
        )
    }

    @Test
    fun verifiesSyncChannelAndApkSizeBudget() {
        val spec = SyncNotificationChannelSpec()
        assertTrue("50%" in spec.formatProgressText(5, 10))
        val sizes = ApkComponentSizesMb(dexMb = 4.2, resourcesMb = 1.8, nativeLibsMb = 6.5, assetsMb = 14.0)
        assertFalse(ApkSizeBudgetAnalyzer.exceedsLimit(sizes, maxTotalMb = 50.0))
    }
}
