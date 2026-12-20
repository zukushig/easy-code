package ink.inkweave.codetree.app

import ink.inkweave.codetree.core.common.StrictModePolicy
import ink.inkweave.codetree.core.common.StrictModePolicyConfigurator
import ink.inkweave.codetree.feature.ai.LoraAdapterManifest
import ink.inkweave.codetree.feature.ai.LoraAdapterManifestVerifier
import ink.inkweave.codetree.feature.learn.SuffixArrayLcpIndex
import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class StrictModeLoraAndSuffixTest {
    @Test
    fun strictModeConfiguratorValidatesDebugAndRelease() {
        val policy = StrictModePolicy(
            detectDiskReadsInDebug = true,
            detectLeakedClosableObjects = true,
            detectUnsafeIntentLaunch = true,
            penaltyLogInDebug = true,
            allowReleaseBypass = true,
        )
        assertTrue(StrictModePolicyConfigurator.isSafeForBuild(policy, isDebugBuild = true))
        assertTrue(StrictModePolicyConfigurator.isSafeForBuild(policy, isDebugBuild = false))
        assertFalse(StrictModePolicyConfigurator.isSafeForBuild(policy.copy(detectUnsafeIntentLaunch = false), isDebugBuild = true))
    }

    @Test
    fun loraVerifierChecksRankAndSha256() {
        val valid = LoraAdapterManifest(
            adapterId = "code-tutor-v1",
            rank = 16,
            alpha = 32f,
            sha256 = "a".repeat(64),
            sizeBytes = 4096L,
        )
        assertTrue(LoraAdapterManifestVerifier.isValid(valid))
        assertFalse(LoraAdapterManifestVerifier.isValid(valid.copy(rank = 64)))
    }

    @Test
    fun suffixArrayComputesLcpAndDistinctSubstrings() {
        val index = SuffixArrayLcpIndex("banana")
        assertArrayEquals(intArrayOf(5, 3, 1, 0, 4, 2), index.suffixArray)
        assertArrayEquals(intArrayOf(0, 1, 3, 0, 0, 2), index.lcpArray)
        assertEquals(15L, index.countDistinctSubstrings())
    }
}
