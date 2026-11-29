package ink.inkweave.codetree.feature.ai

data class ParsedAiCitations(
    val topicIds: List<String>,
    val termIds: List<String>
)

object AiResponseCitationParser {
    private val topicRegex = Regex("""\[\[([A-Za-z0-9._\-]+)]]""")
    private val termRegex = Regex("""\[term:([A-Za-z0-9._\-]+)]""")

    fun parse(replyText: String): ParsedAiCitations {
        if (replyText.isBlank()) {
            return ParsedAiCitations(emptyList(), emptyList())
        }
        val topics = topicRegex.findAll(replyText)
            .map { it.groupValues[1] }
            .distinct()
            .toList()
        val terms = termRegex.findAll(replyText)
            .map { it.groupValues[1] }
            .distinct()
            .toList()
        return ParsedAiCitations(topicIds = topics, termIds = terms)
    }
}
