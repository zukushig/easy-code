package ink.inkweave.codetree.app

import ink.inkweave.codetree.core.common.AppStartupOrderResolver
import ink.inkweave.codetree.feature.ai.ThermalHeadroomRateLimiter
import ink.inkweave.codetree.feature.learn.AhoCorasickTermHighlighter
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class StartupThermalAndAcTest {
    @Test
    fun startupResolverOrdersDependenciesTopologically() {
        val order = AppStartupOrderResolver.resolveOrder(
            mapOf(
                "HotspotSyncInitializer" to listOf("SqliteWalInitializer"),
                "SqliteWalInitializer" to listOf("ThemeTokenInitializer"),
                "ThemeTokenInitializer" to emptyList(),
            )
        )
        assertEquals(
            listOf("ThemeTokenInitializer", "SqliteWalInitializer", "HotspotSyncInitializer"),
            order,
        )
    }

    @Test
    fun thermalLimiterScalesDownUnderHighHeadroom() {
        val cool = ThermalHeadroomRateLimiter.computeLimit(headroom = 0.45f, batterySaverEnabled = false)
        assertEquals(4, cool.threadCount)
        val hot = ThermalHeadroomRateLimiter.computeLimit(headroom = 0.96f, batterySaverEnabled = false)
        assertEquals(1, hot.threadCount)
        assertTrue(hot.shouldPauseBackgroundWarmup)
    }

    @Test
    fun acHighlighterMatchesOverlappingTermsInSinglePass() {
        val ac = AhoCorasickTermHighlighter(listOf("he", "hers", "sqlite"))
        val spans = ac.findSpans("hers sqlite")
        assertEquals(listOf("he", "hers", "sqlite"), spans.map { it.term })
    }
}
