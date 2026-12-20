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
fun TopicMasteryOverviewCard(
    mastered: Int,
    inProgress: Int,
    unstarted: Int,
    modifier: Modifier = Modifier
) {
    Surface(modifier = modifier.fillMaxWidth(), tonalElevation = 2.dp) {
        Column(
            modifier = Modifier.padding(14.dp),
            verticalArrangement = Arrangement.spacedBy(4.dp)
        ) {
            Text(text = "节点掌握概览", style = MaterialTheme.typography.titleSmall)
            Text(text = "已掌握 $mastered · 学习中 $inProgress · 未开始 $unstarted", style = MaterialTheme.typography.bodySmall)
        }
    }
}
