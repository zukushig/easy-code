// 知识包管理页面 Compose 实现：下载、断点续传、SHA-256 校验徽章与 .ctpack SAF 导入。
package ink.inkweave.codetree.feature.ui

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Button
import androidx.compose.material3.Card
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp

enum class PackDownloadStatus {
    INSTALLED,
    AVAILABLE,
    DOWNLOADING,
    PAUSED,
    VERIFIED,
    FAILED,
}

data class PackManagerItem(
    val packId: String,
    val titleZh: String,
    val version: String,
    val sizeBytes: Long,
    val sha256Short: String,
    val status: PackDownloadStatus,
    val progressFraction: Float = 0f,
)

@Composable
fun PackManagerScreen(
    packs: List<PackManagerItem>,
    onDownloadOrResume: (String) -> Unit,
    onPause: (String) -> Unit,
    onImportCtpack: () -> Unit,
    onVerifySha256: (String) -> Unit,
    modifier: Modifier = Modifier,
) {
    Column(
        modifier = modifier.fillMaxSize().padding(20.dp),
        verticalArrangement = Arrangement.spacedBy(12.dp),
    ) {
        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.SpaceBetween,
        ) {
            Text("知识包中心（${packs.size}）")
            OutlinedButton(onClick = onImportCtpack) {
                Text("导入 .ctpack")
            }
        }

        LazyColumn(verticalArrangement = Arrangement.spacedBy(10.dp)) {
            items(packs, key = { it.packId }) { item ->
                Card(
                    modifier = Modifier.fillMaxWidth(),
                    shape = RoundedCornerShape(16.dp),
                ) {
                    Column(
                        modifier = Modifier.padding(14.dp),
                        verticalArrangement = Arrangement.spacedBy(8.dp),
                    ) {
                        Row(
                            modifier = Modifier.fillMaxWidth(),
                            horizontalArrangement = Arrangement.SpaceBetween,
                        ) {
                            Text("${item.titleZh} · v${item.version}")
                            Text("SHA256:${item.sha256Short}")
                        }
                        Text("包标识：${item.packId} · 体积：${(item.sizeBytes / 1024L).coerceAtLeast(1L)} KB · 状态：${item.status.name}")
                        if (item.status == PackDownloadStatus.DOWNLOADING || item.status == PackDownloadStatus.PAUSED) {
                            LinearProgressIndicator(
                                progress = { item.progressFraction.coerceIn(0f, 1f) },
                                modifier = Modifier.fillMaxWidth(),
                            )
                        }
                        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                            when (item.status) {
                                PackDownloadStatus.AVAILABLE, PackDownloadStatus.PAUSED, PackDownloadStatus.FAILED -> {
                                    Button(onClick = { onDownloadOrResume(item.packId) }) {
                                        Text(if (item.status == PackDownloadStatus.PAUSED) "继续下载" else "下载安装")
                                    }
                                }
                                PackDownloadStatus.DOWNLOADING -> {
                                    OutlinedButton(onClick = { onPause(item.packId) }) {
                                        Text("暂停")
                                    }
                                }
                                PackDownloadStatus.INSTALLED, PackDownloadStatus.VERIFIED -> {
                                    OutlinedButton(onClick = { onVerifySha256(item.packId) }) {
                                        Text(if (item.status == PackDownloadStatus.VERIFIED) "已验签" else "校验完整性")
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
