package ink.inkweave.codetree.app

import ink.inkweave.codetree.core.network.SpkiPinRotationValidator
import ink.inkweave.codetree.core.network.TlsPinningConfig
import ink.inkweave.codetree.feature.ai.ExecuTorchMemoryArenaPlanner
import ink.inkweave.codetree.feature.ai.TensorLiveness
import ink.inkweave.codetree.feature.learn.KmpZPrefixMatcher
import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class PinningArenaAndKmpTest {
    @Test
    fun spkiPinValidatorRequiresPrimaryAndBackup() {
        val valid = TlsPinningConfig(
            enforceSpkiPinning = true,
            pinnedHost = "inkweave.ink",
            pins = listOf(
                "sha256/" + "A".repeat(43) + "=",
                "sha256/" + "B".repeat(43) + "=",
            ),
            expirationIsoDate = "2027-06-01",
        )
        assertTrue(SpkiPinRotationValidator.isCompliant(valid))
        assertFalse(SpkiPinRotationValidator.isCompliant(valid.copy(pins = listOf("sha256/" + "A".repeat(43) + "="))))
    }

    @Test
    fun memoryArenaPlannerComputesSweepLinePeak() {
        val peak = ExecuTorchMemoryArenaPlanner.computePeakArenaBytes(
            listOf(
                TensorLiveness(0, 2, 1024L),
                TensorLiveness(1, 3, 2048L),
                TensorLiveness(3, 4, 512L),
            )
        )
        assertEquals(3072L, peak)
    }

    @Test
    fun kmpAndZArrayMatchExpectedVectors() {
        assertArrayEquals(intArrayOf(0, 0, 1, 2, 3, 0, 1), KmpZPrefixMatcher.prefixFunction("ababaca"))
        assertArrayEquals(intArrayOf(0, 1, 0, 0, 3, 1, 0), KmpZPrefixMatcher.zArray("aabxaab"))
    }
}
