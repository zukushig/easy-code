// PlayInAppUpdateCoordinator 双轨更新策略与 FTS4 分页偏移量单元测试。
package ink.inkweave.codetree.feature.packs

import ink.inkweave.codetree.core.database.FtsQuerySanitizer
import ink.inkweave.codetree.core.model.ReleaseChannel
import kotlinx.coroutines.runBlocking
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Test

class PackAndFtsTest {
    private class StubUpdateTransport(private val offer: AppUpdateOffer?) : UpdateCheckTransport {
        override suspend fun checkLatest(channel: ReleaseChannel, currentCode: Int): AppUpdateOffer? = offer
    }

    @Test
    fun `rejects downgrade or equal versionCode`() = runBlocking {
        val coordinator = PlayInAppUpdateCoordinator(
            StubUpdateTransport(
                AppUpdateOffer(ReleaseChannel.STABLE, "0.25.0", 25, "abc", isPlayManaged = true),
            ),
        )
        assertNull(coordinator.checkForUpdate(ReleaseChannel.STABLE, currentCode = 25))
        assertNull(coordinator.checkForUpdate(ReleaseChannel.STABLE, currentCode = 26))
    }

    @Test
    fun `rejects update check on offline archive channel`() = runBlocking {
        val coordinator = PlayInAppUpdateCoordinator(
            StubUpdateTransport(
                AppUpdateOffer(ReleaseChannel.BETA, "0.26.0", 26, "def", isPlayManaged = false),
            ),
        )
        assertNull(coordinator.checkForUpdate(ReleaseChannel.OFFLINE_ARCHIVE, currentCode = 25))
    }

    @Test
    fun `accepts newer version on stable or beta channel`() = runBlocking {
        val coordinator = PlayInAppUpdateCoordinator(
            StubUpdateTransport(
                AppUpdateOffer(ReleaseChannel.BETA, "0.26.0", 26, "def", isPlayManaged = false),
            ),
        )
        val result = coordinator.checkForUpdate(ReleaseChannel.BETA, currentCode = 25)
        assertNotNull(result)
        assertEquals(26, result?.versionCode)
    }

    @Test
    fun `fts query sanitizer strips operators and computes offsets`() {
        assertEquals("monad* map*", FtsQuerySanitizer.sanitize("  monad* (map) "))
        assertEquals("", FtsQuerySanitizer.sanitize("   "))
        assertEquals(60, FtsQuerySanitizer.computeChunkOffset(pageIndex = 2, pageSize = 30))
    }
}
