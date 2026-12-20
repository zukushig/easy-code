package ink.inkweave.codetree.feature.ui

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.Button
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import ink.inkweave.codetree.feature.terminal.IdeGitWorkspaceState

@Composable
fun IdeGitStagingPanel(
    gitState: IdeGitWorkspaceState,
    onToggleStage: (String) -> Unit,
    onCommit: (String) -> Unit,
    onToggleSplit: () -> Unit,
    modifier: Modifier = Modifier
) {
    Surface(modifier = modifier.fillMaxWidth(), tonalElevation = 2.dp) {
        Column(modifier = Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                Text("Source Control (${gitState.branch})", style = MaterialTheme.typography.labelLarge)
                OutlinedButton(onClick = onToggleSplit) { Text("Split View") }
            }
            gitState.changes.forEach { ch ->
                Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                    val mark = if (ch.staged) "[S]" else "[M]"
                    Text("$mark ${ch.path} (+${ch.addedLines}/-${ch.removedLines})", style = MaterialTheme.typography.bodySmall)
                    OutlinedButton(onClick = { onToggleStage(ch.path) }) {
                        Text(if (ch.staged) "Unstage" else "Stage")
                    }
                }
            }
            Button(
                onClick = { onCommit("feat: update workspace solution") },
                enabled = gitState.changes.any { it.staged }
            ) {
                Text("Commit Staged")
            }
        }
    }
}
