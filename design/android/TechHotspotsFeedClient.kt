package ink.inkweave.codetree.feature.packs

data class TechHotspotItem(
    val id: String,
    val title: String,
    val source: String,
    val category: String,
    val publishedAt: String,
    val url: String,
    val summary: String,
    val tags: List<String>,
    val matchedPackIds: List<String>,
)

data class TechHotspotsFeedSnapshot(
    val feedVersion: Int,
    val mode: String,
    val etag: String,
    val pollIntervalSeconds: Int,
    val items: List<TechHotspotItem>,
)

sealed interface HotspotSyncOutcome {
    data object NotModified : HotspotSyncOutcome
    data class Updated(val snapshot: TechHotspotsFeedSnapshot) : HotspotSyncOutcome
}

object TechHotspotsFeedClient {
    fun evaluateConditionalSync(
        currentEtag: String,
        remoteStatusCode: Int,
        remoteSnapshot: TechHotspotsFeedSnapshot?,
    ): HotspotSyncOutcome {
        if (remoteStatusCode == 304 || (remoteSnapshot != null && remoteSnapshot.etag == currentEtag)) {
            return HotspotSyncOutcome.NotModified
        }
        return if (remoteSnapshot != null) {
            HotspotSyncOutcome.Updated(remoteSnapshot)
        } else {
            HotspotSyncOutcome.NotModified
        }
    }

    fun isSafeExternalUrl(url: String): Boolean = url.startsWith("https://")
}
