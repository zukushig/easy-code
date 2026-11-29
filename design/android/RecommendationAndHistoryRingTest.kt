package ink.inkweave.codetree.core.common

import ink.inkweave.codetree.feature.terminal.TerminalSnippetHistoryRing
import org.junit.Assert.assertEquals
import org.junit.Test

class RecommendationAndHistoryRingTest {
    @Test
    fun `rank orders packs by domain and prerequisite readiness`() {
        val ranked = PackCatalogRecommendationScorer.rank(
            listOf(
                PackRecommendationInput("pack.low", 0.2f, 0.2f, 90),
                PackRecommendationInput("pack.high", 0.95f, 0.9f, 90)
            )
        )
        assertEquals("pack.high", ranked.first().packId)
    }

    @Test
    fun `history ring deduplicates consecutive commands and respects capacity`() {
        val ring = TerminalSnippetHistoryRing(capacity = 3)
        ring.record("ls")
        ring.record("ls")
        ring.record("pwd")
        ring.record("python3")
        ring.record("git status")
        assertEquals(listOf("git status", "python3", "pwd"), ring.recent(5))
    }
}
