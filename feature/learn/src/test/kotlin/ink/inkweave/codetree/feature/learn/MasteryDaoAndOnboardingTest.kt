// 新手引导清单状态机与 Room 掌握度实体单元测试。
package ink.inkweave.codetree.feature.learn

import ink.inkweave.codetree.core.database.TopicMasteryEntity
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class MasteryDaoAndOnboardingTest {
    @Test
    fun `onboarding checklist tracks partial and full completion`() {
        val partial = OnboardingChecklistState.evaluate(setOf(OnboardingStep.PICK_FIRST_PACK))
        assertFalse(partial.allFinished)
        assertEquals(OnboardingStep.RUN_OFFLINE_EXAMPLE, partial.nextStep)
        assertEquals(1f / 3f, partial.completionFraction, 0.01f)

        val done = OnboardingChecklistState.evaluate(OnboardingStep.entries.toSet())
        assertTrue(done.allFinished)
        assertNull(done.nextStep)
        assertEquals(1.0f, done.completionFraction, 0.001f)
    }

    @Test
    fun `topic mastery entity retains spaced repetition metadata`() {
        val entity = TopicMasteryEntity("py.list", mastered = true, nextReviewEpochDay = 200L, reviewCount = 3, totalXp = 75)
        assertTrue(entity.mastered)
        assertEquals(200L, entity.nextReviewEpochDay)
        assertEquals(75, entity.totalXp)
    }
}
