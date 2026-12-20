package ink.inkweave.codetree.feature.ai

import kotlin.math.exp
import kotlin.math.sqrt

object MedusaTypicalAcceptFilter {
    fun acceptanceThreshold(
        entropy: Double,
        posteriorEpsilon: Double = 0.09,
        posteriorAlpha: Double = 0.3,
    ): Double {
        require(entropy >= 0.0) { "Entropy must be non-negative" }
        val entropyTerm = posteriorAlpha * exp(-entropy)
        return minOf(posteriorEpsilon, entropyTerm)
    }

    fun shouldAccept(
        targetProb: Double,
        entropy: Double,
        posteriorEpsilon: Double = 0.09,
        posteriorAlpha: Double = 0.3,
    ): Boolean {
        return targetProb >= acceptanceThreshold(entropy, posteriorEpsilon, posteriorAlpha)
    }

    fun expectedSpeedup(meanAcceptedLength: Double, verifyOverhead: Double = 1.15): Double {
        require(verifyOverhead > 0.0) { "Verify overhead must be positive" }
        return meanAcceptedLength / verifyOverhead
    }

    fun entropyFromProbs(probs: DoubleArray): Double {
        var h = 0.0
        for (p in probs) {
            if (p > 0.0) {
                h -= p * kotlin.math.ln(p)
            }
        }
        return sqrt(h * h)
    }
}
