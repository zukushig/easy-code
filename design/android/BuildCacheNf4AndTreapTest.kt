package ink.inkweave.codetree.app

import ink.inkweave.codetree.core.common.BuildCacheRelocatabilityGuard
import ink.inkweave.codetree.feature.ai.Nf4BlockDequantizer
import ink.inkweave.codetree.feature.learn.FhqTreapIntervalSequence
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class BuildCacheNf4AndTreapTest {
    @Test
    fun `build cache guard enforces relative paths and ci-only remote push`() {
        val ciOk = BuildCacheRelocatabilityGuard.evaluate(
            pathSensitivity = "RELATIVE",
            isCiEnvironment = true,
            reproducibleArchives = true,
        )
        assertTrue(ciOk.isCacheable)
        assertTrue(ciOk.allowRemotePush)

        val localNoPush = BuildCacheRelocatabilityGuard.evaluate(
            pathSensitivity = "RELATIVE",
            isCiEnvironment = false,
            reproducibleArchives = true,
        )
        assertTrue(localNoPush.isCacheable)
        assertFalse(localNoPush.allowRemotePush)
    }

    @Test
    fun `nf4 dequantizer unpacks nibbles and scales correctly`() {
        val out = Nf4BlockDequantizer.dequantizeBlock(intArrayOf(0x0F, 0x70), absmaxScale = 0.5)
        assertEquals(4, out.size)
        assertEquals(-0.5, out[0], 1e-9)
        assertEquals(0.5, out[1], 1e-9)
        assertEquals(0.0, out[2], 1e-9)
        assertEquals(-0.5, out[3], 1e-9)
    }

    @Test
    fun `fhq treap reverses subrange accurately`() {
        val treap = FhqTreapIntervalSequence()
        for (v in 1..5) treap.append(v)
        treap.reverseRange(1, 3)
        assertEquals(listOf(1, 4, 3, 2, 5), treap.toList())
    }
}
