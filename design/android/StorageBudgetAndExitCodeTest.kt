package ink.inkweave.codetree.core.common

import ink.inkweave.codetree.feature.terminal.TerminalExitCodeFormatter
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class StorageBudgetAndExitCodeTest {
    @Test
    fun `selectWithinBudget respects safety reserve`() {
        val picked = PackStorageBudgetPlanner.selectWithinBudget(
            candidates = listOf(PackSizeCandidate("p1", 1000), PackSizeCandidate("p2", 2500)),
            freeSpaceKb = 7000,
            reserveSafetyKb = 5000
        )
        assertEquals(listOf("p1"), picked)
    }

    @Test
    fun `exit code formatter explains timeout and oom signals`() {
        assertTrue(TerminalExitCodeFormatter.format(124).contains("超时"))
        assertTrue(TerminalExitCodeFormatter.format(137).contains("内存"))
    }
}
