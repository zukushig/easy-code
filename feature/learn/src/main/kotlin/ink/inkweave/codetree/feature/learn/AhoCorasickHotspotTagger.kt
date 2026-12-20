package ink.inkweave.codetree.feature.learn

class AhoCorasickHotspotTagger {
    private class Node {
        val next = HashMap<Char, Node>()
        var fail: Node? = null
        val outputs = mutableListOf<Pair<String, String>>()
    }

    private val root = Node()
    private var compiled = false

    fun addPattern(keyword: String, packId: String) {
        val norm = keyword.trim().lowercase()
        if (norm.isEmpty()) return
        var cur = root
        for (ch in norm) {
            cur = cur.next.getOrPut(ch) { Node() }
        }
        cur.outputs.add(norm to packId)
        compiled = false
    }

    fun compile() {
        val queue = ArrayDeque<Node>()
        root.fail = root
        for (child in root.next.values) {
            child.fail = root
            queue.addLast(child)
        }
        while (queue.isNotEmpty()) {
            val cur = queue.removeFirst()
            for ((ch, nxt) in cur.next) {
                var f = cur.fail
                while (f != null && f != root && !f.next.containsKey(ch)) {
                    f = f.fail
                }
                nxt.fail = f?.next?.get(ch) ?: root
                nxt.fail?.let { nxt.outputs.addAll(it.outputs) }
                queue.addLast(nxt)
            }
        }
        compiled = true
    }

    fun matchPackIds(text: String): Set<String> {
        if (!compiled) compile()
        val lower = text.lowercase()
        val matched = linkedSetOf<String>()
        var cur: Node = root
        for (i in lower.indices) {
            val ch = lower[i]
            while (cur != root && !cur.next.containsKey(ch)) {
                cur = cur.fail ?: root
            }
            cur = cur.next[ch] ?: root
            for ((kw, packId) in cur.outputs) {
                val start = i - kw.length + 1
                val leftOk = start == 0 || !lower[start - 1].isLetterOrDigit()
                val rightOk = i + 1 == lower.length || !lower[i + 1].isLetterOrDigit()
                if (leftOk && rightOk) matched.add(packId)
            }
        }
        return matched
    }
}
