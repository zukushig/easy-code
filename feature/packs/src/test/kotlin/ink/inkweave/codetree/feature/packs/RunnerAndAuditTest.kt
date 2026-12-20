// 示例判题输出规范化与知识包完整性巡检单元测试。
package ink.inkweave.codetree.feature.packs

import ink.inkweave.codetree.feature.terminal.TopicExampleRunnerBridge
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class RunnerAndAuditTest {
    @Test
    fun `example runner bridge normalizes crlf and trailing spaces`() {
        val res = TopicExampleRunnerBridge.gradeOutput(
            exampleId = "ex.demo",
            actualStdout = "1 2  \r\n3 4 \r\n",
            expectedOutput = "1 2\n3 4",
        )
        assertTrue(res.passed)
        assertEquals("1 2\n3 4", res.normalizedActual)
    }

    @Test
    fun `integrity audit worker detects missing or corrupted pack files`() {
        val goodBytes = "[]".toByteArray()
        val goodSha = OfflinePackImporter.sha256Hex(goodBytes)
        val summary = PackIntegrityAuditWorker.audit(
            listOf(
                PackFileAuditItem("core.seed", "content/topics.json", goodSha, goodBytes),
                PackFileAuditItem("bad.pack", "content/edges.json", goodSha, "tampered".toByteArray()),
                PackFileAuditItem("missing.pack", "content/terms.json", goodSha, null),
            ),
        )
        assertFalse(summary.allHealthy)
        assertEquals(3, summary.checkedFiles)
        assertEquals(listOf("bad.pack", "missing.pack"), summary.corruptedPacks)
    }
}
