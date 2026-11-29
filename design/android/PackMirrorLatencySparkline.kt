package ink.inkweave.codetree.feature.packs

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.unit.dp
import ink.inkweave.codetree.core.designsystem.InkWeaveTokens

@Composable
fun PackMirrorLatencySparkline(
    samplesMs: List<Int>,
    modifier: Modifier = Modifier
) {
    Canvas(
        modifier = modifier
            .fillMaxWidth()
            .height(36.dp)
    ) {
        if (samplesMs.size < 2) return@Canvas
        val minVal = samplesMs.min().toFloat()
        val maxVal = samplesMs.max().toFloat()
        val span = (maxVal - minVal).coerceAtLeast(1f)
        val stepX = size.width / (samplesMs.size - 1).toFloat()

        val path = Path()
        samplesMs.forEachIndexed { idx, v ->
            val x = idx * stepX
            val normY = (v.toFloat() - minVal) / span
            val y = size.height - normY * (size.height - 6f) - 3f
            if (idx == 0) path.moveTo(x, y) else path.lineTo(x, y)
        }
        drawPath(
            path = path,
            color = InkWeaveTokens.ColorAccentPrimary,
            style = Stroke(width = 3f, cap = StrokeCap.Round)
        )
        val lastY = size.height - ((samplesMs.last().toFloat() - minVal) / span) * (size.height - 6f) - 3f
        drawCircle(
            color = InkWeaveTokens.ColorAccentPrimary,
            radius = 4.5f,
            center = Offset(size.width, lastY)
        )
    }
}
