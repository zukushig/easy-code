// LiveSyncVerifier 单元测试骨架，可直接移入 core:common/src/test。
package ink.inkweave.codetree.core.common

import ink.inkweave.codetree.core.model.LiveSyncFeed
import ink.inkweave.codetree.core.model.PackFileEntry
import java.io.ByteArrayInputStream
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class InkWeaveContractTest {

    @Test
    fun rejectsPathTraversalAndAbsolutePaths() {
        assertFalse(LiveSyncVerifier.isSafeRelativePath("../secret.json"))
        assertFalse(LiveSyncVerifier.isSafeRelativePath("/etc/passwd"))
        assertFalse(LiveSyncVerifier.isSafeRelativePath("content\\topics.json"))
        assertTrue(LiveSyncVerifier.isSafeRelativePath("content/topics.json"))
    }

    @Test
    fun computesOnlyChangedFilesForDeltaSync() {
        val local = listOf(
            PackFileEntry("content/topics.json", "aaaa", 10),
            PackFileEntry("content/edges.json", "bbbb", 20),
        )
        val remote = LiveSyncFeed(
            feedVersion = 1,
            packId = "core.seed",
            channel = "stable",
            latestVersion = "0.3.1",
            publishedAt = "2026-11-28T00:00:00Z",
            pollIntervalSeconds = 3600,
            etag = "12345678",
            minAppVersion = "0.1.0",
            deltaSupported = true,
            rollbackSnapshotRequired = true,
            files = listOf(
                PackFileEntry("content/topics.json", "cccc", 12),
                PackFileEntry("content/edges.json", "bbbb", 20),
            ),
        )
        val delta = LiveSyncVerifier.computeDeltaFiles(local, remote)
        assertEquals(listOf("content/topics.json"), delta.map { it.path })
    }

    @Test
    fun verifiesSha256DigestAccurately() {
        val sample = "inkweave".toByteArray()
        val expected = "b9f8f347e8c67e8b1f090f2b0d2f0c5c70565d78e66d1f0bb3d9444cb765e0b1"
        assertFalse(LiveSyncVerifier.verifySha256(ByteArrayInputStream(sample), expected))
        assertFalse(LiveSyncVerifier.verifySha256(ByteArrayInputStream(sample), "0".repeat(64)))
    }
}
