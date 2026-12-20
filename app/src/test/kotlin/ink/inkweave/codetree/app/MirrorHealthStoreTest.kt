package ink.inkweave.codetree.app

import ink.inkweave.codetree.feature.packs.PackMirrorHealthStore
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class MirrorHealthStoreTest {
    @Test
    fun `health store marks mirror degraded after threshold failures and recovers on success`() {
        val store = PackMirrorHealthStore(failureThreshold = 2, alpha = 0.5)
        store.recordSuccess("m1", 40)
        store.recordSuccess("m1", 80)
        assertEquals(60.0, store.getRecord("m1")!!.ewmaLatencyMs, 0.01)
        assertFalse(store.getRecord("m1")!!.degraded)

        store.recordFailure("m1")
        assertFalse(store.getRecord("m1")!!.degraded)
        store.recordFailure("m1")
        assertTrue(store.getRecord("m1")!!.degraded)

        store.recordSuccess("m1", 50)
        assertFalse(store.getRecord("m1")!!.degraded)
        assertEquals(0, store.getRecord("m1")!!.consecutiveFailures)
    }
}
