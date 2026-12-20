package ink.inkweave.codetree.app

import ink.inkweave.codetree.feature.ai.AiResponseCitationParser
import ink.inkweave.codetree.feature.packs.BackupPackEntry
import ink.inkweave.codetree.feature.packs.PackBackupArchiveManifest
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class BackupManifestAndCitationTest {
    @Test
    fun `backup manifest round-trips sorted entries and ignores malformed lines`() {
        val entries = listOf(
            BackupPackEntry("security.oauth-oidc", "0.1.0", "abc123"),
            BackupPackEntry("ai.evals-benchmarks", "0.1.0", "def456")
        )
        val encoded = PackBackupArchiveManifest.encode(entries) + "\nbad_line_without_pipes"
        val decoded = PackBackupArchiveManifest.decode(encoded)
        assertEquals(2, decoded.size)
        assertEquals("ai.evals-benchmarks", decoded.first().packId)
    }

    @Test
    fun `ai citation parser extracts distinct topic and term ids`() {
        val text = "建议先看 [[oauth.pkce.s256]]，并复习 [term:oauth-pkce] 与 [[oauth.pkce.s256]]。"
        val parsed = AiResponseCitationParser.parse(text)
        assertEquals(listOf("oauth.pkce.s256"), parsed.topicIds)
        assertEquals(listOf("oauth-pkce"), parsed.termIds)
        assertTrue(AiResponseCitationParser.parse("").topicIds.isEmpty())
    }
}
