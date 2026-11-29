package ink.inkweave.codetree.core.common

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class MasteryDecayEstimatorTest {
    @Test
    fun `retention decays monotonically and higher stability decays slower`() {
        assertEquals(1.0f, TopicMasteryDecayEstimator.estimateRetention(0, 7.0f), 0.0001f)
        val r3 = TopicMasteryDecayEstimator.estimateRetention(3, 7.0f)
        val r10 = TopicMasteryDecayEstimator.estimateRetention(10, 7.0f)
        assertTrue(r3 in 0.0f..1.0f)
        assertTrue(r3 > r10)

        val highStability = TopicMasteryDecayEstimator.estimateRetention(10, 21.0f)
        assertTrue(highStability > r10)
    }
}
