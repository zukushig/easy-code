package ink.inkweave.codetree.feature.packs

data class PackSyncWatermark(
    val packId: String,
    val etag: String,
    val lastSyncedEpochMs: Long
)

class PackSyncWatermarkStore {
    private val watermarks = linkedMapOf<String, PackSyncWatermark>()

    fun shouldFetch(packId: String, remoteEtag: String, forceRefresh: Boolean = false): Boolean {
        if (forceRefresh) return true
        val existing = watermarks[packId] ?: return true
        return !existing.etag.equals(remoteEtag.trim(), ignoreCase = true)
    }

    fun recordSynced(packId: String, etag: String, syncedAtEpochMs: Long) {
        watermarks[packId] = PackSyncWatermark(
            packId = packId,
            etag = etag.trim(),
            lastSyncedEpochMs = syncedAtEpochMs
        )
    }

    fun remove(packId: String) {
        watermarks.remove(packId)
    }

    fun getWatermark(packId: String): PackSyncWatermark? = watermarks[packId]
}
