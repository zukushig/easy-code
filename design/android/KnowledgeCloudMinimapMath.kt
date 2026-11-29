// 知识云缩略小地图（Minimap）归一化坐标映射与点击定位平移计算器。
package ink.inkweave.codetree.feature.learn

data class WorldBounds(
    val width: Float,
    val height: Float,
)

data class MinimapPoint(
    val nx: Float,
    val ny: Float,
)

object KnowledgeCloudMinimapMath {
    fun toNormalized(x: Float, y: Float, world: WorldBounds): MinimapPoint {
        require(world.width > 0f && world.height > 0f) { "WorldBounds must be positive" }
        return MinimapPoint(
            nx = (x / world.width).coerceIn(0f, 1f),
            ny = (y / world.height).coerceIn(0f, 1f),
        )
    }

    fun toWorldCenter(nx: Float, ny: Float, world: WorldBounds): Pair<Float, Float> {
        require(world.width > 0f && world.height > 0f) { "WorldBounds must be positive" }
        val wx = nx.coerceIn(0f, 1f) * world.width
        val wy = ny.coerceIn(0f, 1f) * world.height
        return wx to wy
    }
}
