package ink.inkweave.codetree.feature.packs

import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp

@Composable
fun TopicQuizDifficultyBadge(
    difficulty: String,
    estimatedMinutes: Int,
    modifier: Modifier = Modifier
) {
    val label = when (difficulty.lowercase()) {
        "beginner" -> "入门"
        "intermediate" -> "进阶"
        "advanced" -> "深入"
        else -> difficulty
    }
    Surface(modifier = modifier, shape = RoundedCornerShape(10.dp), tonalElevation = 1.dp) {
        Text(
            text = "$label · ${estimatedMinutes.coerceAtLeast(1)} 分钟",
            modifier = Modifier.padding(horizontal = 8.dp, vertical = 4.dp)
        )
    }
}
