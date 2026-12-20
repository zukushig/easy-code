// 知识包依赖拓扑校验与书签实体默认值单元测试。
package ink.inkweave.codetree.feature.packs

import ink.inkweave.codetree.core.database.TopicBookmarkEntity
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class BookmarkAndDependencyTest {
    @Test
    fun `resolves valid topological install order`() {
        val nodes = listOf(
            PackDependencyNode("android.compose", listOf("kotlin.basics")),
            PackDependencyNode("kotlin.basics", listOf("core.seed")),
            PackDependencyNode("core.seed", emptyList()),
        )
        val res = PackDependencyResolver.resolveInstallOrder(nodes)
        assertTrue(res.valid)
        assertFalse(res.cycleDetected)
        assertEquals(listOf("core.seed", "kotlin.basics", "android.compose"), res.installOrder)
    }

    @Test
    fun `rejects missing dependency and dependency cycle`() {
        val missingRes = PackDependencyResolver.resolveInstallOrder(
            listOf(PackDependencyNode("a", listOf("missing.pack"))),
        )
        assertFalse(missingRes.valid)
        assertEquals(listOf("missing.pack"), missingRes.missingDependencies)

        val cycleRes = PackDependencyResolver.resolveInstallOrder(
            listOf(
                PackDependencyNode("a", listOf("b")),
                PackDependencyNode("b", listOf("a")),
            ),
        )
        assertFalse(cycleRes.valid)
        assertTrue(cycleRes.cycleDetected)
    }

    @Test
    fun `bookmark entity preserves topic and pack identifiers`() {
        val entity = TopicBookmarkEntity("py.list", "core.seed", 1700000000L)
        assertEquals("py.list", entity.topicId)
        assertEquals("core.seed", entity.packId)
    }
}
