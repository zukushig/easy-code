package ink.inkweave.codetree.core.common

class SuffixAutomatonMatcher(text: String) {
    private class State(var len: Int = 0, var link: Int = -1) {
        val next = HashMap<Char, Int>()
    }

    private val states = mutableListOf(State(len = 0, link = -1))
    private var last = 0

    init {
        for (ch in text) extend(ch)
    }

    private fun extend(ch: Char) {
        val cur = states.size
        states.add(State(len = states[last].len + 1))
        var p = last
        while (p != -1 && !states[p].next.containsKey(ch)) {
            states[p].next[ch] = cur
            p = states[p].link
        }
        if (p == -1) {
            states[cur].link = 0
        } else {
            val q = states[p].next.getValue(ch)
            if (states[p].len + 1 == states[q].len) {
                states[cur].link = q
            } else {
                val clone = states.size
                val cloneState = State(len = states[p].len + 1, link = states[q].link)
                cloneState.next.putAll(states[q].next)
                states.add(cloneState)
                while (p != -1 && states[p].next[ch] == q) {
                    states[p].next[ch] = clone
                    p = states[p].link
                }
                states[q].link = clone
                states[cur].link = clone
            }
        }
        last = cur
    }

    fun countDistinctSubstrings(): Long {
        var total = 0L
        for (i in 1 until states.size) {
            total += (states[i].len - states[states[i].link].len).toLong()
        }
        return total
    }

    fun containsSubstring(pattern: String): Boolean {
        var cur = 0
        for (ch in pattern) {
            cur = states[cur].next[ch] ?: return false
        }
        return true
    }
}
