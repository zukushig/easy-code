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
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import ink.inkweave.codetree.core.designsystem.InkWeaveTokens

data class StudySessionSummaryUi(
    val completedTopics: Int,
    val elapsedMinutes: Int,
    val earnedXp: Int,
    val currentStreakDays: Int
)

@Composable
fun TopicStudySessionSummaryCard(
    summary: StudySessionSummaryUi,
    onDone: () -> Unit,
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
                text = "本轮学习完成",
                color = InkWeaveTokens.ColorTextPrimary,
                fontSize = 18.sp,
                fontWeight = FontWeight.Bold
            )
            Spacer(modifier = Modifier.height(10.dp))
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween
            ) {
                Text("完成节点 ${summary.completedTopics} 个", color = InkWeaveTokens.ColorTextSecondary, fontSize = 13.sp)
                Text("用时 ${summary.elapsedMinutes} 分钟", color = InkWeaveTokens.ColorTextSecondary, fontSize = 13.sp)
            }
            Spacer(modifier = Modifier.height(6.dp))
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween
            ) {
                Text("+${summary.earnedXp} XP", color = InkWeaveTokens.ColorAccentPrimary, fontSize = 14.sp, fontWeight = FontWeight.SemiBold)
                Text("连续打卡 ${summary.currentStreakDays} 天", color = InkWeaveTokens.ColorSemanticSuccess, fontSize = 14.sp, fontWeight = FontWeight.SemiBold)
            }
            Spacer(modifier = Modifier.height(14.dp))
            Button(onClick = onDone, modifier = Modifier.fillMaxWidth()) {
                Text("返回知识云图")
            }
        }
    }
}
