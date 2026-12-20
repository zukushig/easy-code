package ink.inkweave.codetree.feature.packs

data class HotspotSyncScheduleSpec(
    val uniqueWorkName: String = "codetree_tech_hotspots_sync",
    val repeatIntervalMinutes: Long = 360L,
    val flexIntervalMinutes: Long = 60L,
    val requiresConnectedNetwork: Boolean = true,
    val requiresBatteryNotLow: Boolean = true,
    val initialBackoffSeconds: Long = 30L,
) {
    fun effectiveRepeatMinutes(): Long = repeatIntervalMinutes.coerceAtLeast(15L)

    fun effectiveFlexMinutes(): Long =
        flexIntervalMinutes.coerceIn(5L, effectiveRepeatMinutes())
}

object HotspotSyncWorkScheduler {
    fun defaultSpec(wifiOnly: Boolean = false): HotspotSyncScheduleSpec =
        HotspotSyncScheduleSpec(
            repeatIntervalMinutes = if (wifiOnly) 360L else 720L,
            flexIntervalMinutes = 60L,
            requiresConnectedNetwork = true,
            requiresBatteryNotLow = true,
        )
}
