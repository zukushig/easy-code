// 安全终端与中英词典双页面 Compose 完整实现，分别移入 feature:terminal 与 feature:dict。
package ink.inkweave.codetree.feature.ui

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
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
import ink.inkweave.codetree.core.model.Term
import ink.inkweave.codetree.feature.dict.DictionarySearchEngine
import ink.inkweave.codetree.feature.terminal.SafeTerminalEngine
import ink.inkweave.codetree.feature.terminal.TerminalResult

@Composable
fun SafeTerminalScreen(
    engine: SafeTerminalEngine,
    modifier: Modifier = Modifier,
) {
    var command by remember { mutableStateOf("help") }
    var output by remember { mutableStateOf("沙箱就绪：允许 help / ls / cat / run / clear") }

    Column(modifier = modifier.fillMaxSize().padding(16.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
        OutlinedTextField(
            value = command,
            onValueChange = { command = it },
            label = { Text("输入白名单命令") },
            modifier = Modifier.fillMaxWidth(),
        )
        Button(onClick = {
            output = when (val res = engine.execute(command)) {
                is TerminalResult.Output -> res.stdout.ifEmpty { "(已清屏)" }
                is TerminalResult.Rejected -> "✕ ${res.reason}"
            }
        }) { Text("运行沙箱命令") }
        Card(shape = RoundedCornerShape(16.dp), modifier = Modifier.fillMaxWidth()) {
            Text(text = output, modifier = Modifier.padding(16.dp))
        }
    }
}

@Composable
fun DictionaryScreen(
    terms: List<Term>,
    onNavigateTopic: (String) -> Unit,
    modifier: Modifier = Modifier,
) {
    var query by remember { mutableStateOf("") }
    val hits = remember(query, terms) { DictionarySearchEngine.search(query, terms) }

    Column(modifier = modifier.fillMaxSize().padding(16.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
        OutlinedTextField(
            value = query,
            onValueChange = { query = it },
            label = { Text("搜索中英术语或别名") },
            modifier = Modifier.fillMaxWidth(),
        )
        LazyColumn(verticalArrangement = Arrangement.spacedBy(10.dp)) {
            items(hits, key = { it.term.id }) { hit ->
                Card(
                    onClick = { hit.term.topicIds.firstOrNull()?.let(onNavigateTopic) },
                    shape = RoundedCornerShape(20.dp),
                    modifier = Modifier.fillMaxWidth(),
                ) {
                    Column(modifier = Modifier.padding(16.dp)) {
                        Text(text = hit.term.displayName)
                        Text(text = hit.term.localizedDefinitions["zh-CN"].orEmpty())
                    }
                }
            }
        }
    }
}
