package ink.inkweave.codetree.app

import ink.inkweave.codetree.feature.ai.AiTutorContextBuilder
import ink.inkweave.codetree.feature.ai.TutorContextInput
import ink.inkweave.codetree.feature.packs.PackFileManifestEntry
import ink.inkweave.codetree.feature.packs.PackIntegrityVerifier
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class TutorContextAndIntegrityTest {
    @Test
    fun `tutor context builder respects max char budget and truncates glossary`() {
        val input = TutorContextInput(
            topicId = "tx.mvcc.snapshot",
            topicTitle = "MVCC 快照读",
            summary = "保留多版本以实现非阻塞读。",
            lastTerminalError = "AssertionError: expected v2",
            glossaryHints = List(20) { idx -> "术语$idx: 这是一段用于测试预算裁剪的解释文本" }
        )
        val built = AiTutorContextBuilder.build(input, maxChars = 260)
        assertTrue(built.promptText.length <= 260)
        assertTrue(built.truncated)
        assertTrue(built.includedGlossaryCount < 20)
    }

    @Test
    fun `pack integrity verifier detects valid and tampered payloads`() {
        val payload = "{\"ok\":true}\n".toByteArray(Charsets.UTF_8)
        val sha = PackIntegrityVerifier.sha256Hex(payload)
        val manifest = listOf(
            PackFileManifestEntry("content/topics.json", sha, payload.size.toLong()),
            PackFileManifestEntry("content/edges.json", sha, payload.size.toLong())
        )

        val pass = PackIntegrityVerifier.verifyEntries(
            manifestEntries = manifest,
            actualFiles = mapOf(
                "content/topics.json" to payload,
                "content/edges.json" to payload
            )
        )
        assertTrue(pass.valid)

        val fail = PackIntegrityVerifier.verifyEntries(
            manifestEntries = manifest,
            actualFiles = mapOf("content/topics.json" to "tampered".toByteArray())
        )
        assertFalse(fail.valid)
        assertEquals(listOf("content/topics.json"), fail.mismatchedPaths)
        assertEquals(listOf("content/edges.json"), fail.missingPaths)
    }
}
