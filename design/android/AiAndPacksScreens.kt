// AI 助手（显式上下文）与知识包实时更新页面 Compose 实现。
package ink.inkweave.codetree.feature.ui

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Button
import androidx.compose.material3.Card
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import ink.inkweave.codetree.core.model.Topic
import ink.inkweave.codetree.feature.ai.AiContextBuilder
import ink.inkweave.codetree.feature.ai.AiContextSelection

@Composable
fun AiAssistantScreen(
    selectedTopics: List<Topic>,
    onSendPrompt: (String, List<String>) -> Unit,
    modifier: Modifier = Modifier,
) {
    var prompt by remember { mutableStateOf("") }
    Column(modifier = modifier.fillMaxSize().padding(16.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
        Card(shape = RoundedCornerShape(16.dp), modifier = Modifier.fillMaxWidth()) {
            Text(
                text = "已勾选上下文：${selectedTopics.joinToString { it.id }.ifEmpty { "无（仅发送问题本身）" }}",
                modifier = Modifier.padding(14.dp),
            )
        }
        OutlinedTextField(
            value = prompt,
            onValueChange = { prompt = it },
            label = { Text("向 AI 提问（仅发送已勾选节点）") },
            modifier = Modifier.fillMaxWidth(),
        )
        Button(onClick = {
            val payload = AiContextBuilder.build(prompt, AiContextSelection(selectedTopics = selectedTopics))
            onSendPrompt(payload.userPrompt, payload.contextBlocks)
        }) { Text("发送") }
    }
}

@Composable
fun LiveSyncPackScreen(
    packId: String,
    currentVersion: String,
    statusMessage: String,
    onCheckUpdate: () -> Unit,
    modifier: Modifier = Modifier,
) {
    Column(modifier = modifier.fillMaxSize().padding(16.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
        Card(shape = RoundedCornerShape(24.dp), modifier = Modifier.fillMaxWidth()) {
            Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                Text(text = "$packId · 当前版本 $currentVersion")
                Text(text = statusMessage)
                Button(onClick = onCheckUpdate) { Text("检查 ETag 增量更新") }
            }
        }
    }
}
