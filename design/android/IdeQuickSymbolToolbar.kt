package ink.inkweave.codetree.feature.ui

import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.material3.FilledTonalButton
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp

@Composable
fun IdeQuickSymbolToolbar(
    onInsertSnippet: (String) -> Unit,
    onRunCode: () -> Unit,
    modifier: Modifier = Modifier
) {
    val symbols = listOf("    " to "Tab", "()" to "()", "[]" to "[]", "{}" to "{}", ":" to ":", "=" to "=", "->" to "->", "#" to "#")
    Row(
        modifier = modifier
            .fillMaxWidth()
            .horizontalScroll(rememberScrollState())
            .padding(horizontal = 8.dp, vertical = 4.dp),
        horizontalArrangement = Arrangement.spacedBy(6.dp)
    ) {
        FilledTonalButton(onClick = onRunCode) {
            Text("▶ 运行")
        }
        symbols.forEach { (snippet, label) ->
            OutlinedButton(onClick = { onInsertSnippet(snippet) }) {
                Text(label)
            }
        }
    }
}
