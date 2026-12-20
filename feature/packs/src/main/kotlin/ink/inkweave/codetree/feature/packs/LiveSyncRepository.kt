// 知识库实时更新调度与事务切换骨架，可直接移入 feature:packs。
package ink.inkweave.codetree.feature.packs

import ink.inkweave.codetree.core.common.LiveSyncVerifier
import ink.inkweave.codetree.core.model.LiveSyncFeed
import ink.inkweave.codetree.core.model.PackFileEntry
import java.io.InputStream

sealed interface SyncOutcome {
    data object UpToDate : SyncOutcome
    data class Updated(val version: String, val downloadedFiles: Int) : SyncOutcome
    data class RolledBack(val reason: String, val keptVersion: String) : SyncOutcome
}

interface LiveFeedTransport {
    suspend fun fetchFeedIfChanged(etag: String?): LiveSyncFeed?
    suspend fun openFileStream(packId: String, path: String): InputStream
    suspend fun commitAtomically(packId: String, feed: LiveSyncFeed, stagedFiles: Map<String, ByteArray>)
}

class LiveSyncRepository(
    private val transport: LiveFeedTransport,
) {
    suspend fun syncPack(
        packId: String,
        localVersion: String,
        localEtag: String?,
        localFiles: List<PackFileEntry>,
    ): SyncOutcome {
        val remoteFeed = transport.fetchFeedIfChanged(localEtag) ?: return SyncOutcome.UpToDate
        val delta = LiveSyncVerifier.computeDeltaFiles(localFiles, remoteFeed)
        if (delta.isEmpty() && remoteFeed.latestVersion == localVersion) {
            return SyncOutcome.UpToDate
        }

        val staged = LinkedHashMap<String, ByteArray>(delta.size)
        for (entry in delta) {
            val bytes = transport.openFileStream(packId, entry.path).use { it.readBytes() }
            val valid = LiveSyncVerifier.verifySha256(bytes.inputStream(), entry.sha256)
            if (!valid || bytes.size.toLong() != entry.sizeBytes) {
                return SyncOutcome.RolledBack(
                    reason = "SHA-256 or size mismatch for ${entry.path}",
                    keptVersion = localVersion,
                )
            }
            staged[entry.path] = bytes
        }

        transport.commitAtomically(packId, remoteFeed, staged)
        return SyncOutcome.Updated(remoteFeed.latestVersion, staged.size)
    }
}
