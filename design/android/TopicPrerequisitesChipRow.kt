package ink.inkweave.codetree.feature.ui

import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.material3.AssistChip
import androidx.compose.material3.AssistChipDefaults
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import ink.inkweave.codetree.core.designsystem.InkWeaveTokens

data class PrerequisiteChipUi(
    val topicId: String,
    val title: String,
    val mastered: Boolean
)

@Composable
fun TopicPrerequisitesChipRow(
    prerequisites: List<PrerequisiteChipUi>,
    onTopicClick: (String) -> Unit,
    modifier: Modifier = Modifier
) {
    if (prerequisites.isEmpty()) return
    Row(
        modifier = modifier
            .fillMaxWidth()
            .horizontalScroll(rememberScrollState())
            .padding(horizontal = 16.dp, vertical = 6.dp),
        horizontalArrangement = Arrangement.spacedBy(8.dp)
    ) {
        prerequisites.forEach { item ->
            val prefix = if (item.mastered) "✓ " else "○ "
            AssistChip(
                onClick = { onTopicClick(item.topicId) },
                label = { Text("$prefix${item.title}") },
                colors = AssistChipDefaults.assistChipColors(
                    containerColor = if (item.mastered) {
                        InkWeaveTokens.ColorSemanticSuccess.copy(alpha = 0.14f)
                    } else {
                        InkWeaveTokens.ColorSurfaceCard
                    }
                )
            )
        }
    }
}
