package ink.inkweave.codetree.core.common

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class StudyStreakAndFilterTest {
    @Test
    fun `streak deduplicates same-day events and computes longest`() {
        val days = listOf(100L, 101L, 101L, 102L, 105L, 106L)
        val snap = OfflineStudyStreakCalculator.calculate(days, todayEpochDay = 106L)
        assertEquals(2, snap.currentStreakDays)
        assertEquals(3, snap.longestStreakDays)
        assertTrue(snap.completedToday)
        assertEquals(0, snap.freezeDaysUsed)
    }

    @Test
    fun `streak bridges single missed day when freeze day is available`() {
        val days = listOf(200L, 201L, 203L)
        val snap = OfflineStudyStreakCalculator.calculate(
            completedEpochDays = days,
            todayEpochDay = 203L,
            availableFreezeDays = 1
        )
        assertEquals(3, snap.currentStreakDays)
        assertEquals(1, snap.freezeDaysUsed)
        assertTrue(snap.completedToday)
    }

    @Test
    fun `empty history yields zero streak`() {
        val snap = OfflineStudyStreakCalculator.calculate(emptyList(), todayEpochDay = 300L)
        assertEquals(0, snap.currentStreakDays)
        assertEquals(0, snap.longestStreakDays)
        assertFalse(snap.completedToday)
    }
}
