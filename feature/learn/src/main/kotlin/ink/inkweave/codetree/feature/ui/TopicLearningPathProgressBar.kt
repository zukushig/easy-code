package ink.inkweave.codetree.feature.ui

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
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import ink.inkweave.codetree.core.designsystem.InkWeaveTokens

data class LearningPathProgressUi(
    val pathTitle: String,
    val completedTopics: Int,
    val totalTopics: Int,
    val remainingMinutes: Int
) {
    val fraction: Float
        get() = if (totalTopics <= 0) 0f else (completedTopics.toFloat() / totalTopics.toFloat()).coerceIn(0f, 1f)
}

@Composable
fun TopicLearningPathProgressBar(
    ui: LearningPathProgressUi,
    modifier: Modifier = Modifier
) {
    Surface(
        modifier = modifier.fillMaxWidth(),
        shape = RoundedCornerShape(14.dp),
        color = InkWeaveTokens.ColorSurfaceCard,
        tonalElevation = 1.dp
    ) {
        Column(modifier = Modifier.padding(14.dp)) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Text(
                    text = ui.pathTitle,
                    color = InkWeaveTokens.ColorTextPrimary,
                    fontSize = 14.sp,
                    fontWeight = FontWeight.SemiBold,
                    modifier = Modifier.weight(1f)
                )
                Text(
                    text = "${ui.completedTopics}/${ui.totalTopics} · 约 ${ui.remainingMinutes} 分钟",
                    color = InkWeaveTokens.ColorTextSecondary,
                    fontSize = 12.sp
                )
            }
            Spacer(modifier = Modifier.height(8.dp))
            LinearProgressIndicator(
                progress = { ui.fraction },
                modifier = Modifier.fillMaxWidth(),
                color = InkWeaveTokens.ColorAccentPrimary
            )
        }
    }
}
