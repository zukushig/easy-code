package ink.inkweave.codetree.feature.ai

import kotlin.math.exp

data class TokenCandidate(
    val tokenId: Int,
    val probability: Double,
)

object NucleusTopPSampler {
    fun filterTopP(
        logits: DoubleArray,
        temperature: Double = 1.0,
        topP: Double = 0.9,
    ): List<TokenCandidate> {
        require(logits.isNotEmpty() && temperature > 0.0 && topP > 0.0 && topP <= 1.0)
        val maxLogit = logits.max()
        val exps = DoubleArray(logits.size) { i -> exp((logits[i] - maxLogit) / temperature) }
        val sumExp = exps.sum()
        val sorted = logits.indices
            .map { i -> TokenCandidate(i, exps[i] / sumExp) }
            .sortedByDescending { it.probability }
        val kept = ArrayList<TokenCandidate>()
        var cumulative = 0.0
        for (cand in sorted) {
            kept.add(cand)
            cumulative += cand.probability
            if (cumulative >= topP) break
        }
        return kept
    }
}
