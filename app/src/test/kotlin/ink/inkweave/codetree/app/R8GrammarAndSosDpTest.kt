package ink.inkweave.codetree.app

import ink.inkweave.codetree.core.common.R8MappingPolicyValidator
import ink.inkweave.codetree.feature.ai.GrammarTokenMaskFilter
import ink.inkweave.codetree.feature.learn.SosDpSubsetTransformer
import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class R8GrammarAndSosDpTest {
    @Test
    fun `r8 policy validator blocks broad keep rules`() {
        val ok = R8MappingPolicyValidator.validate(
            rules = listOf("-keepclassmembers class ink.inkweave.codetree.** { *; }"),
            enableR8FullMode = true,
            archiveMappingTxt = true,
        )
        assertTrue(ok.passed)

        val bad = R8MappingPolicyValidator.validate(
            rules = listOf("-keep class ** { *; }"),
            enableR8FullMode = true,
            archiveMappingTxt = true,
        )
        assertFalse(bad.passed)
    }

    @Test
    fun `grammar token mask filter masks disallowed logits and detects fast-forward`() {
        val masked = GrammarTokenMaskFilter.maskLogits(doubleArrayOf(1.2, 3.4, 0.5), setOf(0, 2))
        assertEquals(1.2, masked[0], 1e-9)
        assertEquals(Double.NEGATIVE_INFINITY, masked[1], 0.0)
        assertEquals(0.5, masked[2], 1e-9)

        assertNull(GrammarTokenMaskFilter.selectDeterministicFastForward(setOf(0, 2)))
        assertEquals(2, GrammarTokenMaskFilter.selectDeterministicFastForward(setOf(2)))
    }

    @Test
    fun `sos dp and subset mobius inversion are exact inverses`() {
        val input = intArrayOf(1, 2, 3, 4)
        val sos = SosDpSubsetTransformer.sumOverSubsets(input, bitCount = 2)
        assertArrayEquals(intArrayOf(1, 3, 4, 10), sos)

        val restored = SosDpSubsetTransformer.invertSubsets(sos, bitCount = 2)
        assertArrayEquals(input, restored)
    }
}
