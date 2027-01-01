// 术语详情卡片 Compose 实现：展示中英词条、别名、释义、关联节点标签与示例入口。
package ink.inkweave.codetree.feature.ui

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.AssistChip
import androidx.compose.material3.Button
import androidx.compose.material3.Card
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import ink.inkweave.codetree.core.model.Term
import ink.inkweave.codetree.core.model.en
import ink.inkweave.codetree.core.model.zhCn

@Composable
fun TermDetailSheet(
    term: Term,
    onNavigateToTopic: (String) -> Unit,
    onDismiss: () -> Unit,
    modifier: Modifier = Modifier,
) {
    Card(
        modifier = modifier.fillMaxWidth().padding(16.dp),
        shape = RoundedCornerShape(20.dp),
    ) {
        Column(
            modifier = Modifier.padding(18.dp),
            verticalArrangement = Arrangement.spacedBy(10.dp),
        ) {
            Text("${term.displayName}（${term.aliases.firstOrNull()?.text ?: term.termType}）")
            Text(term.localizedDefinitions.zhCn)
            Text(term.localizedDefinitions.en)
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                term.topicIds.take(3).forEach { tid ->
                    AssistChip(
                        onClick = { onNavigateToTopic(tid) },
                        label = { Text(tid) },
                    )
                }
            }
            Button(onClick = onDismiss, modifier = Modifier.fillMaxWidth()) {
                Text("收起词条")
            }
        }
    }
}
