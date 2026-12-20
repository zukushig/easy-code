package ink.inkweave.codetree.feature.learn

object SosDpSubsetTransformer {
    fun sumOverSubsets(values: IntArray, bitCount: Int): IntArray {
        val expectedSize = 1 shl bitCount
        require(values.size == expectedSize) { "Expected array size $expectedSize, got ${values.size}" }
        val dp = values.copyOf()
        for (bit in 0 until bitCount) {
            for (mask in 0 until expectedSize) {
                if ((mask and (1 shl bit)) != 0) {
                    dp[mask] += dp[mask xor (1 shl bit)]
                }
            }
        }
        return dp
    }

    fun invertSubsets(subsetSums: IntArray, bitCount: Int): IntArray {
        val expectedSize = 1 shl bitCount
        require(subsetSums.size == expectedSize) { "Expected array size $expectedSize, got ${subsetSums.size}" }
        val orig = subsetSums.copyOf()
        for (bit in 0 until bitCount) {
            for (mask in 0 until expectedSize) {
                if ((mask and (1 shl bit)) != 0) {
                    orig[mask] -= orig[mask xor (1 shl bit)]
                }
            }
        }
        return orig
    }
}
