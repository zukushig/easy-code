package ink.inkweave.codetree.feature.ai

object TokenHealingPrefixMasker {
    fun allowedTokenIds(vocab: List<String>, trailingFragment: String): List<Int> {
        if (trailingFragment.isEmpty()) return vocab.indices.toList()
        val ids = ArrayList<Int>()
        for (i in vocab.indices) {
            if (vocab[i].startsWith(trailingFragment)) {
                ids.add(i)
            }
        }
        return ids
    }
}
