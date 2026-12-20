package ink.inkweave.codetree.feature.ui

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp

data class OfflineDiagnosticsSnapshot(
    val versionLabel: String,
    val bundledPackCount: Int,
    val ftsIndexReady: Boolean,
    val hardwareKeystoreBacked: Boolean
)

@Composable
fun AndroidOfflineDiagnosticsScreen(
    snapshot: OfflineDiagnosticsSnapshot,
    modifier: Modifier = Modifier
) {
    Surface(modifier = modifier.fillMaxWidth(), tonalElevation = 2.dp) {
        Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Text("离线工程与 APK 诊断", style = MaterialTheme.typography.titleMedium)
            Text("版本: ${snapshot.versionLabel}", style = MaterialTheme.typography.bodyMedium)
            Text("离线知识包: ${snapshot.bundledPackCount}", style = MaterialTheme.typography.bodyMedium)
            Text("FTS5 索引: ${if (snapshot.ftsIndexReady) "就绪" else "重建中"}", style = MaterialTheme.typography.bodySmall)
            Text("硬件 Keystore: ${if (snapshot.hardwareKeystoreBacked) "TEE/StrongBox" else "软件"}", style = MaterialTheme.typography.bodySmall)
        }
    }
}
