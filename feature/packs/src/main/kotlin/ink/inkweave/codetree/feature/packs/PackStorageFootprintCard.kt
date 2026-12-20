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
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import ink.inkweave.codetree.core.designsystem.InkWeaveTokens

data class PackStorageFootprintState(
    val packsBytes: Long,
    val cacheBytes: Long,
    val quotaBytes: Long
) {
    val usedBytes: Long get() = (packsBytes + cacheBytes).coerceAtLeast(0L)
    val usageFraction: Float
        get() = if (quotaBytes <= 0L) 0f else (usedBytes.toFloat() / quotaBytes.toFloat()).coerceIn(0f, 1f)
}

@Composable
fun PackStorageFootprintCard(
    state: PackStorageFootprintState,
    onClearCache: () -> Unit,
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
                Text(
                    text = "离线存储占用",
                    color = InkWeaveTokens.ColorTextPrimary,
                    fontSize = 15.sp,
                    fontWeight = FontWeight.SemiBold
                )
                Text(
                    text = "${PackTransferFormatter.formatBytes(state.usedBytes)} / ${PackTransferFormatter.formatBytes(state.quotaBytes)}",
                    color = InkWeaveTokens.ColorTextSecondary,
                    fontSize = 12.sp
                )
            }
            Spacer(modifier = Modifier.height(8.dp))
            LinearProgressIndicator(
                progress = { state.usageFraction },
                modifier = Modifier.fillMaxWidth(),
                color = InkWeaveTokens.ColorAccentPrimary
            )
            Spacer(modifier = Modifier.height(10.dp))
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Text(
                    text = "知识包 ${PackTransferFormatter.formatBytes(state.packsBytes)} · 临时缓存 ${PackTransferFormatter.formatBytes(state.cacheBytes)}",
                    color = InkWeaveTokens.ColorTextSecondary,
                    fontSize = 12.sp
                )
                if (state.cacheBytes > 0L) {
                    OutlinedButton(onClick = onClearCache) {
                        Text("清理缓存", fontSize = 12.sp)
                    }
                }
            }
        }
    }
}
