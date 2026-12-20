package ink.inkweave.codetree.feature.ai

data class TutorContextInput(
    val topicId: String,
    val topicTitle: String,
    val summary: String,
    val lastTerminalError: String?,
    val glossaryHints: List<String>
)

data class BuiltTutorContext(
    val promptText: String,
    val includedGlossaryCount: Int,
    val truncated: Boolean
)

object AiTutorContextBuilder {
    fun build(
        input: TutorContextInput,
        maxChars: Int = 1200
    ): BuiltTutorContext {
        val safeMax = maxChars.coerceAtLeast(120)
        val sb = StringBuilder()
        sb.append("[Topic] ").append(input.topicId).append(" - ").append(input.topicTitle).append('\n')
        sb.append("[Summary] ").append(input.summary.trim()).append('\n')

        val err = input.lastTerminalError?.trim().orEmpty()
        if (err.isNotEmpty()) {
            val clippedErr = if (err.length > 260) err.take(257) + "..." else err
            sb.append("[TerminalError] ").append(clippedErr).append('\n')
        }

        var glossaryCount = 0
        var truncated = false
        for (hint in input.glossaryHints) {
            val line = "- ${hint.trim()}\n"
            if (sb.length + line.length > safeMax) {
                truncated = true
                break
            }
            if (glossaryCount == 0) {
                if (sb.length + "[Glossary]\n".length + line.length > safeMax) {
                    truncated = true
                    break
                }
                sb.append("[Glossary]\n")
            }
            sb.append(line)
            glossaryCount += 1
        }

        val raw = sb.toString().trimEnd()
        val finalPrompt = if (raw.length > safeMax) {
            truncated = true
            raw.take(safeMax - 3) + "..."
        } else {
            raw
        }

        return BuiltTutorContext(
            promptText = finalPrompt,
            includedGlossaryCount = glossaryCount,
            truncated = truncated
        )
    }
}
