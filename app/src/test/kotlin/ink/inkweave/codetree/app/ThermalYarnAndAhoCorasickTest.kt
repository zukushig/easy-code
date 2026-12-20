package ink.inkweave.codetree.app

import ink.inkweave.codetree.core.common.ThermalAction
import ink.inkweave.codetree.core.common.ThermalThrottlingGovernor
import ink.inkweave.codetree.feature.ai.RopeYarnFrequencyScaler
import ink.inkweave.codetree.feature.learn.AhoCorasickMatcher
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class ThermalYarnAndAhoCorasickTest {
    @Test
    fun `thermal governor scales down under elevated temperature and suspends on critical`() {
        val normal = ThermalThrottlingGovernor.evaluate(skinTempCelsius = 36.5)
        assertEquals(ThermalAction.NORMAL, normal.action)
        assertEquals(4, normal.maxWorkerThreads)

        val throttled = ThermalThrottlingGovernor.evaluate(skinTempCelsius = 43.0)
        assertEquals(ThermalAction.REDUCE_BATCH_AND_THREADS, throttled.action)
        assertEquals(2, throttled.maxWorkerThreads)

        val critical = ThermalThrottlingGovernor.evaluate(skinTempCelsius = 46.5)
        assertEquals(ThermalAction.SUSPEND_HEAVY_INFERENCE, critical.action)
        assertEquals(1, critical.maxBatchSize)
    }

    @Test
    fun `yarn frequency scaler computes positive mscale and bounded frequencies`() {
        val mscale = RopeYarnFrequencyScaler.attentionMscale(contextScale = 4.0)
        assertTrue(mscale > 1.1)

        val lowDim = RopeYarnFrequencyScaler.blendInverseFrequency(dimIndex = 0, headDim = 64)
        val highDim = RopeYarnFrequencyScaler.blendInverseFrequency(dimIndex = 62, headDim = 64)
        assertTrue(lowDim > highDim)
    }

    @Test
    fun `aho corasick matcher finds nested and overlapping patterns`() {
        val matcher = AhoCorasickMatcher(listOf("he", "she", "hers"))
        val hits = matcher.findAll("ushers").map { it.pattern }.toSet()
        assertEquals(setOf("she", "he", "hers"), hits)
    }
}
