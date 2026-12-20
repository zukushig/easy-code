// 节点详情与双语语法页完整 Compose 实现，直接移入 feature:learn。
package ink.inkweave.codetree.feature.learn

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.defaultMinSize
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Button
import androidx.compose.material3.Card
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import ink.inkweave.codetree.core.model.SyntaxExample
import ink.inkweave.codetree.core.model.Topic

@Composable
fun TopicDetailScreen(
    topic: Topic,
    examples: List<SyntaxExample>,
    onRunInTerminal: (SyntaxExample) -> Unit,
    onAskAi: (Topic) -> Unit,
    modifier: Modifier = Modifier,
) {
    Column(
        modifier = modifier
            .fillMaxSize()
            .verticalScroll(rememberScrollState())
            .padding(16.dp),
        verticalArrangement = Arrangement.spacedBy(16.dp),
    ) {
        Text(
            text = topic.title["zh-CN"] ?: topic.title.values.firstOrNull().orEmpty(),
            style = MaterialTheme.typography.headlineMedium,
        )
        Text(
            text = topic.summary["zh-CN"] ?: topic.summary.values.firstOrNull().orEmpty(),
            style = MaterialTheme.typography.bodyLarge,
        )
        examples.forEach { example ->
            Card(shape = RoundedCornerShape(24.dp), modifier = Modifier.fillMaxWidth()) {
                Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    Text(
                        text = example.title["zh-CN"] ?: example.id,
                        style = MaterialTheme.typography.titleMedium,
                    )
                    Surface(color = MaterialTheme.colorScheme.surfaceVariant, shape = RoundedCornerShape(16.dp)) {
                        Text(text = example.code, modifier = Modifier.padding(12.dp))
                    }
                    Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                        Button(
                            onClick = { onRunInTerminal(example) },
                            modifier = Modifier.defaultMinSize(minHeight = 48.dp),
                        ) { Text("在终端运行") }
                        OutlinedButton(
                            onClick = { onAskAi(topic) },
                            modifier = Modifier.defaultMinSize(minHeight = 48.dp),
                        ) { Text("向 AI 提问") }
                    }
                }
            }
        }
    }
}
