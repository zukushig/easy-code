// 设置与双轨更新页面 Compose 实现：主题切换、减弱动效、ReleaseChannel 选择与进度备份导出。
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
import androidx.compose.material3.FilterChip
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Switch
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import ink.inkweave.codetree.feature.packs.ReleaseChannel

data class AppSettingsState(
    val darkTheme: Boolean = false,
    val reduceMotion: Boolean = false,
    val releaseChannel: ReleaseChannel = ReleaseChannel.STABLE,
    val lastBackupSummary: String? = null,
    val availableUpdateVersion: String? = null,
)

@Composable
fun SettingsAndUpdateScreen(
    state: AppSettingsState,
    onToggleDarkTheme: (Boolean) -> Unit,
    onToggleReduceMotion: (Boolean) -> Unit,
    onSelectChannel: (ReleaseChannel) -> Unit,
    onCheckUpdate: () -> Unit,
    onExportBackup: () -> Unit,
    onImportBackup: () -> Unit,
    modifier: Modifier = Modifier,
) {
    Column(
        modifier = modifier.fillMaxSize().padding(20.dp),
        verticalArrangement = Arrangement.spacedBy(14.dp),
    ) {
        Text("偏好设置与更新通道")

        Card(modifier = Modifier.fillMaxWidth(), shape = RoundedCornerShape(16.dp)) {
            Column(modifier = Modifier.padding(14.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                    Text("玄墨深色主题")
                    Switch(checked = state.darkTheme, onCheckedChange = onToggleDarkTheme)
                }
                Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                    Text("减弱知识云动效")
                    Switch(checked = state.reduceMotion, onCheckedChange = onToggleReduceMotion)
                }
            }
        }

        Card(modifier = Modifier.fillMaxWidth(), shape = RoundedCornerShape(16.dp)) {
            Column(modifier = Modifier.padding(14.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                Text("应用更新通道（Play / 直装双轨）")
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    ReleaseChannel.entries.forEach { channel ->
                        FilterChip(
                            selected = state.releaseChannel == channel,
                            onClick = { onSelectChannel(channel) },
                            label = { Text(channel.name) },
                        )
                    }
                }
                Button(onClick = onCheckUpdate) {
                    Text("检查更新")
                }
                state.availableUpdateVersion?.let {
                    Text("发现可用版本：$it")
                }
            }
        }

        Card(modifier = Modifier.fillMaxWidth(), shape = RoundedCornerShape(16.dp)) {
            Column(modifier = Modifier.padding(14.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                Text("学习进度本地备份（SAF JSON）")
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    Button(onClick = onExportBackup) {
                        Text("导出进度快照")
                    }
                    OutlinedButton(onClick = onImportBackup) {
                        Text("恢复快照")
                    }
                }
                state.lastBackupSummary?.let {
                    Text(it)
                }
            }
        }
    }
}
