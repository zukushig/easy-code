package ink.inkweave.codetree.feature.learn

object KmpZPrefixMatcher {
    fun prefixFunction(s: String): IntArray {
        val n = s.length
        val pi = IntArray(n)
        for (i in 1 until n) {
            var j = pi[i - 1]
            while (j > 0 && s[i] != s[j]) {
                j = pi[j - 1]
            }
            if (s[i] == s[j]) j++
            pi[i] = j
        }
        return pi
    }

    fun zArray(s: String): IntArray {
        val n = s.length
        val z = IntArray(n)
        var l = 0
        var r = 0
        for (i in 1 until n) {
            if (i <= r) {
                z[i] = minOf(r - i + 1, z[i - l])
            }
            while (i + z[i] < n && s[z[i]] == s[i + z[i]]) {
                z[i]++
            }
            if (i + z[i] - 1 > r) {
                l = i
                r = i + z[i] - 1
            }
        }
        return z
    }
}
