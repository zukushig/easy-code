package ink.inkweave.codetree.app

import ink.inkweave.codetree.core.common.ComposeScreenshotDiffGate
import ink.inkweave.codetree.feature.ai.BeamHypothesis
import ink.inkweave.codetree.feature.ai.BeamSearchHypothesisPruner
import ink.inkweave.codetree.feature.learn.MonotonicQueueWindowSolver
import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class ScreenshotBeamAndQueueTest {
    @Test
    fun `screenshot diff gate enforces pixel tolerance and golden update approval`() {
        val pass = ComposeScreenshotDiffGate.evaluate(diffPixels = 100, totalPixels = 100_000)
        assertTrue(pass.passed)
        assertFalse(pass.requireOwnerApproval)

        val fail = ComposeScreenshotDiffGate.evaluate(diffPixels = 2000, totalPixels = 100_000)
        assertFalse(fail.passed)

        val update = ComposeScreenshotDiffGate.evaluate(diffPixels = 5000, totalPixels = 100_000, isGoldenUpdate = true)
        assertTrue(update.passed)
        assertTrue(update.requireOwnerApproval)
    }

    @Test
    fun `beam search pruner applies length penalty and selects top hypotheses`() {
        val shortSeq = BeamHypothesis(listOf(1, 2), sumLogProb = -4.0)
        val longSeq = BeamHypothesis(listOf(1, 2, 3, 4, 5, 6), sumLogProb = -5.0)
        val top = BeamSearchHypothesisPruner.pruneTopK(listOf(shortSeq, longSeq), beamWidth = 1)
        assertEquals(listOf(longSeq), top)
    }

    @Test
    fun `monotonic queue computes exact sliding window maximums`() {
        val input = intArrayOf(1, 3, -1, -3, 5, 3, 6, 7)
        val actual = MonotonicQueueWindowSolver.slidingWindowMax(input, windowSize = 3)
        assertArrayEquals(intArrayOf(3, 3, 5, 5, 6, 7), actual)
    }
}
