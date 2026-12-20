package ink.inkweave.codetree.feature.ui

import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.size
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import ink.inkweave.codetree.core.designsystem.InkWeaveTokens

@Composable
fun TopicMasteryProgressRing(
    masteredCount: Int,
    totalCount: Int,
    modifier: Modifier = Modifier
) {
    val safeTotal = totalCount.coerceAtLeast(0)
    val safeMastered = masteredCount.coerceIn(0, safeTotal)
    val fraction = if (safeTotal == 0) 0f else safeMastered.toFloat() / safeTotal.toFloat()
    val pct = (fraction * 100f).toInt()

    Box(
        modifier = modifier.size(72.dp),
        contentAlignment = Alignment.Center
    ) {
        CircularProgressIndicator(
            progress = { fraction },
            modifier = Modifier.size(72.dp),
            color = InkWeaveTokens.ColorAccentPrimary,
            strokeWidth = 6.dp
        )
        Column(horizontalAlignment = Alignment.CenterHorizontally) {
            Text(
                text = "$pct%",
                color = InkWeaveTokens.ColorTextPrimary,
                fontSize = 14.sp,
                fontWeight = FontWeight.Bold
            )
            Text(
                text = "$safeMastered/$safeTotal",
                color = InkWeaveTokens.ColorTextSecondary,
                fontSize = 10.sp
            )
        }
    }
}
