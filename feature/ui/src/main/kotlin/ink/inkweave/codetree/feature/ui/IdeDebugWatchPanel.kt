package ink.inkweave.codetree.feature.ui

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import ink.inkweave.codetree.feature.terminal.IdeDebugSession

@Composable
fun IdeDebugWatchPanel(
    session: IdeDebugSession,
    onStepOver: () -> Unit,
    onContinue: () -> Unit,
    modifier: Modifier = Modifier
) {
    Surface(modifier = modifier.fillMaxWidth(), tonalElevation = 2.dp) {
        Column(modifier = Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
            Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                Text(
                    text = session.pausedLine?.let { "已暂停于第 $it 行" } ?: "调试就绪 (断点: ${session.breakpoints.sorted()})",
                    style = MaterialTheme.typography.titleSmall
                )
                Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                    TextButton(onClick = onStepOver) { Text("单步 F10") }
                    TextButton(onClick = onContinue) { Text("继续 F5") }
                }
            }
            session.variables.forEach { v ->
                Text(text = "${v.name}: ${v.typeName} = ${v.value}", style = MaterialTheme.typography.bodySmall)
            }
        }
    }
}
