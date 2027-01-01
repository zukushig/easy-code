package ink.inkweave.codetree.feature.terminal

object IdeCodeFormatterEngine {
    fun formatPython(source: String): String {
        val lines = source.lines().map { it.trimEnd() }
        val normalized = mutableListOf<String>()
        var consecutiveBlank = 0
        for (line in lines) {
            if (line.isBlank()) {
                consecutiveBlank++
                if (consecutiveBlank <= 2) normalized.add("")
            } else {
                consecutiveBlank = 0
                normalized.add(line.replace("\t", "    "))
            }
        }
        return normalized.joinToString("\n").trimEnd() + "\n"
    }
}
