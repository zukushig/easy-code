package ink.inkweave.codetree.feature.learn

import kotlin.math.sqrt

data class HnswNode(
    val id: String,
    val vector: FloatArray,
    val maxLayer: Int,
)

class HnswVectorIndexStub(
    private val maxNeighbors: Int = 16,
) {
    private val nodes = mutableListOf<HnswNode>()

    fun insert(id: String, vector: FloatArray, maxLayer: Int = 0) {
        nodes.add(HnswNode(id = id, vector = vector, maxLayer = maxLayer.coerceAtLeast(0)))
    }

    fun size(): Int = nodes.size

    fun searchTopK(query: FloatArray, efSearch: Int = 8, k: Int = 3): List<Pair<String, Double>> {
        val beamWidth = maxOf(efSearch, k).coerceAtLeast(1)
        return nodes
            .map { node -> node.id to cosineSimilarity(query, node.vector) }
            .sortedByDescending { it.second }
            .take(beamWidth)
            .take(k.coerceAtLeast(1))
    }

    private fun cosineSimilarity(a: FloatArray, b: FloatArray): Double {
        require(a.size == b.size) { "Dimension mismatch: ${a.size} vs ${b.size}" }
        var dot = 0.0
        var normA = 0.0
        var normB = 0.0
        for (i in a.indices) {
            dot += a[i] * b[i]
            normA += a[i] * a[i]
            normB += b[i] * b[i]
        }
        if (normA == 0.0 || normB == 0.0) return 0.0
        return dot / (sqrt(normA) * sqrt(normB))
    }
}
