// 学习热力图与各领域掌握进度页面 Compose 实现。
package ink.inkweave.codetree.feature.ui

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Card
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp

data class HeatmapDayCell(
    val epochDay: Long,
    val minutesStudied: Int,
)

data class DomainMasteryBar(
    val domain: String,
    val masteredCount: Int,
    val totalCount: Int,
)

@Composable
fun TopicMasteryHeatmapScreen(
    recentDays: List<HeatmapDayCell>,
    domainBars: List<DomainMasteryBar>,
    modifier: Modifier = Modifier,
) {
    val activeDays = recentDays.count { it.minutesStudied > 0 }
    val totalMinutes = recentDays.sumOf { it.minutesStudied }

    Column(
        modifier = modifier.fillMaxSize().padding(20.dp),
        verticalArrangement = Arrangement.spacedBy(14.dp),
    ) {
        Text("学习统计热力图（近 ${recentDays.size} 天活跃 $activeDays 天 · 共 $totalMinutes 分钟）")

        Card(modifier = Modifier.fillMaxWidth(), shape = RoundedCornerShape(16.dp)) {
            Row(
                modifier = Modifier.fillMaxWidth().padding(14.dp),
                horizontalArrangement = Arrangement.SpaceBetween,
            ) {
                recentDays.takeLast(7).forEach { cell ->
                    val mark = when {
                        cell.minutesStudied >= 30 -> "■"
                        cell.minutesStudied > 0 -> "▣"
                        else -> "□"
                    }
                    Text("$mark ${cell.minutesStudied}m")
                }
            }
        }

        Text("各领域掌握度")
        domainBars.forEach { bar ->
            val ratio = if (bar.totalCount <= 0) 0f else (bar.masteredCount.toFloat() / bar.totalCount).coerceIn(0f, 1f)
            Card(modifier = Modifier.fillMaxWidth(), shape = RoundedCornerShape(14.dp)) {
                Column(modifier = Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
                    Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                        Text(bar.domain)
                        Text("${bar.masteredCount} / ${bar.totalCount}")
                    }
                    LinearProgressIndicator(progress = { ratio }, modifier = Modifier.fillMaxWidth())
                }
            }
        }
    }
}
