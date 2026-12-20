package ink.inkweave.codetree.app

import ink.inkweave.codetree.core.common.AabSplitDeliveryPolicy
import ink.inkweave.codetree.feature.ai.TokenMergingPairSelector
import ink.inkweave.codetree.feature.learn.ZAlgorithmPatternMatcher
import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class AabTomeAndZAlgoTest {
    @Test
    fun `aab split delivery policy validates budget and split flags`() {
        val ok = AabSplitDeliveryPolicy.evaluate(baseDownloadMb = 18.5, universalApkMb = 62.0)
        assertTrue(ok.withinBudget)
        assertTrue(ok.estimatedSavingRatio > 0.65)

        val over = AabSplitDeliveryPolicy.evaluate(baseDownloadMb = 30.0, universalApkMb = 62.0)
        assertFalse(over.withinBudget)
    }

    @Test
    fun `token merging selector picks highest similarity bipartite pair`() {
        val tokens = listOf(
            doubleArrayOf(1.0, 0.0),
            doubleArrayOf(0.99, 0.14),
            doubleArrayOf(0.0, 1.0),
            doubleArrayOf(-1.0, 0.0),
        )
        val pairs = TokenMergingPairSelector.selectTopMergePairs(tokens, mergeCount = 1)
        assertEquals(1, pairs.size)
        assertEquals(0, pairs[0].indexA)
        assertEquals(1, pairs[0].indexB)
        assertTrue(pairs[0].similarity > 0.98)
    }

    @Test
    fun `z algorithm finds exact z-array and all pattern matches`() {
        assertArrayEquals(intArrayOf(0, 1, 0, 0, 3, 1, 0, 0), ZAlgorithmPatternMatcher.computeZArray("aabcaabx"))
        assertEquals(listOf(1, 3, 6), ZAlgorithmPatternMatcher.findAllOccurrences("xababyab", "ab"))
    }
}
