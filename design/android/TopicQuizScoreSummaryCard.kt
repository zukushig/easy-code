package ink.inkweave.codetree.feature.ui

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Button
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import ink.inkweave.codetree.core.designsystem.InkWeaveTokens

data class QuizScoreSummaryUiState(
    val correctCount: Int,
    val totalCount: Int,
    val earnedXp: Int,
    val weakTopicTitles: List<String>
) {
    val accuracyPercent: Int
        get() = if (totalCount <= 0) 0 else ((correctCount * 100f) / totalCount).toInt().coerceIn(0, 100)
}

@Composable
fun TopicQuizScoreSummaryCard(
    state: QuizScoreSummaryUiState,
    onRetryWeakTopics: () -> Unit,
    onContinueNext: () -> Unit,
    modifier: Modifier = Modifier
) {
    Surface(
        modifier = modifier.fillMaxWidth(),
        shape = RoundedCornerShape(16.dp),
        color = InkWeaveTokens.ColorSurfaceCard,
        tonalElevation = 2.dp
    ) {
        Column(modifier = Modifier.padding(18.dp)) {
            Text(
                text = "本轮测验得分：${state.accuracyPercent}%（${state.correctCount}/${state.totalCount}）",
                color = InkWeaveTokens.ColorTextPrimary,
                fontSize = 18.sp,
                fontWeight = FontWeight.Bold
            )
            Spacer(modifier = Modifier.height(6.dp))
            Text(
                text = "墨迹经验 +${state.earnedXp} XP",
                color = InkWeaveTokens.ColorAccentPrimary,
                fontSize = 14.sp,
                fontWeight = FontWeight.SemiBold
            )
            if (state.weakTopicTitles.isNotEmpty()) {
                Spacer(modifier = Modifier.height(10.dp))
                Text(
                    text = "建议复习：${state.weakTopicTitles.joinToString(" · ")}",
                    color = InkWeaveTokens.ColorTextSecondary,
                    fontSize = 13.sp
                )
            }
            Spacer(modifier = Modifier.height(14.dp))
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.spacedBy(10.dp)
            ) {
                if (state.weakTopicTitles.isNotEmpty()) {
                    OutlinedButton(
                        onClick = onRetryWeakTopics,
                        modifier = Modifier.weight(1f)
                    ) {
                        Text("重练薄弱项")
                    }
                }
                Button(
                    onClick = onContinueNext,
                    modifier = Modifier.weight(1f)
                ) {
                    Text("继续下一节")
                }
            }
        }
    }
}
