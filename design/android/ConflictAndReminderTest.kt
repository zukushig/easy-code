// 同步冲突裁决器与免打扰学习提醒调度器单元测试。
package ink.inkweave.codetree.feature.packs

import ink.inkweave.codetree.feature.learn.ReminderPolicy
import ink.inkweave.codetree.feature.learn.StudyReminderScheduler
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class ConflictAndReminderTest {
    @Test
    fun `sync conflict resolver handles noop upgrade and downgrade`() {
        val same = SyncConflictResolver.resolve(SyncStateSnapshot("core.seed", "0.2.0", "e1", "0.2.0", "e1"))
        assertEquals(ConflictAction.NO_OP, same.action)

        val upgrade = SyncConflictResolver.resolve(SyncStateSnapshot("core.seed", "0.2.0", "e1", "0.3.0", "e2"))
        assertEquals(ConflictAction.APPLY_REMOTE_PRESERVE_PROGRESS, upgrade.action)

        val downgrade = SyncConflictResolver.resolve(SyncStateSnapshot("core.seed", "0.3.0", "e2", "0.2.0", "e1"))
        assertEquals(ConflictAction.REJECT_DOWNGRADE, downgrade.action)
    }

    @Test
    fun `reminder scheduler defers quiet hours to morning wake hour`() {
        val policy = ReminderPolicy(targetHour = 23, quietStartHour = 22, quietEndHour = 8, enabled = true)
        val window = StudyReminderScheduler.computeNextDelay(currentHour = 21, currentMinute = 30, policy = policy)
        assertTrue(window.shouldSchedule)
        assertTrue(window.deferredForQuietHours)
        assertEquals(630, window.delayMinutes)

        val disabled = StudyReminderScheduler.computeNextDelay(10, 0, policy.copy(enabled = false))
        assertFalse(disabled.shouldSchedule)
    }
}
