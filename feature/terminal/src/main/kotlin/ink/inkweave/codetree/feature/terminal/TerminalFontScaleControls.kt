package ink.inkweave.codetree.feature.terminal

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import ink.inkweave.codetree.core.designsystem.InkWeaveTokens

@Composable
fun TerminalFontScaleControls(
    fontSizeSp: Int,
    onChangeFontSize: (Int) -> Unit,
    modifier: Modifier = Modifier
) {
    val clamped = fontSizeSp.coerceIn(11, 20)
    Row(
        modifier = modifier.padding(horizontal = 8.dp),
        horizontalArrangement = Arrangement.spacedBy(4.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        TextButton(
            onClick = { onChangeFontSize((clamped - 1).coerceAtLeast(11)) },
            enabled = clamped > 11
        ) {
            Text("A-", fontSize = 12.sp)
        }
        Text(
            text = "${clamped}sp",
            color = InkWeaveTokens.ColorTextSecondary,
            fontSize = 12.sp
        )
        TextButton(
            onClick = { onChangeFontSize((clamped + 1).coerceAtMost(20)) },
            enabled = clamped < 20
        ) {
            Text("A+", fontSize = 12.sp)
        }
    }
}
