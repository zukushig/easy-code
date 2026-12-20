package ink.inkweave.codetree.app

import ink.inkweave.codetree.feature.learn.OfflineTopicBookmarkSync
import ink.inkweave.codetree.feature.learn.TopicBookmarkItem
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class DiagnosticsAndBookmarkTest {
    @Test
    fun resolvesCnMirrorsAndOrdersReviewQueue() {
        val repos = GradleMirrorRepositoryConfig.resolveRepositories(useCnMirrors = true)
        assertTrue(repos.first().contains("maven.aliyun.com"))
        assertEquals(4, repos.size)

        val queue = OfflineTopicBookmarkSync.dueReviewQueue(
            items = listOf(
                TopicBookmarkItem("t2", 2000L, 2),
                TopicBookmarkItem("t1", 3000L, 1),
                TopicBookmarkItem("t3", 9999L, 0)
            ),
            nowEpochMs = 5000L
        )
        assertEquals(listOf("t1", "t2"), queue.map { it.topicId })
    }
}
