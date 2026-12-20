package ink.inkweave.codetree.feature.terminal

import ink.inkweave.codetree.core.common.TopicDependencyGraphValidator
import ink.inkweave.codetree.core.common.TopicEdgeSpec
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class GraphValidatorAndHighlighterTest {
    @Test
    fun `valid DAG returns topological order without missing or cycle nodes`() {
        val topics = listOf("a", "b", "c")
        val edges = listOf(TopicEdgeSpec("a", "b"), TopicEdgeSpec("b", "c"))
        val res = TopicDependencyGraphValidator.validate(topics, edges)
        assertTrue(res.isValidDag)
        assertEquals(listOf("a", "b", "c"), res.topologicalOrder)
        assertTrue(res.missingNodeIds.isEmpty())
        assertTrue(res.cycleNodeIds.isEmpty())
    }

    @Test
    fun `cycle and missing node are reported cleanly`() {
        val topics = listOf("a", "b")
        val edges = listOf(
            TopicEdgeSpec("a", "b"),
            TopicEdgeSpec("b", "a"),
            TopicEdgeSpec("b", "ghost")
        )
        val res = TopicDependencyGraphValidator.validate(topics, edges)
        assertFalse(res.isValidDag)
        assertEquals(listOf("ghost"), res.missingNodeIds)
        assertEquals(listOf("a", "b"), res.cycleNodeIds)
    }

    @Test
    fun `terminal highlighter extracts traceback line number`() {
        val sample = """
            Traceback (most recent call last):
              File "main.py", line 14, in <module>
            AssertionError: expected 42
            OK
        """.trimIndent()
        val lines = TerminalOutputHighlighter.highlightAll(sample)
        assertEquals(4, lines.size)
        assertEquals(TerminalLineKind.ERROR_TRACE, lines[0].kind)
        assertEquals(14, lines[1].sourceLineNumber)
        assertEquals(TerminalLineKind.ERROR_TRACE, lines[2].kind)
        assertEquals(TerminalLineKind.SUCCESS, lines[3].kind)
    }
}
