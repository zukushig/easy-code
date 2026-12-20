package ink.inkweave.codetree.app

import ink.inkweave.codetree.feature.dict.DictionaryEntry
import ink.inkweave.codetree.feature.dict.DictionaryFuzzyMatcher
import ink.inkweave.codetree.feature.packs.MirrorEndpoint
import ink.inkweave.codetree.feature.packs.PackMirrorFailoverSelector
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class MirrorAndDictionaryTest {
    @Test
    fun `mirror selector skips cooled-down endpoint and sorts by latency`() {
        val now = 1_000_000L
        val m1 = PackMirrorFailoverSelector.markFailed(
            MirrorEndpoint("m1", "https://m1.inkweave.dev", latencyMs = 15),
            nowEpochMs = now,
            cooldownMs = 30_000L
        )
        val m2 = MirrorEndpoint("m2", "https://m2.inkweave.dev", latencyMs = 80)
        val m3 = MirrorEndpoint("m3", "https://m3.inkweave.dev", latencyMs = 35)

        val ordered = PackMirrorFailoverSelector.selectCandidates(listOf(m1, m2, m3), nowEpochMs = now + 5_000L)
        assertEquals(listOf("m3", "m2"), ordered.map { it.id })
    }

    @Test
    fun `dictionary fuzzy matcher tolerates minor typos`() {
        val entries = listOf(
            DictionaryEntry("term.raft-quorum", "Quorum Majority", listOf("过半多数派")),
            DictionaryEntry("term.tls-hkdf", "HKDF", listOf("密钥派生"))
        )
        val matches = DictionaryFuzzyMatcher.search(entries, "quorm")
        assertTrue(matches.isNotEmpty())
        assertEquals("term.raft-quorum", matches.first().entry.termId)
    }
}
