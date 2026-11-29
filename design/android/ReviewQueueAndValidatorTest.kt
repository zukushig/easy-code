// 每日复习队列引擎与轻量 JSON 契约预检器单元测试。
package ink.inkweave.codetree.feature.learn

import ink.inkweave.codetree.core.common.JsonSchemaLiteValidator
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class ReviewQueueAndValidatorTest {
    @Test
    fun `prioritizes most overdue topics and caps daily review count`() {
        val schedules = listOf(
            TopicReviewSchedule("t3", "节点3", dueEpochDay = 100L, estimatedMinutes = 5),
            TopicReviewSchedule("t1", "节点1", dueEpochDay = 95L, estimatedMinutes = 10),
            TopicReviewSchedule("t2", "节点2", dueEpochDay = 98L, estimatedMinutes = 8),
            TopicReviewSchedule("t4", "未来", dueEpochDay = 105L, estimatedMinutes = 12),
        )
        val q = ReviewQueueEngine.buildDailyQueue(schedules, todayEpochDay = 100L, maxDailyItems = 2)
        assertEquals(listOf("t1", "t2"), q.dueTopics.map { it.topicId })
        assertEquals(2, q.overdueCount)
        assertEquals(18, q.totalEstimatedMinutes)
    }

    @Test
    fun `manifest validator catches missing required fields and accepts valid manifest`() {
        val bad = JsonSchemaLiteValidator.validateManifestJson("""{"packId":"x"}""")
        assertTrue(bad.any { it.field == "schemaVersion" })
        assertTrue(bad.any { it.field == "files" })

        val ok = JsonSchemaLiteValidator.validateManifestJson(
            """{"schemaVersion":1,"packId":"core.seed","version":"0.1.0","entry":"content/topics.json","files":[{"path":"a"}]}""",
        )
        assertTrue(ok.isEmpty())
    }
}
