package ink.inkweave.codetree.feature.ai

import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.material3.AssistChip
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp

data class AiPromptTemplate(
    val id: String,
    val label: String,
    val promptBody: String
)

@Composable
fun AiPromptTemplatePicker(
    templates: List<AiPromptTemplate>,
    onPickTemplate: (AiPromptTemplate) -> Unit,
    modifier: Modifier = Modifier
) {
    Row(
        modifier = modifier
            .fillMaxWidth()
            .horizontalScroll(rememberScrollState())
            .padding(horizontal = 12.dp, vertical = 6.dp),
        horizontalArrangement = Arrangement.spacedBy(8.dp)
    ) {
        templates.forEach { tpl ->
            AssistChip(
                onClick = { onPickTemplate(tpl) },
                label = { Text(tpl.label, fontSize = 12.sp) }
            )
        }
    }
}
