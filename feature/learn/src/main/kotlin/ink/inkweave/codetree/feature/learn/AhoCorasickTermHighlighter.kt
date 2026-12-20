package ink.inkweave.codetree.feature.learn

data class TermHighlightSpan(
    val start: Int,
    val endExclusive: Int,
    val term: String,
)

class AhoCorasickTermHighlighter(patterns: List<String>) {
    private class Node {
        val next = HashMap<Char, Int>()
        var fail = 0
        val outputs = ArrayList<String>()
    }

    private val nodes = ArrayList<Node>().apply { add(Node()) }

    init {
        for (pattern in patterns.distinct().filter { it.isNotEmpty() }) {
            var cur = 0
            for (ch in pattern) {
                cur = nodes[cur].next.getOrPut(ch) {
                    nodes.add(Node())
                    nodes.lastIndex
                }
            }
            nodes[cur].outputs.add(pattern)
        }
        val queue = ArrayDeque<Int>()
        for ((_, child) in nodes[0].next) {
            queue.addLast(child)
        }
        while (queue.isNotEmpty()) {
            val u = queue.removeFirst()
            for ((ch, v) in nodes[u].next) {
                var f = nodes[u].fail
                while (f != 0 && !nodes[f].next.containsKey(ch)) {
                    f = nodes[f].fail
                }
                nodes[v].fail = nodes[f].next[ch] ?: 0
                nodes[v].outputs.addAll(nodes[nodes[v].fail].outputs)
                queue.addLast(v)
            }
        }
    }

    fun findSpans(text: String): List<TermHighlightSpan> {
        val spans = ArrayList<TermHighlightSpan>()
        var state = 0
        for (i in text.indices) {
            val ch = text[i]
            while (state != 0 && !nodes[state].next.containsKey(ch)) {
                state = nodes[state].fail
            }
            state = nodes[state].next[ch] ?: 0
            for (match in nodes[state].outputs) {
                spans.add(TermHighlightSpan(start = i - match.length + 1, endExclusive = i + 1, term = match))
            }
        }
        return spans
    }
}
