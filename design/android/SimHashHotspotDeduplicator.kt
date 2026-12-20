package ink.inkweave.codetree.core.common

object SimHashHotspotDeduplicator {
    fun simHash64(text: String): Long {
        val tokens = text.lowercase()
            .split(Regex("[^a-z0-9]+"))
            .filter { it.length >= 2 }
        if (tokens.isEmpty()) return 0L
        val weights = IntArray(64)
        for (token in tokens) {
            val h = fnv1a64(token)
            for (bit in 0 until 64) {
                if (((h ushr bit) and 1L) == 1L) weights[bit] += 1 else weights[bit] -= 1
            }
        }
        var fp = 0L
        for (bit in 0 until 64) {
            if (weights[bit] > 0) fp = fp or (1L shl bit)
        }
        return fp
    }

    fun hammingDistance(a: Long, b: Long): Int = java.lang.Long.bitCount(a xor b)

    fun isNearDuplicate(textA: String, textB: String, maxHammingDistance: Int = 3): Boolean =
        hammingDistance(simHash64(textA), simHash64(textB)) <= maxHammingDistance

    private fun fnv1a64(token: String): Long {
        var hash = -0x340d631b7bdddcdbL
        for (ch in token) {
            hash = hash xor ch.code.toLong()
            hash *= 0x100000001b3L
        }
        return hash
    }
}
