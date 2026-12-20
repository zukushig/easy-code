package ink.inkweave.codetree.app

import ink.inkweave.codetree.core.common.ComponentExportSpec
import ink.inkweave.codetree.core.common.ExportedComponentPolicyAuditor
import ink.inkweave.codetree.feature.ai.NucleusTopPSampler
import ink.inkweave.codetree.feature.learn.TarjanDependencyCycleDetector
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class ExportedSamplerAndTarjanTest {
    @Test
    fun exportedAuditorRejectsUnlistedProviders() {
        val allowed = setOf("MainActivity")
        assertTrue(
            ExportedComponentPolicyAuditor.isManifestCompliant(
                listOf(
                    ComponentExportSpec("MainActivity", "activity", true),
                    ComponentExportSpec("FileProvider", "provider", false),
                ),
                allowedExportedActivities = allowed,
                pendingIntentImmutable = true,
                receiverNotExportedFlagSet = true,
            )
        )
        assertFalse(
            ExportedComponentPolicyAuditor.isManifestCompliant(
                listOf(ComponentExportSpec("FileProvider", "provider", true)),
                allowedExportedActivities = allowed,
                pendingIntentImmutable = true,
                receiverNotExportedFlagSet = true,
            )
        )
    }

    @Test
    fun nucleusSamplerTruncatesToTopP() {
        val kept = NucleusTopPSampler.filterTopP(doubleArrayOf(5.0, 2.0, -3.0), temperature = 1.0, topP = 0.9)
        assertEquals(1, kept.size)
        assertEquals(0, kept[0].tokenId)
    }

    @Test
    fun tarjanDetectsDirectedCycleScc() {
        val detector = TarjanDependencyCycleDetector(4)
        val cycles = detector.findCycleComponents(
            listOf(
                listOf(1),
                listOf(2),
                listOf(0, 3),
                emptyList(),
            )
        )
        assertEquals(1, cycles.size)
        assertEquals(setOf(0, 1, 2), cycles[0].toSet())
    }
}
