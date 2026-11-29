// 离线安全终端与代码片段高亮预览页面 Compose 实现。
package ink.inkweave.codetree.feature.ui

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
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
import ink.inkweave.codetree.feature.terminal.CodeSandboxHighlightEngine

@Composable
fun OfflineTerminalSandboxScreen(
    sampleCode: String,
    terminalOutput: String,
    onExecuteCommand: (String) -> Unit,
    modifier: Modifier = Modifier,
) {
    var commandInput by remember { mutableStateOf("help") }
    val numberedLines = remember(sampleCode) {
        CodeSandboxHighlightEngine.formatWithLineNumbers(sampleCode)
    }

    Column(
        modifier = modifier.fillMaxSize().padding(20.dp),
        verticalArrangement = Arrangement.spacedBy(12.dp),
    ) {
        Text("离线只读代码沙盒")

        Card(modifier = Modifier.fillMaxWidth(), shape = RoundedCornerShape(16.dp)) {
            Column(modifier = Modifier.padding(14.dp), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                numberedLines.forEach { (lineNo, spans) ->
                    val rendered = spans.joinToString("") { it.text }
                    Text("$lineNo | $rendered")
                }
            }
        }

        Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            OutlinedTextField(
                value = commandInput,
                onValueChange = { commandInput = it },
                placeholder = { Text("输入安全指令（help / ls / pwd / cat）") },
                singleLine = true,
                modifier = Modifier.weight(1f),
            )
            Button(onClick = { onExecuteCommand(commandInput) }) {
                Text("运行")
            }
        }

        Card(modifier = Modifier.fillMaxWidth(), shape = RoundedCornerShape(16.dp)) {
            Text(
                text = terminalOutput.ifBlank { "等待输入安全教学指令…" },
                modifier = Modifier.padding(14.dp),
            )
        }
    }
}
