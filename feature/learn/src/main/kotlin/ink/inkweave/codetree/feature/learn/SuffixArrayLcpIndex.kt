package ink.inkweave.codetree.feature.learn

class SuffixArrayLcpIndex(val text: String) {
    val suffixArray: IntArray = IntArray(text.length) { it }
        .sortedWith { a, b -> text.substring(a).compareTo(text.substring(b)) }
        .toIntArray()

    val lcpArray: IntArray = IntArray(text.length).also { lcp ->
        val n = text.length
        if (n == 0) return@also
        val rank = IntArray(n)
        for (i in suffixArray.indices) {
            rank[suffixArray[i]] = i
        }
        var k = 0
        for (i in 0 until n) {
            val r = rank[i]
            if (r == 0) {
                k = 0
                continue
            }
            val prev = suffixArray[r - 1]
            while (i + k < n && prev + k < n && text[i + k] == text[prev + k]) {
                k++
            }
            lcp[r] = k
            if (k > 0) k--
        }
    }

    fun countDistinctSubstrings(): Long {
        val n = text.length.toLong()
        val total = n * (n + 1L) / 2L
        var dup = 0L
        for (v in lcpArray) dup += v
        return total - dup
    }
}
