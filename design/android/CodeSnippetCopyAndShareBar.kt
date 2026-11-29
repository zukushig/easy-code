package ink.inkweave.codetree.feature.ui

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import ink.inkweave.codetree.core.designsystem.InkWeaveTokens

@Composable
fun CodeSnippetCopyAndShareBar(
    language: String,
    onCopy: () -> Unit,
    onRunInSandbox: () -> Unit,
    onShare: () -> Unit,
    modifier: Modifier = Modifier
) {
    Row(
        modifier = modifier
            .fillMaxWidth()
            .padding(horizontal = 12.dp, vertical = 4.dp),
        horizontalArrangement = Arrangement.SpaceBetween,
        verticalAlignment = Alignment.CenterVertically
    ) {
        Text(
            text = language.uppercase(),
            color = InkWeaveTokens.ColorTextSecondary,
            fontSize = 12.sp,
            fontWeight = FontWeight.SemiBold
        )
        Row(horizontalArrangement = Arrangement.spacedBy(4.dp)) {
            TextButton(onClick = onCopy) { Text("复制", fontSize = 12.sp) }
            TextButton(onClick = onRunInSandbox) { Text("沙盒运行", fontSize = 12.sp) }
            TextButton(onClick = onShare) { Text("分享", fontSize = 12.sp) }
        }
    }
}
