// 知识包目录双语检索与学习路径全掌握边界单元测试。
package ink.inkweave.codetree.feature.packs

import ink.inkweave.codetree.core.model.Difficulty
import ink.inkweave.codetree.core.model.LearningPath
import ink.inkweave.codetree.core.model.LocalizedText
import ink.inkweave.codetree.feature.learn.LearningPathPlanner
import ink.inkweave.codetree.feature.learn.PathStepState
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class CatalogAndPathUiTest {
    @Test
    fun `catalog search matches chinese or english and prioritizes installed packs`() {
        val catalog = listOf(
            CatalogPackSummary("graphs.algorithms", "图论与路径搜索", "Graph Algorithms", "algorithms", 6, 18000L, false),
            CatalogPackSummary("core.seed", "核心种子包", "Core Seed", "python", 16, 42000L, true),
            CatalogPackSummary("crypto.applied", "应用密码学", "Applied Crypto", "security", 6, 16000L, true),
        )
        val res = PackCatalogSearchEngine.search(catalog, query = "图论")
        assertEquals(listOf("graphs.algorithms"), res.map { it.packId })

        val all = PackCatalogSearchEngine.search(catalog, query = "")
        assertEquals(listOf("core.seed", "crypto.applied", "graphs.algorithms"), all.map { it.packId })
        assertEquals("1.5 KB", PackCatalogSearchEngine.formatSizeReadable(1536L))
    }

    @Test
    fun `learning path planner returns null recommendation when all topics mastered`() {
        val path = LearningPath(
            id = "path.done",
            difficulty = Difficulty.BEGINNER.name,
            title = LocalizedText("完成路径", "Done Path"),
            summary = LocalizedText("摘要", "Summary"),
            topicIds = listOf("a", "b"),
            estimatedMinutes = 20,
        )
        val summary = LearningPathPlanner.plan(path, emptyMap(), emptyList(), masteredTopicIds = setOf("a", "b"))
        assertEquals(PathStepState.COMPLETED, summary.stepStates["a"])
        assertEquals(PathStepState.COMPLETED, summary.stepStates["b"])
        assertNull(summary.nextRecommendedTopicId)
        assertEquals(0, summary.remainingMinutes)
    }
}
