package ink.inkweave.codetree.feature.terminal

enum class DiffLineKind { UNCHANGED, ADDED, REMOVED }

data class SplitDiffLine(
    val kind: DiffLineKind,
    val text: String
)

object IdeSplitDiffCalculator {
    fun compute(original: String, modified: String): List<SplitDiffLine> {
        val origLines = original.lines()
        val modLines = modified.lines()
        val result = ArrayList<SplitDiffLine>()
        val maxLen = maxOf(origLines.size, modLines.size)
        for (i in 0 until maxLen) {
            val o = origLines.getOrNull(i)
            val m = modLines.getOrNull(i)
            when {
                o == m && o != null -> result.add(SplitDiffLine(DiffLineKind.UNCHANGED, o))
                else -> {
                    if (o != null) result.add(SplitDiffLine(DiffLineKind.REMOVED, o))
                    if (m != null) result.add(SplitDiffLine(DiffLineKind.ADDED, m))
                }
            }
        }
        return result
    }
}
