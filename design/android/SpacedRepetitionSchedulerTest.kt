package ink.inkweave.codetree.core.common

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class SpacedRepetitionSchedulerTest {
    @Test
    fun `successful reviews progress intervals from 1 to 6 to ease-scaled`() {
        val s0 = RepetitionCardState()
        val s1 = SpacedRepetitionScheduler.review(s0, qualityGrade = 5, todayEpochDay = 100L)
        assertEquals(1, s1.intervalDays)
        assertEquals(101L, s1.nextDueEpochDay)

        val s2 = SpacedRepetitionScheduler.review(s1, qualityGrade = 5, todayEpochDay = 101L)
        assertEquals(6, s2.intervalDays)
        assertEquals(107L, s2.nextDueEpochDay)

        val s3 = SpacedRepetitionScheduler.review(s2, qualityGrade = 4, todayEpochDay = 107L)
        assertTrue(s3.intervalDays > 6)
        assertEquals(3, s3.repetitions)
    }

    @Test
    fun `low quality grade resets repetitions and clamps ease factor`() {
        val state = RepetitionCardState(repetitions = 4, intervalDays = 20, easeFactor = 1.35f)
        val lapsed = SpacedRepetitionScheduler.review(state, qualityGrade = 0, todayEpochDay = 200L)
        assertEquals(0, lapsed.repetitions)
        assertEquals(1, lapsed.intervalDays)
        assertEquals(201L, lapsed.nextDueEpochDay)
        assertTrue(lapsed.easeFactor >= 1.3f)
    }
}
