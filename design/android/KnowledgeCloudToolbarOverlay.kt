package ink.inkweave.codetree.feature.ui

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import ink.inkweave.codetree.core.designsystem.InkWeaveTokens

@Composable
fun KnowledgeCloudToolbarOverlay(
    zoomPercent: Int,
    labelsVisible: Boolean,
    onZoomOut: () -> Unit,
    onZoomIn: () -> Unit,
    onResetCamera: () -> Unit,
    onToggleLabels: () -> Unit,
    modifier: Modifier = Modifier
) {
    Surface(
        modifier = modifier,
        shape = RoundedCornerShape(24.dp),
        color = InkWeaveTokens.ColorSurfaceCard.copy(alpha = 0.94f),
        tonalElevation = 4.dp
    ) {
        Row(
            modifier = Modifier.padding(horizontal = 10.dp, vertical = 4.dp),
            horizontalArrangement = Arrangement.spacedBy(4.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            TextButton(onClick = onZoomOut) { Text("－", fontSize = 16.sp) }
            Text(
                text = "${zoomPercent.coerceIn(25, 300)}%",
                color = InkWeaveTokens.ColorTextPrimary,
                fontSize = 13.sp
            )
            TextButton(onClick = onZoomIn) { Text("＋", fontSize = 16.sp) }
            TextButton(onClick = onResetCamera) { Text("归位", fontSize = 13.sp) }
            TextButton(onClick = onToggleLabels) {
                Text(if (labelsVisible) "隐藏标签" else "显示标签", fontSize = 13.sp)
            }
        }
    }
}
