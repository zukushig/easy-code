// 知识云小地图坐标映射与版本说明注册表单元测试。
package ink.inkweave.codetree.feature.learn

import ink.inkweave.codetree.core.common.AppReleaseNotesRegistry
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class FlashcardAndMinimapTest {
    @Test
    fun `minimap math normalizes and clamps out-of-bounds coordinates`() {
        val world = WorldBounds(1000f, 500f)
        val pt = KnowledgeCloudMinimapMath.toNormalized(1200f, 250f, world)
        assertEquals(1.0f, pt.nx, 0.001f)
        assertEquals(0.5f, pt.ny, 0.001f)

        val (wx, wy) = KnowledgeCloudMinimapMath.toWorldCenter(0.25f, 0.4f, world)
        assertEquals(250f, wx, 0.001f)
        assertEquals(200f, wy, 0.001f)
    }

    @Test
    fun `release notes registry exposes latest version first`() {
        val notes = AppReleaseNotesRegistry.latestFirst()
        assertTrue(notes.isNotEmpty())
        assertEquals("v0.39.0", notes.first().versionName)
    }
}
