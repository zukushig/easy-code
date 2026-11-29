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

@Composable
fun InkyDailyGoalProgressBar(
    earnedXpToday: Int,
    dailyGoalXp: Int,
    modifier: Modifier = Modifier
) {
    val safeGoal = dailyGoalXp.coerceAtLeast(10)
    val safeEarned = earnedXpToday.coerceAtLeast(0)
    val fraction = (safeEarned.toFloat() / safeGoal.toFloat()).coerceIn(0f, 1f)
    val goalReached = safeEarned >= safeGoal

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
                    text = if (goalReached) "今日目标已达成" else "今日学习目标",
                    color = InkWeaveTokens.ColorTextPrimary,
                    fontSize = 14.sp,
                    fontWeight = FontWeight.SemiBold
                )
                Text(
                    text = "$safeEarned / $safeGoal XP",
                    color = if (goalReached) InkWeaveTokens.ColorSemanticSuccess else InkWeaveTokens.ColorAccentPrimary,
                    fontSize = 13.sp,
                    fontWeight = FontWeight.Medium
                )
            }
            Spacer(modifier = Modifier.height(8.dp))
            LinearProgressIndicator(
                progress = { fraction },
                modifier = Modifier.fillMaxWidth(),
                color = if (goalReached) InkWeaveTokens.ColorSemanticSuccess else InkWeaveTokens.ColorAccentPrimary
            )
        }
    }
}
