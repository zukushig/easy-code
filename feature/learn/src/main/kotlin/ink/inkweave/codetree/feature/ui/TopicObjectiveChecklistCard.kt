package ink.inkweave.codetree.feature.ui

import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Checkbox
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import ink.inkweave.codetree.core.designsystem.InkWeaveTokens

data class TopicObjectiveItem(
    val id: String,
    val label: String,
    val checked: Boolean
)

@Composable
fun TopicObjectiveChecklistCard(
    objectives: List<TopicObjectiveItem>,
    onToggleObjective: (String) -> Unit,
    modifier: Modifier = Modifier
) {
    val doneCount = objectives.count { it.checked }
    Surface(
        modifier = modifier.fillMaxWidth(),
        shape = RoundedCornerShape(14.dp),
        color = InkWeaveTokens.ColorSurfaceCard,
        tonalElevation = 1.dp
    ) {
        Column(modifier = Modifier.padding(16.dp)) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Text(
                    text = "学习目标清单",
                    color = InkWeaveTokens.ColorTextPrimary,
                    fontSize = 15.sp,
                    fontWeight = FontWeight.SemiBold
                )
                Text(
                    text = "$doneCount / ${objectives.size}",
                    color = InkWeaveTokens.ColorAccentPrimary,
                    fontSize = 13.sp,
                    fontWeight = FontWeight.Medium
                )
            }
            Spacer(modifier = Modifier.height(8.dp))
            objectives.forEach { obj ->
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .clickable { onToggleObjective(obj.id) }
                        .padding(vertical = 4.dp),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Checkbox(
                        checked = obj.checked,
                        onCheckedChange = { onToggleObjective(obj.id) }
                    )
                    Text(
                        text = obj.label,
                        color = InkWeaveTokens.ColorTextPrimary,
                        fontSize = 14.sp
                    )
                }
            }
        }
    }
}
