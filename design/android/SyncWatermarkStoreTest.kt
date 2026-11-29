package ink.inkweave.codetree.app

import ink.inkweave.codetree.feature.packs.PackSyncWatermarkStore
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class SyncWatermarkStoreTest {
    @Test
    fun `watermark store skips unchanged etag unless forceRefresh is true`() {
        val store = PackSyncWatermarkStore()
        assertTrue(store.shouldFetch("ai.rl-bandits", "etag-1"))

        store.recordSynced("ai.rl-bandits", "etag-1", 1_000L)
        assertFalse(store.shouldFetch("ai.rl-bandits", "ETAG-1"))
        assertTrue(store.shouldFetch("ai.rl-bandits", "etag-1", forceRefresh = true))
        assertTrue(store.shouldFetch("ai.rl-bandits", "etag-2"))

        store.remove("ai.rl-bandits")
        assertNull(store.getWatermark("ai.rl-bandits"))
    }
}
