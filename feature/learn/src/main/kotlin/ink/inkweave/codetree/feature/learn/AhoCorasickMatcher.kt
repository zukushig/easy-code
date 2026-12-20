package ink.inkweave.codetree.feature.learn

data class PatternMatch(
    val pattern: String,
    val endIndex: Int,
)

class AhoCorasickMatcher(patterns: List<String>) {
    private class Node {
        val next = HashMap<Char, Int>()
        var fail = 0
        val outputs = mutableListOf<String>()
    }

    private val nodes = mutableListOf(Node())

    init {
        for (pattern in patterns) {
            if (pattern.isEmpty()) continue
            var cur = 0
            for (ch in pattern) {
                cur = nodes[cur].next.getOrPut(ch) {
                    nodes.add(Node())
                    nodes.lastIndex
                }
            }
            nodes[cur].outputs.add(pattern)
        }
        buildFailureLinks()
    }

    private fun buildFailureLinks() {
        val queue = ArrayDeque<Int>()
        for (child in nodes[0].next.values) {
            nodes[child].fail = 0
            queue.addLast(child)
        }
        while (queue.isNotEmpty()) {
            val u = queue.removeFirst()
            for ((ch, v) in nodes[u].next) {
                var f = nodes[u].fail
                while (f != 0 && ch !in nodes[f].next) {
                    f = nodes[f].fail
                }
                val targetFail = nodes[f].next[ch] ?: 0
                nodes[v].fail = targetFail
                nodes[v].outputs.addAll(nodes[targetFail].outputs)
                queue.addLast(v)
            }
        }
    }

    fun findAll(text: String): List<PatternMatch> {
        val matches = mutableListOf<PatternMatch>()
        var cur = 0
        for (i in text.indices) {
            val ch = text[i]
            while (cur != 0 && ch !in nodes[cur].next) {
                cur = nodes[cur].fail
            }
            cur = nodes[cur].next[ch] ?: 0
            for (pat in nodes[cur].outputs) {
                matches.add(PatternMatch(pattern = pat, endIndex = i))
            }
        }
        return matches
    }
}
