package ink.inkweave.codetree.core.common

import ink.inkweave.codetree.feature.terminal.TerminalOutputTruncationHelper
import org.junit.Assert.assertEquals
import org.junit.Test

class VerificationSummaryAndTailTest {
    @Test
    fun `summarize computes executed ratio accurately`() {
        val stats = PackExampleVerificationSummary.summarize(listOf("executed", "executed", "unverified", "executed"))
        assertEquals(4, stats.totalExamples)
        assertEquals(3, stats.executedCount)
        assertEquals(75, stats.executedRatioPercent)
    }

    @Test
    fun `tailLines keeps only most recent N output lines`() {
        val tailed = TerminalOutputTruncationHelper.tailLines("1\n2\n3\n4\n5", maxLines = 3)
        assertEquals(listOf("3", "4", "5"), tailed)
    }
}
