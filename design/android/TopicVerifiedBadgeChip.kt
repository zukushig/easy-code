package ink.inkweave.codetree.feature.packs

import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp

@Composable
fun TopicVerifiedBadgeChip(
    executedCount: Int,
    totalCount: Int,
    modifier: Modifier = Modifier
) {
    val label = if (totalCount > 0 && executedCount == totalCount) {
        "已全部沙箱实测 ($executedCount/$totalCount)"
    } else {
        "实测进度 $executedCount/$totalCount"
    }
    Surface(modifier = modifier, shape = RoundedCornerShape(10.dp), tonalElevation = 1.dp) {
        Text(text = label, modifier = Modifier.padding(horizontal = 8.dp, vertical = 4.dp))
    }
}
