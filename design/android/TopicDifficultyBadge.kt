// 知识节点难度标签与预计学时胶囊组件 Compose 实现。
package ink.inkweave.codetree.core.designsystem

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import ink.inkweave.codetree.core.model.Difficulty

object DifficultyLabelFormatter {
    fun labelZh(difficulty: Difficulty): String = when (difficulty) {
        Difficulty.BEGINNER -> "入门"
        Difficulty.INTERMEDIATE -> "进阶"
        Difficulty.ADVANCED -> "深入"
    }
}

@Composable
fun TopicDifficultyBadge(
    difficulty: Difficulty,
    estimatedMinutes: Int,
    modifier: Modifier = Modifier,
) {
    Surface(
        modifier = modifier,
        shape = RoundedCornerShape(999.dp),
    ) {
        Row(
            modifier = Modifier.padding(horizontal = 10.dp, vertical = 4.dp),
            horizontalArrangement = Arrangement.spacedBy(6.dp),
        ) {
            Text(DifficultyLabelFormatter.labelZh(difficulty))
            Text("·")
            Text("${estimatedMinutes.coerceAtLeast(1)} 分钟")
        }
    }
}
