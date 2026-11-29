// 离线学习笔记与收藏节点 Markdown 导出器，生成可移植纯文本学习档案。
package ink.inkweave.codetree.core.common

data class NoteExportEntry(
    val topicId: String,
    val packId: String,
    val topicTitleZh: String,
    val markdownBody: String,
)

object StudyNoteMarkdownExporter {
    fun exportAll(entries: List<NoteExportEntry>, exportedDateIso: String): String {
        val sb = StringBuilder()
        sb.append("# 玄猫格致 · InkWeave 离线学习笔记\n\n")
        sb.append("- 导出日期：").append(exportedDateIso).append('\n')
        sb.append("- 笔记条数：").append(entries.size).append("\n\n")

        entries.sortedBy { it.topicId }.forEach { entry ->
            val safeTitle = entry.topicTitleZh.replace("\n", " ").trim()
            sb.append("## ").append(safeTitle).append(" (`").append(entry.topicId).append("`)\n")
            sb.append("- 所属知识包：`").append(entry.packId).append("`\n\n")
            sb.append(entry.markdownBody.trim()).append("\n\n")
        }
        return sb.toString()
    }
}
