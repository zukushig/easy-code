package ink.inkweave.codetree.feature.terminal

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import ink.inkweave.codetree.core.designsystem.InkWeaveTokens

data class SandboxHistoryEntryUi(
    val id: String,
    val codePreview: String,
    val exitCode: Int,
    val elapsedMs: Long
)

@Composable
fun CodeSandboxHistoryEntryCard(
    entry: SandboxHistoryEntryUi,
    onRerun: (String) -> Unit,
    modifier: Modifier = Modifier
) {
    val ok = entry.exitCode == 0
    Surface(
        modifier = modifier.fillMaxWidth(),
        shape = RoundedCornerShape(12.dp),
        color = InkWeaveTokens.ColorSurfaceCard,
        tonalElevation = 1.dp
    ) {
        Column(modifier = Modifier.padding(12.dp)) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Text(
                    text = if (ok) "EXIT 0 · ${entry.elapsedMs} ms" else "EXIT ${entry.exitCode} · ${entry.elapsedMs} ms",
                    color = if (ok) InkWeaveTokens.ColorSemanticSuccess else InkWeaveTokens.ColorSemanticError,
                    fontSize = 12.sp,
                    fontWeight = FontWeight.SemiBold
                )
                TextButton(onClick = { onRerun(entry.id) }) {
                    Text("重跑", fontSize = 12.sp)
                }
            }
            Spacer(modifier = Modifier.height(4.dp))
            Text(
                text = entry.codePreview,
                color = InkWeaveTokens.ColorTextPrimary,
                fontSize = 13.sp,
                fontFamily = FontFamily.Monospace
            )
        }
    }
}
