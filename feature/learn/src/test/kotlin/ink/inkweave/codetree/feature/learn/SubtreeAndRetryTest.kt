// 局部子图提取、下载重试退避与学习时长统计单元测试。
package ink.inkweave.codetree.feature.learn

import ink.inkweave.codetree.core.model.EdgeType
import ink.inkweave.codetree.core.model.KnowledgeEdge
import ink.inkweave.codetree.feature.packs.PackDownloadRetryPolicy
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class SubtreeAndRetryTest {
    @Test
    fun `subtree extractor bounds k-hop neighborhood and filters edges`() {
        val edges = listOf(
            KnowledgeEdge(EdgeType.PREREQUISITE, "a", "b"),
            KnowledgeEdge(EdgeType.PREREQUISITE, "b", "c"),
            KnowledgeEdge(EdgeType.PREREQUISITE, "c", "d"),
        )
        val sub = TopicGraphSubtreeExtractor.extractNeighborhood("a", edges, maxHops = 1, maxNodes = 10)
        assertEquals(setOf("a", "b"), sub.visibleTopicIds)
        assertEquals(1, sub.visibleEdges.size)
    }

    @Test
    fun `retry policy retries 503 with exponential backoff and rejects 404`() {
        val r503 = PackDownloadRetryPolicy.evaluate(httpStatus = 503, attemptIndex = 1)
        assertTrue(r503.shouldRetry)
        assertEquals(10L, r503.delaySeconds)

        val r404 = PackDownloadRetryPolicy.evaluate(httpStatus = 404, attemptIndex = 0)
        assertFalse(r404.shouldRetry)
    }

    @Test
    fun `session timer ignores idle gaps exceeding threshold`() {
        val timer = StudySessionTimerTracker(maxIdleGapSeconds = 300L)
        timer.recordHeartbeat(1000L)
        timer.recordHeartbeat(1120L)
        val afterIdle = timer.recordHeartbeat(2000L)
        assertEquals(120L, afterIdle.activeSeconds)
        assertEquals(2, afterIdle.activeMinutesRounded)
    }
}
