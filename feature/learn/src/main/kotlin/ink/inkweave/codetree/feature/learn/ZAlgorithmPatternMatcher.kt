package ink.inkweave.codetree.feature.learn

object ZAlgorithmPatternMatcher {
    fun computeZArray(input: String): IntArray {
        val n = input.length
        if (n == 0) return IntArray(0)
        val z = IntArray(n)
        var left = 0
        var right = 0
        for (i in 1 until n) {
            if (i <= right) {
                z[i] = minOf(right - i + 1, z[i - left])
            }
            while (i + z[i] < n && input[z[i]] == input[i + z[i]]) {
                z[i] += 1
            }
            if (i + z[i] - 1 > right) {
                left = i
                right = i + z[i] - 1
            }
        }
        return z
    }

    fun findAllOccurrences(text: String, pattern: String, sentinel: Char = '$'): List<Int> {
        if (pattern.isEmpty() || text.length < pattern.length) return emptyList()
        val combined = "$pattern$sentinel$text"
        val z = computeZArray(combined)
        val matches = mutableListOf<Int>()
        val offset = pattern.length + 1
        for (i in offset until combined.length) {
            if (z[i] == pattern.length) {
                matches.add(i - offset)
            }
        }
        return matches
    }
}
