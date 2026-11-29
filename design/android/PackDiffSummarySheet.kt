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
fun PackDiffSummarySheet(
    packTitle: String,
    addedTopics: Int,
    updatedTopics: Int,
    deltaKb: Int,
    modifier: Modifier = Modifier
) {
    Surface(modifier = modifier.fillMaxWidth(), tonalElevation = 3.dp) {
        Column(
            modifier = Modifier.padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(6.dp)
        ) {
            Text(text = "$packTitle 增量更新摘要", style = MaterialTheme.typography.titleMedium)
            Text(text = "新增节点：$addedTopics · 更新节点：$updatedTopics · 增量体积：${deltaKb} KB")
        }
    }
}
