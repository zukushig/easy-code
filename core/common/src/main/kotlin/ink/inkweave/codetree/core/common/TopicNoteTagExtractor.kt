package ink.inkweave.codetree.core.common

data class ExtractedNoteLinks(
    val tags: List<String>,
    val topicRefs: List<String>
)

object TopicNoteTagExtractor {
    private val hashtagRegex = Regex("""(?:^|\s)#([A-Za-z0-9_\-\u4e00-\u9fa5]+)""")
    private val wikiLinkRegex = Regex("""\[\[([A-Za-z0-9._\-]+)]]""")

    fun extract(noteText: String): ExtractedNoteLinks {
        if (noteText.isBlank()) {
            return ExtractedNoteLinks(tags = emptyList(), topicRefs = emptyList())
        }
        val tags = hashtagRegex.findAll(noteText)
            .map { it.groupValues[1].trim().lowercase() }
            .filter { it.isNotEmpty() }
            .distinct()
            .toList()
        val refs = wikiLinkRegex.findAll(noteText)
            .map { it.groupValues[1].trim() }
            .filter { it.isNotEmpty() }
            .distinct()
            .toList()
        return ExtractedNoteLinks(tags = tags, topicRefs = refs)
    }
}
