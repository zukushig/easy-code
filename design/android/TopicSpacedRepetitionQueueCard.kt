package ink.inkweave.codetree.feature.packs

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp

@Composable
fun TopicSpacedRepetitionQueueCard(
    dueCount: Int,
    estimatedMinutes: Int,
    modifier: Modifier = Modifier
) {
    Surface(modifier = modifier.fillMaxWidth(), tonalElevation = 2.dp) {
        Column(
            modifier = Modifier.padding(14.dp),
            verticalArrangement = Arrangement.spacedBy(4.dp)
        ) {
            Text(text = "今日待复习：$dueCount 个节点", style = MaterialTheme.typography.titleSmall)
            Text(text = "预计耗时约 ${estimatedMinutes.coerceAtLeast(1)} 分钟", style = MaterialTheme.typography.bodySmall)
        }
    }
}
