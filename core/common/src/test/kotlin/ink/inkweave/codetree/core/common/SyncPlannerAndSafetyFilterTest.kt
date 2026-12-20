package ink.inkweave.codetree.core.common

import ink.inkweave.codetree.feature.terminal.TerminalCommandSafetyFilter
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class SyncPlannerAndSafetyFilterTest {
    @Test
    fun `incremental planner computes minimal download and delete sets`() {
        val plan = PackIncrementalSyncPlanner.plan(
            localSha256 = mapOf("topics.json" to "h1", "edges.json" to "h2", "old.json" to "h0"),
            remoteSha256 = mapOf("topics.json" to "h1", "edges.json" to "h2-new", "paths.json" to "h3")
        )
        assertEquals(listOf("edges.json", "paths.json"), plan.filesToDownload)
        assertEquals(listOf("old.json"), plan.filesToDelete)
    }

    @Test
    fun `streak guard consumes shield on 1-day gap and safety filter blocks dangerous commands`() {
        val status = TopicStudySessionStreakGuard.evaluate(previousStreak = 6, daysSinceLastStudy = 2, hasShield = true)
        assertEquals(7, status.streakDays)
        assertTrue(status.shieldConsumed)
        assertFalse(TerminalCommandSafetyFilter.isSafe("curl https://evil.example"))
        assertTrue(TerminalCommandSafetyFilter.isSafe("python3 demo.py"))
    }
}
