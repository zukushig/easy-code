package ink.inkweave.codetree.feature.packs

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import ink.inkweave.codetree.core.designsystem.InkWeaveTokens

sealed interface PackDownloadPhase {
    data object Queued : PackDownloadPhase
    data class Downloading(val bytesReceived: Long, val totalBytes: Long) : PackDownloadPhase
    data object VerifyingSha256 : PackDownloadPhase
    data object Installed : PackDownloadPhase
    data class Failed(val reason: String) : PackDownloadPhase
}

data class PackDownloadUiState(
    val packId: String,
    val title: String,
    val phase: PackDownloadPhase
)

object PackTransferFormatter {
    fun formatBytes(bytes: Long): String {
        val safe = bytes.coerceAtLeast(0L)
        return when {
            safe < 1024L -> "$safe B"
            safe < 1024L * 1024L -> "${safe / 1024L} KB"
            else -> String.format("%.1f MB", safe / (1024.0 * 1024.0))
        }
    }

    fun progressFraction(phase: PackDownloadPhase): Float = when (phase) {
        is PackDownloadPhase.Queued -> 0f
        is PackDownloadPhase.Downloading -> {
            if (phase.totalBytes <= 0L) 0f
            else (phase.bytesReceived.toFloat() / phase.totalBytes.toFloat()).coerceIn(0f, 1f)
        }
        is PackDownloadPhase.VerifyingSha256 -> 0.96f
        is PackDownloadPhase.Installed -> 1f
        is PackDownloadPhase.Failed -> 0f
    }
}

@Composable
fun PackDownloadProgressCard(
    state: PackDownloadUiState,
    onRetry: (String) -> Unit,
    onCancel: (String) -> Unit,
    modifier: Modifier = Modifier
) {
    Surface(
        modifier = modifier.fillMaxWidth(),
        shape = RoundedCornerShape(14.dp),
        color = InkWeaveTokens.ColorSurfaceCard,
        tonalElevation = 1.dp
    ) {
        Column(modifier = Modifier.padding(16.dp)) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Column(modifier = Modifier.weight(1f)) {
                    Text(
                        text = state.title,
                        color = InkWeaveTokens.ColorTextPrimary,
                        fontSize = 15.sp,
                        fontWeight = FontWeight.SemiBold
                    )
                    Text(
                        text = state.packId,
                        color = InkWeaveTokens.ColorTextSecondary,
                        fontSize = 12.sp
                    )
                }
                when (state.phase) {
                    is PackDownloadPhase.Failed -> TextButton(onClick = { onRetry(state.packId) }) {
                        Text("重试")
                    }
                    is PackDownloadPhase.Downloading, PackDownloadPhase.Queued -> {
                        TextButton(onClick = { onCancel(state.packId) }) {
                            Text("取消")
                        }
                    }
                    else -> Unit
                }
            }
            Spacer(modifier = Modifier.height(10.dp))
            val fraction = PackTransferFormatter.progressFraction(state.phase)
            LinearProgressIndicator(
                progress = { fraction },
                modifier = Modifier.fillMaxWidth(),
                color = when (state.phase) {
                    is PackDownloadPhase.Failed -> InkWeaveTokens.ColorSemanticError
                    is PackDownloadPhase.Installed -> InkWeaveTokens.ColorSemanticSuccess
                    else -> InkWeaveTokens.ColorAccentPrimary
                }
            )
            Spacer(modifier = Modifier.height(6.dp))
            val statusLabel = when (val phase = state.phase) {
                is PackDownloadPhase.Queued -> "等待下载队列…"
                is PackDownloadPhase.Downloading -> {
                    val rec = PackTransferFormatter.formatBytes(phase.bytesReceived)
                    val tot = PackTransferFormatter.formatBytes(phase.totalBytes)
                    "正在下载 $rec / $tot (${(fraction * 100).toInt()}%)"
                }
                is PackDownloadPhase.VerifyingSha256 -> "正在校验 SHA-256 完整性…"
                is PackDownloadPhase.Installed -> "已离线安装就绪"
                is PackDownloadPhase.Failed -> "失败：${phase.reason}"
            }
            Text(
                text = statusLabel,
                color = InkWeaveTokens.ColorTextSecondary,
                fontSize = 12.sp
            )
        }
    }
}
