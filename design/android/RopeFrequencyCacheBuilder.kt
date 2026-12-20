package ink.inkweave.codetree.feature.ai

import kotlin.math.cos
import kotlin.math.pow
import kotlin.math.sin

data class RopeFreqEntry(
    val position: Int,
    val pairIndex: Int,
    val cosVal: Double,
    val sinVal: Double,
)

object RopeFrequencyCacheBuilder {
    fun buildTable(
        headDim: Int,
        maxSeqLen: Int,
        thetaBase: Double = 10000.0,
        scaleFactor: Double = 1.0,
    ): List<RopeFreqEntry> {
        require(headDim > 0 && headDim % 2 == 0) { "headDim must be positive and even" }
        require(maxSeqLen > 0) { "maxSeqLen must be positive" }
        require(scaleFactor > 0.0) { "scaleFactor must be positive" }
        val halfDim = headDim / 2
        val invFreqs = DoubleArray(halfDim) { i ->
            1.0 / thetaBase.pow((2.0 * i) / headDim)
        }
        val entries = ArrayList<RopeFreqEntry>(maxSeqLen * halfDim)
        for (pos in 0 until maxSeqLen) {
            val scaledPos = pos.toDouble() / scaleFactor
            for (pairIdx in 0 until halfDim) {
                val angle = scaledPos * invFreqs[pairIdx]
                entries.add(
                    RopeFreqEntry(
                        position = pos,
                        pairIndex = pairIdx,
                        cosVal = cos(angle),
                        sinVal = sin(angle),
                    )
                )
            }
        }
        return entries
    }
}
