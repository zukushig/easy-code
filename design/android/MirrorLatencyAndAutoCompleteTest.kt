package ink.inkweave.codetree.core.common

import ink.inkweave.codetree.feature.terminal.TerminalCommandAutoCompleter
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class MirrorLatencyAndAutoCompleteTest {
    @Test
    fun `rankMirrors prefers low rtt and low error rate`() {
        val ranked = PackMirrorLatencyComparator.rankMirrors(
            listOf(
                MirrorHealthSample("mirror-slow", rttMs = 320, errorRate = 0.0f),
                MirrorHealthSample("mirror-flaky", rttMs = 80, errorRate = 0.5f),
                MirrorHealthSample("mirror-fast", rttMs = 60, errorRate = 0.0f)
            )
        )
        assertEquals("mirror-fast", ranked.first().mirrorId)
        assertTrue(PackMirrorLatencyComparator.score(ranked[0]) < PackMirrorLatencyComparator.score(ranked[1]))
    }

    @Test
    fun `terminal autocompleter filters by prefix case-insensitively`() {
        val suggestions = TerminalCommandAutoCompleter.suggest("GIT ")
        assertEquals(listOf("git diff", "git log --oneline", "git status"), suggestions)
    }
}
