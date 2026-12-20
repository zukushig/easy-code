package ink.inkweave.codetree.feature.learn

data class StudyExportRecord(
    val topicId: String,
    val title: String,
    val quizScore: Int,
    val minutesSpent: Int
)

object StudyProgressCsvExporter {
    private fun escapeCsv(value: String): String {
        return if ("," in value || """ in value || "
" in value) {
            """ + value.replace(""", """") + """
        } else {
            value
        }
    }

    fun toCsv(records: List<StudyExportRecord>): String {
        val header = "topic_id,title,quiz_score,minutes_spent"
        val rows = records.map { r ->
            "${escapeCsv(r.topicId)},${escapeCsv(r.title)},${r.quizScore},${r.minutesSpent}"
        }
        return (listOf(header) + rows).joinToString("
") + "
"
    }
}
