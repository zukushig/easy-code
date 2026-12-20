package ink.inkweave.codetree.feature.ai

import kotlin.math.pow

data class BeamHypothesis(
    val tokenIds: List<Int>,
    val sumLogProb: Double,
    val finished: Boolean = false,
)

object BeamSearchHypothesisPruner {
    fun normalizedScore(sumLogProb: Double, length: Int, alpha: Double = 0.7): Double {
        require(length >= 0) { "Length must be non-negative" }
        val penalty = ((5.0 + length) / 6.0).pow(alpha)
        return sumLogProb / penalty
    }

    fun pruneTopK(
        candidates: List<BeamHypothesis>,
        beamWidth: Int,
        alpha: Double = 0.7,
    ): List<BeamHypothesis> {
        require(beamWidth > 0) { "Beam width must be positive" }
        return candidates
            .sortedByDescending { normalizedScore(it.sumLogProb, it.tokenIds.size, alpha) }
            .take(beamWidth)
    }
}
