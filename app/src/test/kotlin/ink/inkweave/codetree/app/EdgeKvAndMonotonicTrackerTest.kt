package ink.inkweave.codetree.app

import ink.inkweave.codetree.core.designsystem.EdgeToEdgeInsetsPolicyChecker
import ink.inkweave.codetree.core.designsystem.EdgeToEdgePolicy
import ink.inkweave.codetree.feature.ai.KvCacheQuantizer
import ink.inkweave.codetree.feature.learn.MonotonicWindowMasteryTracker
import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class EdgeKvAndMonotonicTrackerTest {
    @Test
    fun edgeToEdgePolicyRequiresTarget35AndPredictiveBack() {
        val valid = EdgeToEdgePolicy(
            enforceEdgeToEdge = true,
            enableOnBackInvokedCallback = true,
            targetSdk = 35,
            imePaddingEnabled = true,
            systemBarContrastEnforcement = false,
        )
        assertTrue(EdgeToEdgeInsetsPolicyChecker.isCompliant(valid))
        assertFalse(EdgeToEdgeInsetsPolicyChecker.isCompliant(valid.copy(targetSdk = 34)))
    }

    @Test
    fun kvCacheQuantizerRoundTripsWithinTolerance() {
        val input = floatArrayOf(-1.27f, 0.0f, 0.635f, 1.27f)
        val q = KvCacheQuantizer.quantizeSymmetricInt8(input)
        val restored = KvCacheQuantizer.dequantizeSymmetricInt8(q)
        assertEquals(-127, q.data[0].toInt())
        assertEquals(127, q.data[3].toInt())
        assertEquals(0.635f, restored[2], 0.02f)
    }

    @Test
    fun monotonicWindowComputesExactSlidingMax() {
        val peaks = MonotonicWindowMasteryTracker.slidingWindowMax(intArrayOf(1, 3, -1, -3, 5, 3, 6, 7), 3)
        assertArrayEquals(intArrayOf(3, 3, 5, 5, 6, 7), peaks)
    }
}
