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
import ink.inkweave.codetree.feature.terminal.IdeTestSuiteSummary
import ink.inkweave.codetree.feature.terminal.TerminalSessionState
import ink.inkweave.codetree.feature.terminal.TestCaseStatus

@Composable
fun IdeTerminalAndTestPanel(
    terminalState: TerminalSessionState,
    suiteSummary: IdeTestSuiteSummary,
    showTests: Boolean,
    onRunCommand: (String) -> Unit,
    onRunAllTests: () -> Unit,
    modifier: Modifier = Modifier
) {
    Surface(modifier = modifier.fillMaxWidth(), tonalElevation = 2.dp) {
        Column(modifier = Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                Text(
                    text = if (showTests) "Test Runner (${suiteSummary.passed}/${suiteSummary.total})" else "Integrated Terminal",
                    style = MaterialTheme.typography.labelLarge
                )
                if (showTests) {
                    Button(onClick = onRunAllTests) { Text("Run All") }
                } else {
                    Button(onClick = { onRunCommand("pytest") }) { Text("pytest") }
                }
            }
            if (showTests) {
                suiteSummary.cases.forEach { tc ->
                    val badge = if (tc.status == TestCaseStatus.PASSED) "[PASS]" else "[${tc.status.name}]"
                    Text("$badge ${tc.name} (${tc.durationMs}ms)", style = MaterialTheme.typography.bodySmall)
                }
            } else {
                terminalState.outputLines.takeLast(6).forEach { line ->
                    Text(
                        text = line.text,
                        color = if (line.isError) MaterialTheme.colorScheme.error else MaterialTheme.colorScheme.onSurface,
                        style = MaterialTheme.typography.bodySmall
                    )
                }
            }
        }
    }
}
