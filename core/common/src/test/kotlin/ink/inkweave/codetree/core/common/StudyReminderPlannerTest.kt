package ink.inkweave.codetree.core.common

import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class StudyReminderPlannerTest {
    @Test
    fun `suppresses notifications during quiet hours or when zero due`() {
        assertFalse(TopicStudyReminderPlanner.evaluate(dueTopicsCount = 0, currentHour24 = 10).shouldNotify)
        assertFalse(TopicStudyReminderPlanner.evaluate(dueTopicsCount = 5, currentHour24 = 23).shouldNotify)
        assertFalse(TopicStudyReminderPlanner.evaluate(dueTopicsCount = 5, currentHour24 = 6).shouldNotify)

        val active = TopicStudyReminderPlanner.evaluate(dueTopicsCount = 4, currentHour24 = 19)
        assertTrue(active.shouldNotify)
        assertTrue(active.body.contains("4"))
    }
}
