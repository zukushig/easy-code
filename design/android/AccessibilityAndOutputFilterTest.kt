package ink.inkweave.codetree.core.common

import ink.inkweave.codetree.feature.terminal.TerminalOutputSearchFilter
import org.junit.Assert.assertEquals
import org.junit.Test

class AccessibilityAndOutputFilterTest {
    @Test
    fun `buildNodeLabel formats TalkBack description with clamped mastery`() {
        val label = TopicAccessibilityLabelBuilder.buildNodeLabel(
            title = "慢启动",
            difficulty = "beginner",
            masteryPercent = 120,
            isBookmarked = true
        )
        assertEquals("慢启动，难度beginner，掌握度百分之100，已收藏", label)
    }

    @Test
    fun `terminal output search filter preserves 1-based line numbers`() {
        val hits = TerminalOutputSearchFilter.filterLines("ok\nERROR: timeout\ndone", "error")
        assertEquals(1, hits.size)
        assertEquals(2, hits.first().lineNumber)
    }
}
