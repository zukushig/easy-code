package ink.inkweave.codetree.feature.learn

data class HeatmapDayCell(
    val dateIso: String,
    val count: Int,
    val level: Int
)

object StudyActivityHeatmapAggregator {
    fun intensityLevel(count: Int): Int {
        return when {
            count <= 0 -> 0
            count == 1 -> 1
            count <= 3 -> 2
            count <= 5 -> 3
            else -> 4
        }
    }

    fun buildCells(dailyCounts: Map<String, Int>): List<HeatmapDayCell> {
        return dailyCounts.entries.sortedBy { it.key }.map { (date, cnt) ->
            HeatmapDayCell(date, cnt, intensityLevel(cnt))
        }
    }
}
