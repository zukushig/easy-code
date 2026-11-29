package ink.inkweave.codetree.feature.terminal

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import ink.inkweave.codetree.core.designsystem.InkWeaveTokens

@Composable
fun OfflineTerminalClearConfirmBar(
    visible: Boolean,
    onConfirmReset: () -> Unit,
    onDismiss: () -> Unit,
    modifier: Modifier = Modifier
) {
    if (!visible) return
    Surface(
        modifier = modifier.fillMaxWidth(),
        shape = RoundedCornerShape(10.dp),
        color = InkWeaveTokens.ColorSurfaceCard,
        tonalElevation = 2.dp
    ) {
        Row(
            modifier = Modifier.padding(horizontal = 12.dp, vertical = 6.dp),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically
        ) {
            Text(
                text = "确认清空终端输出并重置沙盒？",
                color = InkWeaveTokens.ColorTextPrimary,
                fontSize = 13.sp,
                modifier = Modifier.weight(1f)
            )
            TextButton(onClick = onDismiss) { Text("取消", fontSize = 12.sp) }
            TextButton(onClick = onConfirmReset) {
                Text("确认", color = InkWeaveTokens.ColorSemanticError, fontSize = 12.sp)
            }
        }
    }
}
