// 测验引擎、.ctpack 导入防穿越与诊断日志脱敏单元测试。
package ink.inkweave.codetree.feature.packs

import ink.inkweave.codetree.core.common.DiagnosticExportService
import ink.inkweave.codetree.feature.learn.QuizQuestion
import ink.inkweave.codetree.feature.learn.QuizSubmission
import ink.inkweave.codetree.feature.learn.TopicQuizEngine
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class QuizAndImporterTest {
    @Test
    fun `rejects zip-slip traversal entry`() {
        val res = OfflinePackImporter.verifyEntries(
            entries = listOf(CtpackEntryMeta("../evil.json", "{}".toByteArray())),
            expectedManifestDigests = emptyMap(),
        )
        assertFalse(res.accepted)
        assertTrue(res.errorReason?.contains("Unsafe archive path") == true)
    }

    @Test
    fun `verifies valid ctpack manifest and sha256 digests`() {
        val topicsBytes = "[]".toByteArray()
        val digest = OfflinePackImporter.sha256Hex(topicsBytes)
        val entries = listOf(
            "manifest.json",
            "content/topics.json",
            "content/edges.json",
            "content/terms.json",
            "content/examples.json",
            "content/paths.json",
        ).map { path ->
            CtpackEntryMeta(path, if (path == "content/topics.json") topicsBytes else "[]".toByteArray())
        }
        val res = OfflinePackImporter.verifyEntries(entries, mapOf("content/topics.json" to digest))
        assertTrue(res.accepted)
        assertEquals(1, res.verifiedFileCount)
    }

    @Test
    fun `quiz engine awards mastery and xp when accuracy meets threshold`() {
        val questions = listOf(
            QuizQuestion("q1", "t1", "Q1", listOf("A", "B"), 0),
            QuizQuestion("q2", "t1", "Q2", listOf("A", "B"), 1),
        )
        val submissions = listOf(
            QuizSubmission("q1", 0, 1200L),
            QuizSubmission("q2", 1, 1400L),
        )
        val result = TopicQuizEngine.evaluate("t1", questions, submissions, previousStreakDays = 2)
        assertTrue(result.mastered)
        assertEquals(55, result.xpEarned)
        assertEquals(9, result.nextReviewDays)
    }

    @Test
    fun `diagnostic export redacts api keys and bearer tokens`() {
        val redacted = DiagnosticExportService.redactSecrets("auth=Bearer abc.def.123 key=sk-secret999")
        assertFalse(redacted.contains("abc.def.123"))
        assertFalse(redacted.contains("sk-secret999"))
    }
}
