// 知识包更新快照管理与验签失败自动回滚控制器。
package ink.inkweave.codetree.feature.packs

data class PackSnapshotRecord(
    val packId: String,
    val version: String,
    val etag: String,
    val capturedAtEpochMillis: Long,
)

data class RollbackOutcome(
    val rolledBack: Boolean,
    val activeVersion: String,
    val activeEtag: String,
    val reason: String,
)

class PackRollbackManager(
    private val maxHistoryPerPack: Int = 3,
) {
    private val snapshots = mutableMapOf<String, MutableList<PackSnapshotRecord>>()

    fun recordStableSnapshot(snapshot: PackSnapshotRecord) {
        val list = snapshots.getOrPut(snapshot.packId) { mutableListOf() }
        list.add(snapshot)
        while (list.size > maxHistoryPerPack) {
            list.removeAt(0)
        }
    }

    fun latestSnapshot(packId: String): PackSnapshotRecord? = snapshots[packId]?.lastOrNull()

    fun rollbackOnFailure(packId: String, failureReason: String): RollbackOutcome? {
        val stable = latestSnapshot(packId) ?: return null
        return RollbackOutcome(
            rolledBack = true,
            activeVersion = stable.version,
            activeEtag = stable.etag,
            reason = failureReason,
        )
    }
}
