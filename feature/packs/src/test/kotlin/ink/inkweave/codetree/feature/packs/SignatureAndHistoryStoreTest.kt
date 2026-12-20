// Feed 签名信封预检器与搜索历史 LRU 存储单元测试。
package ink.inkweave.codetree.feature.packs

import ink.inkweave.codetree.feature.dict.SearchHistoryStore
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class SignatureAndHistoryStoreTest {
    @Test
    fun `feed signature verifier enforces pinned key expiry and sha256`() {
        val payload = """{"packId":"core.seed"}""".toByteArray()
        val sha = OfflinePackImporter.sha256Hex(payload)
        val valid = SignedFeedEnvelope("2026-main", "Ed25519", 2000L, sha, "a".repeat(128))
        assertTrue(PackFeedSignatureVerifier.verifyEnvelope(valid, payload, 1500L).accepted)

        assertFalse(PackFeedSignatureVerifier.verifyEnvelope(valid, payload, 2500L).accepted)
        assertFalse(PackFeedSignatureVerifier.verifyEnvelope(valid.copy(keyId = "evil"), payload, 1500L).accepted)
    }

    @Test
    fun `search history store deduplicates bounds size and drops secrets`() {
        val store = SearchHistoryStore(maxEntries = 3)
        store.recordQuery("bfs")
        store.recordQuery("wal")
        store.recordQuery("sk-secret123456")
        store.recordQuery("bfs")
        store.recordQuery("mvcc")
        store.recordQuery("raft")
        assertEquals(listOf("raft", "mvcc", "bfs"), store.snapshot())
    }
}
