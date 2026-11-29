package ink.inkweave.codetree.core.common

data class StudyNoteEntry(
    val noteId: String,
    val topicId: String,
    val body: String,
    val tags: Set<String>
)

object TopicStudyNoteSearchEngine {
    fun search(
        notes: List<StudyNoteEntry>,
        query: String,
        requiredTag: String? = null
    ): List<StudyNoteEntry> {
        val needle = query.trim().lowercase()
        val tagFilter = requiredTag?.trim()?.lowercase()?.takeIf { it.isNotEmpty() }
        return notes.filter { note ->
            val tagOk = tagFilter == null || note.tags.any { it.lowercase() == tagFilter }
            val textOk = needle.isEmpty() ||
                note.body.lowercase().contains(needle) ||
                note.topicId.lowercase().contains(needle)
            tagOk && textOk
        }
    }
}
