package ink.inkweave.codetree.app

import ink.inkweave.codetree.core.common.MacrobenchmarkRegressionGate
import ink.inkweave.codetree.feature.ai.MedusaTypicalAcceptFilter
import ink.inkweave.codetree.feature.learn.KmpStreamingMatcher
import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class BenchmarkMedusaAndKmpTest {
    @Test
    fun `macrobenchmark gate detects p90 regression over 10 percent`() {
        val pass = MacrobenchmarkRegressionGate.evaluateP90(baselineP90Ms = 500.0, currentP90Ms = 530.0)
        assertTrue(pass.passed)

        val fail = MacrobenchmarkRegressionGate.evaluateP90(baselineP90Ms = 500.0, currentP90Ms = 570.0)
        assertFalse(fail.passed)
    }

    @Test
    fun `medusa typical accept filter accepts high-probability tokens and computes speedup`() {
        assertTrue(MedusaTypicalAcceptFilter.shouldAccept(targetProb = 0.25, entropy = 1.0))
        assertFalse(MedusaTypicalAcceptFilter.shouldAccept(targetProb = 0.02, entropy = 0.5))
        assertTrue(MedusaTypicalAcceptFilter.expectedSpeedup(meanAcceptedLength = 2.8) > 2.0)
    }

    @Test
    fun `kmp streaming matcher computes prefix table and overlapping matches`() {
        assertArrayEquals(intArrayOf(0, 0, 1, 2, 3), KmpStreamingMatcher.buildPrefixFunction("ababa"))
        val matcher = KmpStreamingMatcher("aba")
        assertEquals(listOf(0, 2, 4), matcher.findAll("abababa"))
    }
}
