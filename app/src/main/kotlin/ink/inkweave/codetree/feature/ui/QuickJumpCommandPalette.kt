// 全局快捷命令面板（Quick Jump）Compose 组件，支持节点/词条/知识包直达跳转。
package ink.inkweave.codetree.feature.ui

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.defaultMinSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Card
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp

data class QuickJumpEntry(
    val id: String,
    val categoryZh: String,
    val titleZh: String,
    val deepLinkUri: String,
)

@Composable
fun QuickJumpCommandPalette(
    entries: List<QuickJumpEntry>,
    onSelectUri: (String) -> Unit,
    onDismiss: () -> Unit,
    modifier: Modifier = Modifier,
) {
    var query by remember { mutableStateOf("") }
    val filtered = remember(entries, query) {
        val q = query.trim().lowercase()
        if (q.isEmpty()) entries.take(12)
        else entries.filter {
            it.titleZh.lowercase().contains(q) ||
                it.id.lowercase().contains(q) ||
                it.categoryZh.lowercase().contains(q)
        }.take(12)
    }

    Card(modifier = modifier.fillMaxWidth().padding(16.dp), shape = RoundedCornerShape(20.dp)) {
        Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
            Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                Text("快速跳转面板")
                OutlinedButton(onClick = onDismiss) { Text("关闭") }
            }
            OutlinedTextField(
                value = query,
                onValueChange = { query = it },
                placeholder = { Text("输入节点、术语或知识包关键字…") },
                singleLine = true,
                modifier = Modifier.fillMaxWidth(),
            )
            LazyColumn(verticalArrangement = Arrangement.spacedBy(6.dp)) {
                items(filtered, key = { it.deepLinkUri }) { item ->
                    OutlinedButton(
                        onClick = { onSelectUri(item.deepLinkUri) },
                        modifier = Modifier.fillMaxWidth().defaultMinSize(minHeight = 48.dp),
                    ) {
                        Text("[${item.categoryZh}] ${item.titleZh}")
                    }
                }
            }
        }
    }
}
