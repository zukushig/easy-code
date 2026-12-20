package ink.inkweave.codetree.feature.learn

import kotlin.math.sqrt

data class QuantizedVectorEntry(
    val id: String,
    val quantized: ByteArray,
    val scale: Float,
)

data class ScoredMatch(
    val id: String,
    val score: Double,
)

object Int8EmbeddingCosineSearch {
    fun quantizeSymmetric(vector: FloatArray): Pair<ByteArray, Float> {
        var maxAbs = 0f
        for (v in vector) {
            val absVal = kotlin.math.abs(v)
            if (absVal > maxAbs) maxAbs = absVal
        }
        if (maxAbs == 0f) return ByteArray(vector.size) to 1f
        val scale = maxAbs / 127f
        val out = ByteArray(vector.size) { idx ->
            kotlin.math.round(vector[idx] / scale).toInt().coerceIn(-127, 127).toByte()
        }
        return out to scale
    }

    fun cosineSimilarity(a: ByteArray, b: ByteArray): Double {
        require(a.size == b.size) { "Vector dimensions must match: ${a.size} vs ${b.size}" }
        var dot = 0L
        var normA = 0L
        var normB = 0L
        for (i in a.indices) {
            val va = a[i].toLong()
            val vb = b[i].toLong()
            dot += va * vb
            normA += va * va
            normB += vb * vb
        }
        if (normA == 0L || normB == 0L) return 0.0
        return dot.toDouble() / (sqrt(normA.toDouble()) * sqrt(normB.toDouble()))
    }

    fun topK(query: ByteArray, corpus: List<QuantizedVectorEntry>, k: Int = 5): List<ScoredMatch> =
        corpus.map { ScoredMatch(it.id, cosineSimilarity(query, it.quantized)) }
            .sortedByDescending { it.score }
            .take(k.coerceAtLeast(1))
}
