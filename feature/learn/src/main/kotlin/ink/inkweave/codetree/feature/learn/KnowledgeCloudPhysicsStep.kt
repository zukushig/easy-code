// 知识云力导向布局单步碰撞分离与视口边界约束解算器。
package ink.inkweave.codetree.feature.learn

import kotlin.math.hypot

data class CloudNodeBody(
    val id: String,
    val x: Float,
    val y: Float,
    val radius: Float = 28f,
)

object KnowledgeCloudPhysicsStep {
    fun separateOverlaps(
        nodes: List<CloudNodeBody>,
        viewportWidth: Float,
        viewportHeight: Float,
        minPadding: Float = 12f,
    ): List<CloudNodeBody> {
        if (nodes.isEmpty()) return emptyList()
        val xs = FloatArray(nodes.size) { nodes[it].x }
        val ys = FloatArray(nodes.size) { nodes[it].y }

        for (i in nodes.indices) {
            for (j in i + 1 until nodes.size) {
                val dx = xs[j] - xs[i]
                val dy = ys[j] - ys[i]
                val dist = hypot(dx, dy).coerceAtLeast(0.001f)
                val minDist = nodes[i].radius + nodes[j].radius + minPadding
                if (dist < minDist) {
                    val push = (minDist - dist) * 0.5f
                    val ux = dx / dist
                    val uy = dy / dist
                    xs[i] -= ux * push
                    ys[i] -= uy * push
                    xs[j] += ux * push
                    ys[j] += uy * push
                }
            }
        }

        return nodes.mapIndexed { idx, node ->
            val pad = node.radius + minPadding
            val clampedX = xs[idx].coerceIn(pad, (viewportWidth - pad).coerceAtLeast(pad))
            val clampedY = ys[idx].coerceIn(pad, (viewportHeight - pad).coerceAtLeast(pad))
            node.copy(x = clampedX, y = clampedY)
        }
    }
}
