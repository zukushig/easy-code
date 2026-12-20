package ink.inkweave.codetree.app

import ink.inkweave.codetree.feature.ui.TopicQuizStreakTracker
import org.junit.Assert.assertEquals
import org.junit.Test

class QuizStreakTrackerTest {
    @Test
    fun `combo tracker scales xp at 3+ and 5+ streaks and resets on wrong answer`() {
        val tracker = TopicQuizStreakTracker(baseXpPerCorrect = 10)
        repeat(2) { tracker.recordAnswer(true) }
        assertEquals(20, tracker.snapshot().totalXp)

        val s3 = tracker.recordAnswer(true)
        assertEquals(1.25f, s3.multiplier, 0.001f)
        assertEquals(32, s3.totalXp)

        tracker.recordAnswer(true)
        val s5 = tracker.recordAnswer(true)
        assertEquals(1.5f, s5.multiplier, 0.001f)
        assertEquals(5, s5.maxCombo)

        val reset = tracker.recordAnswer(false)
        assertEquals(0, reset.currentCombo)
        assertEquals(5, reset.maxCombo)
    }
}
