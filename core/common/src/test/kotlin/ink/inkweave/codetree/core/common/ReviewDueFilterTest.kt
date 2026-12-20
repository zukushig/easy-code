package ink.inkweave.codetree.core.common

import org.junit.Assert.assertEquals
import org.junit.Test

class ReviewDueFilterTest {
    @Test
    fun `due filter excludes future items and prioritizes most overdue then lowest ease`() {
        val items = listOf(
            ScheduledReviewItem("t.future", RepetitionCardState(nextDueEpochDay = 105L, easeFactor = 1.5f)),
            ScheduledReviewItem("t.today.hard", RepetitionCardState(nextDueEpochDay = 100L, easeFactor = 1.4f)),
            ScheduledReviewItem("t.today.easy", RepetitionCardState(nextDueEpochDay = 100L, easeFactor = 2.5f)),
            ScheduledReviewItem("t.overdue", RepetitionCardState(nextDueEpochDay = 97L, easeFactor = 2.2f))
        )
        val due = TopicReviewDueFilter.selectDueTopics(items, todayEpochDay = 100L)
        assertEquals(
            listOf("t.overdue", "t.today.hard", "t.today.easy"),
            due.map { it.topicId }
        )
    }
}
