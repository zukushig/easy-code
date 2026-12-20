// 离线书签与笔记 LWW（Last-Write-Wins）合并适配器，用于备份恢复与跨设备快照合并。
package ink.inkweave.codetree.core.common

data class VersionedNoteRecord(
    val topicId: String,
    val markdownBody: String,
    val updatedAtEpochMillis: Long,
    val deleted: Boolean = false,
)

object TopicBookmarkSyncAdapter {
    fun mergeLww(
        localRecords: List<VersionedNoteRecord>,
        incomingRecords: List<VersionedNoteRecord>,
    ): List<VersionedNoteRecord> {
        val merged = linkedMapOf<String, VersionedNoteRecord>()
        for (item in localRecords + incomingRecords) {
            val existing = merged[item.topicId]
            if (existing == null || item.updatedAtEpochMillis > existing.updatedAtEpochMillis) {
                merged[item.topicId] = item
            }
        }
        return merged.values.filterNot { it.deleted }.sortedBy { it.topicId }
    }
}
