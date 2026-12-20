// DeepLink 路由安全、Markdown 笔记导出与知识云物理碰撞分离单元测试。
package ink.inkweave.codetree.app

import ink.inkweave.codetree.core.common.NoteExportEntry
import ink.inkweave.codetree.core.common.StudyNoteMarkdownExporter
import ink.inkweave.codetree.feature.learn.CloudNodeBody
import ink.inkweave.codetree.feature.learn.KnowledgeCloudPhysicsStep
import kotlin.math.hypot
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class DeepLinkAndPhysicsTest {
    @Test
    fun `deep link router parses valid schemes and rejects traversal or external urls`() {
        assertEquals(
            InkWeaveDestination.Topic("py.list"),
            DeepLinkRouter.parse("inkweave://topic/py.list"),
        )
        assertEquals(
            InkWeaveDestination.Pack("core.seed"),
            DeepLinkRouter.parse("inkweave://pack/core.seed"),
        )
        assertNull(DeepLinkRouter.parse("https://evil.example/topic/py.list"))
        assertNull(DeepLinkRouter.parse("inkweave://topic/../secret"))
        assertNull(DeepLinkRouter.parse("inkweave://unknown/abc"))
    }

    @Test
    fun `markdown exporter formats sorted entries with metadata`() {
        val md = StudyNoteMarkdownExporter.exportAll(
            entries = listOf(
                NoteExportEntry("t.b", "core.seed", "节点B", "内容B"),
                NoteExportEntry("t.a", "core.seed", "节点A", "内容A"),
            ),
            exportedDateIso = "2026-11-29",
        )
        assertTrue(md.indexOf("t.a") < md.indexOf("t.b"))
        assertTrue(md.contains("导出日期：2026-11-29"))
    }

    @Test
    fun `physics step separates overlapping nodes within viewport`() {
        val out = KnowledgeCloudPhysicsStep.separateOverlaps(
            nodes = listOf(
                CloudNodeBody("n1", 100f, 100f, radius = 20f),
                CloudNodeBody("n2", 102f, 100f, radius = 20f),
            ),
            viewportWidth = 400f,
            viewportHeight = 400f,
            minPadding = 10f,
        )
        val dist = hypot(out[1].x - out[0].x, out[1].y - out[0].y)
        assertTrue(dist >= 49f)
    }
}
