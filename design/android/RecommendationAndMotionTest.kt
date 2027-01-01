// 个性化推荐引擎、离线包导出清单与无障碍动效策略单元测试。
package ink.inkweave.codetree.feature.learn

import ink.inkweave.codetree.core.designsystem.AccessibilityAndMotionPolicy
import ink.inkweave.codetree.core.model.Difficulty
import ink.inkweave.codetree.core.model.EdgeType
import ink.inkweave.codetree.core.model.KnowledgeEdge
import ink.inkweave.codetree.core.model.LocalizedText
import ink.inkweave.codetree.core.model.Topic
import ink.inkweave.codetree.feature.packs.BundleEntryInput
import ink.inkweave.codetree.feature.packs.OfflineBundleExporter
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class RecommendationAndMotionTest {
    private fun topic(id: String, domain: String): Topic = Topic(
        id = id,
        domain = domain,
        difficulty = Difficulty.BEGINNER.name,
        title = LocalizedText(id, id),
        summary = LocalizedText("s", "s"),
        objectives = emptyList(),
        termIds = emptyList(),
        exampleIds = emptyList(),
        exerciseIds = emptyList(),
        estimatedMinutes = 10,
    )

    @Test
    fun `recommendation engine prioritizes overdue then domain continuity and skips locked`() {
        val topics = listOf(
            topic("t1", "python"),
            topic("t2", "python"),
            topic("t3", "algorithms"),
            topic("t4", "algorithms"),
        )
        val edges = listOf(KnowledgeEdge(EdgeType.PREREQUISITE, "t3", "t4"))
        val recs = TopicRecommendationEngine.recommendTop(
            topics = topics,
            edges = edges,
            masteredIds = setOf("t1"),
            overdueIds = setOf("t1"),
            preferredDomain = "python",
            limit = 3,
        )
        assertEquals(listOf("t1", "t2", "t3"), recs.map { it.topicId })
        assertEquals(RecommendationReason.OVERDUE_REVIEW, recs[0].reason)
        assertEquals(RecommendationReason.CONTINUE_DOMAIN, recs[1].reason)
    }

    @Test
    fun `bundle exporter sorts entries deterministically and motion policy respects reduceMotion`() {
        val manifest = OfflineBundleExporter.buildManifest(
            packId = "core.seed",
            version = "0.1.0",
            files = listOf(
                BundleEntryInput("content/topics.json", "[]".toByteArray()),
                BundleEntryInput("LICENSE", "CC".toByteArray()),
            ),
        )
        assertEquals(listOf("LICENSE", "content/topics.json"), manifest.entries.map { it.relativePath })
        assertEquals(4, manifest.totalBytes)

        val reduced = AccessibilityAndMotionPolicy.resolveMotion(reduceMotion = true)
        assertEquals(0, reduced.durationMillis)
        assertFalse(reduced.allowSpringBounce)
        assertTrue(reduced.minTouchTargetDp >= 48)
    }
}
