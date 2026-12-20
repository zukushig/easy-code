package ink.inkweave.codetree.app

import ink.inkweave.codetree.core.common.MediaCodecHardwareGuard
import ink.inkweave.codetree.feature.ai.FlashAttentionOnlineScaler
import ink.inkweave.codetree.feature.learn.MinCostMaxFlowSpfaSolver
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class CodecFlashAndMcmfTest {
    @Test
    fun `hardware codec guard allows valid instance and falls back on low memory`() {
        val ok = MediaCodecHardwareGuard.evaluate(mimeType = "video/hevc", activeInstances = 1)
        assertTrue(ok.allowHardware)
        assertFalse(ok.fallbackToSoftware)

        val lowMem = MediaCodecHardwareGuard.evaluate(
            mimeType = "video/hevc",
            activeInstances = 1,
            isLowMemory = true,
        )
        assertFalse(lowMem.allowHardware)
        assertTrue(lowMem.fallbackToSoftware)
    }

    @Test
    fun `flash attention online scaler normalizes probabilities to 1`() {
        val probs = FlashAttentionOnlineScaler.normalize(listOf(1.0, 2.0, 3.0, 4.0, 2.0), tileSize = 2)
        assertEquals(5, probs.size)
        assertEquals(1.0, probs.sum(), 1e-9)
        assertTrue(probs[3] > probs[2])
    }

    @Test
    fun `min cost max flow solver finds optimal flow and cost`() {
        val solver = MinCostMaxFlowSpfaSolver(4)
        solver.addEdge(0, 1, 2, 1)
        solver.addEdge(0, 2, 1, 2)
        solver.addEdge(1, 2, 1, 1)
        solver.addEdge(1, 3, 1, 3)
        solver.addEdge(2, 3, 2, 1)

        val result = solver.solve(0, 3)
        assertEquals(3, result.maxFlow)
        assertEquals(10, result.minCost)
    }
}
