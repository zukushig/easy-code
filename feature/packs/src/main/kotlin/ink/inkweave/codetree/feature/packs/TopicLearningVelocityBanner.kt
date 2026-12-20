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
fun TopicLearningVelocityBanner(
    weeklyTopicsCompleted: Int,
    remainingTopicsToGoal: Int,
    modifier: Modifier = Modifier
) {
    val safeWeekly = weeklyTopicsCompleted.coerceAtLeast(1)
    val weeksNeeded = (remainingTopicsToGoal.coerceAtLeast(0) + safeWeekly - 1) / safeWeekly
    Surface(modifier = modifier.fillMaxWidth(), tonalElevation = 2.dp) {
        Column(
            modifier = Modifier.padding(14.dp),
            verticalArrangement = Arrangement.spacedBy(4.dp)
        ) {
            Text(text = "本周已完成 $weeklyTopicsCompleted 个知识节点", style = MaterialTheme.typography.titleSmall)
            Text(text = "按当前节奏约 $weeksNeeded 周达成下一阶段目标", style = MaterialTheme.typography.bodySmall)
        }
    }
}
