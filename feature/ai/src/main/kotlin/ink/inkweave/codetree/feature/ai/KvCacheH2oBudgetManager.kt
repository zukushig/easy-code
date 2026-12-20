package ink.inkweave.codetree.feature.ai

data class KvSlot(
    val tokenIndex: Int,
    var cumulativeScore: Double,
    val isSink: Boolean = false,
)

class KvCacheH2oBudgetManager(
    private val maxCapacity: Int,
    private val sinkCount: Int = 4,
    private val recentWindow: Int = 16,
    private val decayFactor: Double = 0.95,
) {
    private val slots = mutableListOf<KvSlot>()

    fun recordToken(tokenIndex: Int, attentionScore: Double) {
        for (slot in slots) {
            if (!slot.isSink) slot.cumulativeScore *= decayFactor
        }
        val isSink = tokenIndex < sinkCount
        slots.add(KvSlot(tokenIndex = tokenIndex, cumulativeScore = attentionScore, isSink = isSink))
        if (slots.size > maxCapacity) {
            evictLowestHeavyHitter(currentTokenIndex = tokenIndex)
        }
    }

    private fun evictLowestHeavyHitter(currentTokenIndex: Int) {
        val recentCutoff = currentTokenIndex - recentWindow
        val candidate = slots
            .filter { !it.isSink && it.tokenIndex <= recentCutoff }
            .minByOrNull { it.cumulativeScore }
            ?: slots.firstOrNull { !it.isSink }
        if (candidate != null) {
            slots.remove(candidate)
        }
    }

    fun activeTokenIndices(): List<Int> = slots.map { it.tokenIndex }
}
