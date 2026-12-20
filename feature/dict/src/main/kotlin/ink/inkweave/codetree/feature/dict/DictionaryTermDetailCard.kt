package ink.inkweave.codetree.feature.dict

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.AssistChip
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import ink.inkweave.codetree.core.designsystem.InkWeaveTokens

data class TermDetailUiState(
    val termId: String,
    val displayName: String,
    val chineseAlias: String,
    val definition: String,
    val relatedTopicIds: List<String>
)

@OptIn(ExperimentalLayoutApi::class)
@Composable
fun DictionaryTermDetailCard(
    state: TermDetailUiState,
    onTopicClick: (String) -> Unit,
    modifier: Modifier = Modifier
) {
    Surface(
        modifier = modifier.fillMaxWidth(),
        shape = RoundedCornerShape(14.dp),
        color = InkWeaveTokens.ColorSurfaceCard,
        tonalElevation = 1.dp
    ) {
        Column(modifier = Modifier.padding(16.dp)) {
            Text(
                text = state.chineseAlias,
                color = InkWeaveTokens.ColorTextPrimary,
                fontSize = 17.sp,
                fontWeight = FontWeight.Bold
            )
            Text(
                text = state.displayName,
                color = InkWeaveTokens.ColorAccentPrimary,
                fontSize = 13.sp,
                fontWeight = FontWeight.Medium
            )
            Spacer(modifier = Modifier.height(8.dp))
            Text(
                text = state.definition,
                color = InkWeaveTokens.ColorTextPrimary,
                fontSize = 14.sp
            )
            if (state.relatedTopicIds.isNotEmpty()) {
                Spacer(modifier = Modifier.height(10.dp))
                FlowRow(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    state.relatedTopicIds.forEach { tid ->
                        AssistChip(
                            onClick = { onTopicClick(tid) },
                            label = { Text(tid, fontSize = 12.sp) }
                        )
                    }
                }
            }
        }
    }
}
