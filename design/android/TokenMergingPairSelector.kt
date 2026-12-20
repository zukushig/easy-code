package ink.inkweave.codetree.feature.ai

import kotlin.math.sqrt

data class TokenMergePair(
    val indexA: Int,
    val indexB: Int,
    val similarity: Double,
)

object TokenMergingPairSelector {
    fun cosineSimilarity(a: DoubleArray, b: DoubleArray): Double {
        require(a.size == b.size && a.isNotEmpty()) { "Vector dimensions must match and be non-empty" }
        var dot = 0.0
        var normA = 0.0
        var normB = 0.0
        for (i in a.indices) {
            dot += a[i] * b[i]
            normA += a[i] * a[i]
            normB += b[i] * b[i]
        }
        val denom = sqrt(normA) * sqrt(normB)
        return if (denom == 0.0) 0.0 else dot / denom
    }

    fun selectTopMergePairs(tokens: List<DoubleArray>, mergeCount: Int): List<TokenMergePair> {
        require(mergeCount >= 0) { "Merge count must be non-negative" }
        if (tokens.size < 2 || mergeCount == 0) return emptyList()
        val evenIndices = tokens.indices.filter { it % 2 == 0 }
        val oddIndices = tokens.indices.filter { it % 2 == 1 }
        val candidates = mutableListOf<TokenMergePair>()
        for (a in evenIndices) {
            var bestB = oddIndices.first()
            var bestSim = Double.NEGATIVE_INFINITY
            for (b in oddIndices) {
                val sim = cosineSimilarity(tokens[a], tokens[b])
                if (sim > bestSim) {
                    bestSim = sim
                    bestB = b
                }
            }
            candidates.add(TokenMergePair(indexA = a, indexB = bestB, similarity = bestSim))
        }
        return candidates.sortedByDescending { it.similarity }.take(mergeCount)
    }
}
