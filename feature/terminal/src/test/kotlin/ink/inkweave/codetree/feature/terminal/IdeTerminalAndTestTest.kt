package ink.inkweave.codetree.feature.terminal

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class IdeTerminalAndTestTest {
    @Test
    fun terminalExecutesCommandsAndClears() {
        var state = TerminalSessionState()
        state = IdeIntegratedTerminalEngine.execute(state, "ls")
        assertTrue(state.outputLines.any { it.text.contains("main.py") })
        assertEquals(listOf("ls"), state.history)
        state = IdeIntegratedTerminalEngine.execute(state, "clear")
        assertTrue(state.outputLines.isEmpty())
    }

    @Test
    fun testRunnerSummarizesAndPassesSuite() {
        val initial = listOf(
            IdeTestCaseResult("t1", "test_binary_search", TestCaseStatus.PENDING),
            IdeTestCaseResult("t2", "test_edge_empty", TestCaseStatus.FAILED, 5L, "Expected -1")
        )
        val summary = IdeTestRunnerState.summarize(initial)
        assertEquals(2, summary.total)
        assertEquals(0, summary.passed)
        assertEquals(1, summary.failed)

        val afterRun = IdeTestRunnerState.markAllPassed(initial, 8L)
        assertEquals(2, afterRun.passed)
        assertEquals(0, afterRun.failed)
    }
}
