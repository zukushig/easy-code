package ink.inkweave.codetree.feature.ai

object GrammarTokenMaskFilter {
    fun maskLogits(logits: DoubleArray, allowedTokenIds: Set<Int>): DoubleArray {
        require(logits.isNotEmpty()) { "Logits array must not be empty" }
        require(allowedTokenIds.isNotEmpty()) { "At least one valid token must remain" }
        return DoubleArray(logits.size) { id ->
            if (id in allowedTokenIds) logits[id] else Double.NEGATIVE_INFINITY
        }
    }

    fun selectDeterministicFastForward(allowedTokenIds: Set<Int>): Int? {
        return if (allowedTokenIds.size == 1) allowedTokenIds.first() else null
    }
}
