package ink.inkweave.codetree.app

import ink.inkweave.codetree.feature.packs.PackDownloadQueueManager
import ink.inkweave.codetree.feature.packs.QueueStatus
import ink.inkweave.codetree.feature.ui.TopicStudyTimeEstimator
import org.junit.Assert.assertEquals
import org.junit.Test

class QueueManagerAndEstimatorTest {
    @Test
    fun `queue manager enforces max concurrent cap and promotes on completion`() {
        val mgr = PackDownloadQueueManager(maxConcurrent = 2)
        mgr.enqueue("p1")
        mgr.enqueue("p2")
        mgr.enqueue("p3")
        val s1 = mgr.snapshot().associateBy { it.packId }
        assertEquals(QueueStatus.ACTIVE, s1["p1"]?.status)
        assertEquals(QueueStatus.ACTIVE, s1["p2"]?.status)
        assertEquals(QueueStatus.PENDING, s1["p3"]?.status)

        mgr.markCompleted("p1")
        val s2 = mgr.snapshot().associateBy { it.packId }
        assertEquals(QueueStatus.COMPLETED, s2["p1"]?.status)
        assertEquals(QueueStatus.ACTIVE, s2["p3"]?.status)
    }

    @Test
    fun `study time estimator computes remaining days with ceiling division`() {
        val est = TopicStudyTimeEstimator.estimate(
            topicMinutes = listOf(15, 15, 15, 20),
            completedIndices = setOf(0),
            dailyBudgetMinutes = 30
        )
        assertEquals(3, est.remainingTopics)
        assertEquals(50, est.remainingMinutes)
        assertEquals(2, est.estimatedDays)
    }
}
