// 知识云图 Compose Canvas 渲染与双指缩放交互骨架，直接消费 KnowledgeCloudLayout。
package ink.inkweave.codetree.feature.learn

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.gestures.detectTransformGestures
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.input.pointer.pointerInput
import ink.inkweave.codetree.core.designsystem.InkWeaveTokens
import ink.inkweave.codetree.core.model.TopicEdge

@Composable
fun KnowledgeCloudCanvas(
    rootId: String,
    edges: List<TopicEdge>,
    modifier: Modifier = Modifier,
) {
    var zoom by remember { mutableFloatStateOf(1f) }
    var panX by remember { mutableFloatStateOf(0f) }
    var panY by remember { mutableFloatStateOf(0f) }

    Canvas(
        modifier = modifier
            .fillMaxSize()
            .pointerInput(rootId) {
                detectTransformGestures { _, pan, gestureZoom, _ ->
                    zoom = (zoom * gestureZoom).coerceIn(
                        InkWeaveTokens.Cloud.MIN_ZOOM,
                        InkWeaveTokens.Cloud.MAX_ZOOM,
                    )
                    panX += pan.x
                    panY += pan.y
                }
            },
    ) {
        val shortSide = minOf(size.width, size.height)
        val placements = KnowledgeCloudLayout.compute(rootId, edges, shortSide)
        val center = Offset(size.width / 2f + panX, size.height / 2f + panY)
        val byId = placements.associateBy { it.id }

        for (node in placements) {
            if (node.ring > 0) {
                drawLine(
                    color = Color(InkWeaveTokens.LightColor.Border),
                    start = center,
                    end = Offset(center.x + node.x * zoom, center.y + node.y * zoom),
                    strokeWidth = 2f,
                )
            }
        }
        for ((_, node) in byId) {
            val radius = when (node.ring) {
                0 -> 44f
                1 -> 32f
                else -> 26f
            } * zoom
            drawCircle(
                color = if (node.ring == 0) {
                    Color(InkWeaveTokens.LightColor.TextPrimary)
                } else {
                    Color(InkWeaveTokens.LightColor.Surface)
                },
                radius = radius,
                center = Offset(center.x + node.x * zoom, center.y + node.y * zoom),
            )
        }
    }
}
