package ink.inkweave.codetree.feature.ui

import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import ink.inkweave.codetree.core.designsystem.InkWeaveTokens

data class QuizOptionUi(
    val id: String,
    val label: String,
    val isSelected: Boolean,
    val isCorrect: Boolean? = null
)

@Composable
fun QuizOptionButtonGroup(
    options: List<QuizOptionUi>,
    enabled: Boolean,
    onSelect: (String) -> Unit,
    modifier: Modifier = Modifier
) {
    Column(
        modifier = modifier.fillMaxWidth(),
        verticalArrangement = Arrangement.spacedBy(8.dp)
    ) {
        options.forEach { opt ->
            val borderColor = when {
                opt.isCorrect == true -> InkWeaveTokens.ColorSemanticSuccess
                opt.isCorrect == false && opt.isSelected -> InkWeaveTokens.ColorSemanticError
                opt.isSelected -> InkWeaveTokens.ColorAccentPrimary
                else -> InkWeaveTokens.ColorTextSecondary.copy(alpha = 0.25f)
            }
            Surface(
                onClick = { if (enabled) onSelect(opt.id) },
                enabled = enabled,
                shape = RoundedCornerShape(12.dp),
                color = InkWeaveTokens.ColorSurfaceCard,
                border = BorderStroke(1.5.dp, borderColor),
                modifier = Modifier.fillMaxWidth()
            ) {
                Text(
                    text = opt.label,
                    color = InkWeaveTokens.ColorTextPrimary,
                    fontSize = 14.sp,
                    fontWeight = if (opt.isSelected) FontWeight.SemiBold else FontWeight.Normal,
                    modifier = Modifier.padding(horizontal = 14.dp, vertical = 12.dp)
                )
            }
        }
    }
}
