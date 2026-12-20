package ink.inkweave.codetree.core.common

import ink.inkweave.codetree.feature.terminal.TerminalExecutionQuotaGuard
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class ChecksumAuditorAndHeatmapTest {
    @Test
    fun `auditor flags missing and corrupted pack files`() {
        val report = PackChecksumManifestAuditor.audit(
            expectedSha256 = mapOf("a.json" to "h1", "b.json" to "h2", "c.json" to "h3"),
            actualSha256 = mapOf("a.json" to "h1", "b.json" to "bad")
        )
        assertFalse(report.isHealthy)
        assertEquals(listOf("c.json"), report.missingFiles)
        assertEquals(listOf("b.json"), report.corruptedFiles)
    }

    @Test
    fun `heatmap levels and runtime quota guard behave within bounds`() {
        assertEquals(listOf(0, 1, 2, 3, 4), TopicLearningHeatmapCalculator.buildLevels(listOf(0, 1, 3, 5, 8)))
        assertTrue(TerminalExecutionQuotaGuard.isRuntimeAllowed("python3"))
        assertFalse(TerminalExecutionQuotaGuard.isRuntimeAllowed("curl"))
    }
}
