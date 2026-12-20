package ink.inkweave.codetree.feature.learn

class KmpStreamingMatcher(private val pattern: String) {
    private val pi: IntArray = buildPrefixFunction(pattern)
    private var state: Int = 0

    fun reset() {
        state = 0
    }

    fun feed(ch: Char): Boolean {
        if (pattern.isEmpty()) return false
        while (state > 0 && ch != pattern[state]) {
            state = pi[state - 1]
        }
        if (ch == pattern[state]) {
            state += 1
        }
        if (state == pattern.length) {
            state = pi[state - 1]
            return true
        }
        return false
    }

    fun findAll(text: String): List<Int> {
        reset()
        val hits = mutableListOf<Int>()
        for (i in text.indices) {
            if (feed(text[i])) {
                hits.add(i - pattern.length + 1)
            }
        }
        return hits
    }

    companion object {
        fun buildPrefixFunction(s: String): IntArray {
            val table = IntArray(s.length)
            for (i in 1 until s.length) {
                var j = table[i - 1]
                while (j > 0 && s[i] != s[j]) {
                    j = table[j - 1]
                }
                if (s[i] == s[j]) {
                    j += 1
                }
                table[i] = j
            }
            return table
        }
    }
}
