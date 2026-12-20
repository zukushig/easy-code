package ink.inkweave.codetree.feature.ui

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material3.Button
import androidx.compose.material3.Card
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import ink.inkweave.codetree.feature.packs.TechHotspotItem

@Composable
fun TechHotspotsScreen(
    items: List<TechHotspotItem>,
    syncModeLabel: String,
    onRefresh: () -> Unit,
    onOpenPack: (String) -> Unit,
    modifier: Modifier = Modifier,
) {
    Column(
        modifier = modifier.fillMaxSize().padding(16.dp),
        verticalArrangement = Arrangement.spacedBy(12.dp),
    ) {
        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.SpaceBetween,
        ) {
            Column {
                Text("科技热点 · Tech Radar", style = MaterialTheme.typography.titleLarge)
                Text("数据模式：$syncModeLabel", style = MaterialTheme.typography.bodySmall)
            }
            Button(onClick = onRefresh) {
                Text("立即刷新")
            }
        }
        LazyColumn(verticalArrangement = Arrangement.spacedBy(10.dp)) {
            items(items, key = { it.id }) { item ->
                Card(modifier = Modifier.fillMaxWidth()) {
                    Column(
                        modifier = Modifier.padding(14.dp),
                        verticalArrangement = Arrangement.spacedBy(6.dp),
                    ) {
                        Text(item.title, style = MaterialTheme.typography.titleMedium)
                        Text("${item.source} · ${item.publishedAt}", style = MaterialTheme.typography.labelSmall)
                        Text(item.summary, style = MaterialTheme.typography.bodyMedium)
                        if (item.matchedPackIds.isNotEmpty()) {
                            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                                item.matchedPackIds.take(2).forEach { packId ->
                                    OutlinedButton(onClick = { onOpenPack(packId) }) {
                                        Text(packId)
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
