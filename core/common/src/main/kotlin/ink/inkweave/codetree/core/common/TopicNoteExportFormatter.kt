package ink.inkweave.codetree.core.common

data class ExportableTopicNote(
    val topicId: String,
    val topicTitle: String,
    val body: String,
    val updatedDateIso: String
)

object TopicNoteExportFormatter {
    fun formatMarkdown(notes: List<ExportableTopicNote>): String {
        if (notes.isEmpty()) return "# InkWeave 学习笔记\n\n暂无笔记。\n"
        val sb = StringBuilder("# InkWeave 学习笔记导出\n\n")
        notes.sortedBy { it.topicId }.forEach { note ->
            val extracted = TopicNoteTagExtractor.extract(note.body)
            sb.append("## ").append(note.topicTitle)
                .append(" (`").append(note.topicId).append("`)\n")
            sb.append("- 更新日期: ").append(note.updatedDateIso).append('\n')
            if (extracted.tags.isNotEmpty()) {
                sb.append("- 标签: ").append(extracted.tags.joinToString(", ") { "#$it" }).append('\n')
            }
            if (extracted.topicRefs.isNotEmpty()) {
                sb.append("- 关联节点: ").append(extracted.topicRefs.joinToString(", ")).append('\n')
            }
            sb.append('\n').append(note.body.trim()).append("\n\n")
        }
        return sb.toString()
    }
}
