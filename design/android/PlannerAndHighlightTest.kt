// 学习路径前置解锁规划器与代码语法高亮分词器单元测试。
package ink.inkweave.codetree.feature.learn

import ink.inkweave.codetree.core.model.Difficulty
import ink.inkweave.codetree.core.model.EdgeType
import ink.inkweave.codetree.core.model.KnowledgeEdge
import ink.inkweave.codetree.core.model.LearningPath
import ink.inkweave.codetree.core.model.LocalizedText
import ink.inkweave.codetree.core.model.Topic
import ink.inkweave.codetree.feature.terminal.CodeSandboxHighlightEngine
import ink.inkweave.codetree.feature.terminal.HighlightKind
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class PlannerAndHighlightTest {
    private fun topic(id: String, minutes: Int): Topic = Topic(
        id = id,
        domain = "python",
        difficulty = Difficulty.BEGINNER.name,
        title = LocalizedText(id, id),
        summary = LocalizedText("s", "s"),
        objectives = emptyList(),
        termIds = emptyList(),
        exampleIds = emptyList(),
        exerciseIds = emptyList(),
        estimatedMinutes = minutes,
    )

    @Test
    fun `unlocks dependent topic only after prerequisite mastered`() {
        val path = LearningPath(
            id = "path.test",
            difficulty = Difficulty.BEGINNER.name,
            title = LocalizedText("测试路径", "Test Path"),
            summary = LocalizedText("摘要", "Summary"),
            topicIds = listOf("t1", "t2", "t3"),
            estimatedMinutes = 35,
        )
        val topics = mapOf("t1" to topic("t1", 10), "t2" to topic("t2", 15), "t3" to topic("t3", 10))
        val edges = listOf(
            KnowledgeEdge(EdgeType.PREREQUISITE, "t1", "t2"),
            KnowledgeEdge(EdgeType.PREREQUISITE, "t2", "t3"),
        )
        val summary = LearningPathPlanner.plan(path, topics, edges, masteredTopicIds = setOf("t1"))
        assertEquals(PathStepState.COMPLETED, summary.stepStates["t1"])
        assertEquals(PathStepState.UNLOCKED, summary.stepStates["t2"])
        assertEquals(PathStepState.LOCKED, summary.stepStates["t3"])
        assertEquals("t2", summary.nextRecommendedTopicId)
        assertEquals(25, summary.remainingMinutes)
    }

    @Test
    fun `highlight engine classifies keywords strings numbers and comments`() {
        val codeSpans = CodeSandboxHighlightEngine.tokenizeLine("def add(x): return 'ok', 42")
        assertTrue(codeSpans.any { it.text == "def" && it.kind == HighlightKind.KEYWORD })
        assertTrue(codeSpans.any { it.text == "'ok'" && it.kind == HighlightKind.STRING })
        assertTrue(codeSpans.any { it.text == "42" && it.kind == HighlightKind.NUMBER })

        val commentSpans = CodeSandboxHighlightEngine.tokenizeLine("# inkweave comment")
        assertEquals(listOf(HighlightKind.COMMENT), commentSpans.map { it.kind })
    }
}
