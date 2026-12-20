// 学习连胜引擎与知识包快照自动回滚单元测试。
package ink.inkweave.codetree.feature.packs

import ink.inkweave.codetree.feature.learn.DailyActivityLog
import ink.inkweave.codetree.feature.learn.StreakAndGoalEngine
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class StreakAndRollbackTest {
    @Test
    fun `computes streak across consecutive days and unlocks milestones`() {
        val logs = listOf(
            DailyActivityLog(epochDay = 100L, xpEarned = 40, topicsCompleted = 3),
            DailyActivityLog(epochDay = 101L, xpEarned = 60, topicsCompleted = 4),
            DailyActivityLog(epochDay = 102L, xpEarned = 55, topicsCompleted = 4),
        )
        val eval = StreakAndGoalEngine.evaluate(logs, todayEpochDay = 102L, dailyXpGoal = 50)
        assertEquals(3, eval.currentStreakDays)
        assertEquals(3, eval.longestStreakDays)
        assertTrue(eval.todayGoalMet)
        assertTrue("STREAK_3" in eval.unlockedMilestones)
        assertTrue("TOPICS_10" in eval.unlockedMilestones)
    }

    @Test
    fun `rollback manager caps history and restores latest stable snapshot`() {
        val manager = PackRollbackManager(maxHistoryPerPack = 2)
        assertNull(manager.rollbackOnFailure("core.seed", "none"))

        manager.recordStableSnapshot(PackSnapshotRecord("core.seed", "0.1.0", "etag-1", 10L))
        manager.recordStableSnapshot(PackSnapshotRecord("core.seed", "0.2.0", "etag-2", 20L))
        manager.recordStableSnapshot(PackSnapshotRecord("core.seed", "0.3.0", "etag-3", 30L))

        val outcome = manager.rollbackOnFailure("core.seed", "sha256 mismatch")
        assertNotNull(outcome)
        assertTrue(outcome?.rolledBack == true)
        assertEquals("0.3.0", outcome?.activeVersion)
        assertEquals("etag-3", outcome?.activeEtag)
    }
}
