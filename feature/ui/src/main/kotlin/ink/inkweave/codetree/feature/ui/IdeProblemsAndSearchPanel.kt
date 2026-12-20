package ink.inkweave.codetree.feature.ui

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.Button
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import ink.inkweave.codetree.feature.terminal.GlobalSearchMatch
import ink.inkweave.codetree.feature.terminal.IdeDiagnosticItem

@Composable
fun IdeProblemsAndSearchPanel(
    diagnostics: List<IdeDiagnosticItem>,
    searchMatches: List<GlobalSearchMatch>,
    showProblems: Boolean,
    onQuickFixAll: () -> Unit,
    modifier: Modifier = Modifier
) {
    Surface(modifier = modifier.fillMaxWidth(), tonalElevation = 2.dp) {
        Column(modifier = Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                Text(
                    text = if (showProblems) "Problems (${diagnostics.size})" else "Global Search (${searchMatches.size})",
                    style = MaterialTheme.typography.labelLarge
                )
                if (showProblems && diagnostics.any { it.fixable }) {
                    Button(onClick = onQuickFixAll) { Text("Quick Fix All") }
                }
            }
            if (showProblems) {
                diagnostics.take(6).forEach { d ->
                    Text("[${d.severity.name}] ${d.file}:${d.line} ${d.code} - ${d.message}", style = MaterialTheme.typography.bodySmall)
                }
            } else {
                searchMatches.take(6).forEach { m ->
                    Text("${m.file}:${m.line}  ${m.preview}", style = MaterialTheme.typography.bodySmall)
                }
            }
        }
    }
}
