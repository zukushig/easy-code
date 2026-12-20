package ink.inkweave.codetree.feature.learn

object ManacherPalindromeScanner {
    fun longestPalindrome(s: String): String {
        if (s.isEmpty()) return ""
        val sb = StringBuilder(s.length * 2 + 3).append('^')
        for (ch in s) {
            sb.append('#').append(ch)
        }
        sb.append("#$")
        val t = sb.toString()
        val p = IntArray(t.length)
        var center = 0
        var right = 0
        var bestCenter = 0
        var bestLen = 0
        for (i in 1 until t.length - 1) {
            if (i < right) {
                p[i] = minOf(right - i, p[2 * center - i])
            }
            while (t[i + 1 + p[i]] == t[i - 1 - p[i]]) {
                p[i]++
            }
            if (i + p[i] > right) {
                center = i
                right = i + p[i]
            }
            if (p[i] > bestLen) {
                bestLen = p[i]
                bestCenter = i
            }
        }
        val start = (bestCenter - bestLen) / 2
        return s.substring(start, start + bestLen)
    }
}
