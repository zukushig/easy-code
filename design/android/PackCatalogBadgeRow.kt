package ink.inkweave.codetree.feature.packs

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Row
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

@Composable
fun PackCatalogBadgeRow(
    domain: String,
    topicCount: Int,
    offlineInstalled: Boolean,
    modifier: Modifier = Modifier
) {
    Row(
        modifier = modifier,
        horizontalArrangement = Arrangement.spacedBy(6.dp)
    ) {
        BadgePill(label = domain, highlight = false)
        BadgePill(label = "$topicCount 节点", highlight = false)
        if (offlineInstalled) {
            BadgePill(label = "已离线", highlight = true)
        }
    }
}

@Composable
private fun BadgePill(label: String, highlight: Boolean) {
    Surface(
        shape = RoundedCornerShape(8.dp),
        color = if (highlight) {
            InkWeaveTokens.ColorSemanticSuccess.copy(alpha = 0.14f)
        } else {
            InkWeaveTokens.ColorSurfaceCard
        }
    ) {
        Text(
            text = label,
            color = if (highlight) InkWeaveTokens.ColorSemanticSuccess else InkWeaveTokens.ColorTextSecondary,
            fontSize = 11.sp,
            fontWeight = FontWeight.Medium,
            modifier = Modifier.padding(horizontal = 8.dp, vertical = 3.dp)
        )
    }
}
