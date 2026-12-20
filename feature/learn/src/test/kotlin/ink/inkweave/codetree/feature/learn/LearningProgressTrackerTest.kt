// LearningProgressTracker 单元测试骨架，验证前置拓扑顺序推荐与掌握计数。
package ink.inkweave.codetree.feature.learn

import ink.inkweave.codetree.core.model.LearningPath
import ink.inkweave.codetree.core.model.TopicEdge
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class LearningProgressTrackerTest {

    @Test
    fun recommendsFirstUnmasteredTopicWithSatisfiedPrerequisites() {
        val path = LearningPath(
            id = "p1",
            difficulty = "beginner",
            title = mapOf("zh-CN" to "基础"),
            summary = mapOf("zh-CN" to "摘要"),
            topicIds = listOf("t1", "t2"),
        )
        val edges = listOf(TopicEdge("prerequisite", "t1", "t2"))
        val tracker = LearningProgressTracker()

        assertEquals("t1", tracker.nextRecommendedTopic(path, edges))
        tracker.markExercisePassed("t1")
        assertEquals("t2", tracker.nextRecommendedTopic(path, edges))
        tracker.markExercisePassed("t2")
        assertNull(tracker.nextRecommendedTopic(path, edges))
        assertEquals(2, tracker.masteredCount())
    }
}
