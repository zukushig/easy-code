// HttpLiveFeedTransport 与 LiveSyncRepository 自动回滚单元测试。
package ink.inkweave.codetree.feature.packs

import ink.inkweave.codetree.core.model.LiveSyncFeed
import ink.inkweave.codetree.core.model.PackFileEntry
import java.io.ByteArrayInputStream
import java.io.InputStream
import kotlinx.coroutines.runBlocking
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class LiveFeedTransportTest {

    @Test
    fun rejectsPlaintextHttpBaseUrl() {
        val t = HttpLiveFeedTransport("http://example.invalid") { _, _, _ -> }
        assertFalse(t.validateBaseUrl())
    }

    @Test
    fun repositoryRollsBackWhenSha256Mismatches() = runBlocking {
        val fakeTransport = object : LiveFeedTransport {
            override suspend fun fetchFeedIfChanged(etag: String?) = LiveSyncFeed(
                feedVersion = 1,
                packId = "core.seed",
                channel = "stable",
                latestVersion = "0.3.1",
                publishedAt = "2026-11-28T00:00:00Z",
                pollIntervalSeconds = 3600,
                etag = "new_etag",
                minAppVersion = "0.1.0",
                deltaSupported = true,
                rollbackSnapshotRequired = true,
                files = listOf(PackFileEntry("content/topics.json", "0".repeat(64), 4)),
            )

            override suspend fun openFileStream(packId: String, path: String): InputStream =
                ByteArrayInputStream("evil".toByteArray())

            override suspend fun commitAtomically(packId: String, feed: LiveSyncFeed, stagedFiles: Map<String, ByteArray>) = Unit
        }
        val repo = LiveSyncRepository(fakeTransport)
        val outcome = repo.syncPack("core.seed", "0.3.0", "old", emptyList())
        assertTrue(outcome is SyncOutcome.RolledBack && outcome.keptVersion == "0.3.0")
    }
}
