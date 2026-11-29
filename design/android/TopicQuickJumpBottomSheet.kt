package ink.inkweave.codetree.feature.ui

import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import ink.inkweave.codetree.core.designsystem.InkWeaveTokens

data class QuickJumpTopicItem(
    val topicId: String,
    val title: String,
    val difficulty: String,
    val estimatedMinutes: Int,
    val completed: Boolean
)

@Composable
fun TopicQuickJumpBottomSheet(
    packTitle: String,
    topics: List<QuickJumpTopicItem>,
    onSelectTopic: (String) -> Unit,
    modifier: Modifier = Modifier
) {
    Column(modifier = modifier.fillMaxWidth().padding(16.dp)) {
        Text(
            text = packTitle,
            color = InkWeaveTokens.ColorTextPrimary,
            fontSize = 16.sp,
            fontWeight = FontWeight.Bold,
            modifier = Modifier.padding(bottom = 10.dp)
        )
        LazyColumn(verticalArrangement = Arrangement.spacedBy(6.dp)) {
            items(topics, key = { it.topicId }) { item ->
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .clickable { onSelectTopic(item.topicId) }
                        .padding(vertical = 8.dp, horizontal = 4.dp),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Text(
                        text = (if (item.completed) "✓ " else "○ ") + item.title,
                        color = InkWeaveTokens.ColorTextPrimary,
                        fontSize = 14.sp,
                        modifier = Modifier.weight(1f)
                    )
                    Text(
                        text = "${item.difficulty} · ${item.estimatedMinutes}m",
                        color = InkWeaveTokens.ColorTextSecondary,
                        fontSize = 12.sp
                    )
                }
            }
        }
    }
}
