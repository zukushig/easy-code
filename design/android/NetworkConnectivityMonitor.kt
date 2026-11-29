// 网络状态与流量计费感知同步策略判定器（离线 / 计费蜂窝 / 不计费 Wi-Fi）。
package ink.inkweave.codetree.core.common

enum class ConnectionKind {
    OFFLINE,
    METERED_CELLULAR,
    UNMETERED_WIFI,
}

data class SyncTransferPolicy(
    val allowBackgroundFeedCheck: Boolean,
    val allowLargePackDownload: Boolean,
    val deferralReason: String? = null,
)

object NetworkConnectivityMonitor {
    fun evaluateSyncPolicy(
        connection: ConnectionKind,
        wifiOnlyLargeDownloads: Boolean,
        payloadBytes: Long,
    ): SyncTransferPolicy {
        if (connection == ConnectionKind.OFFLINE) {
            return SyncTransferPolicy(
                allowBackgroundFeedCheck = false,
                allowLargePackDownload = false,
                deferralReason = "Device is offline; local knowledge packs remain active",
            )
        }
        val isLarge = payloadBytes >= 512 * 1024L
        if (connection == ConnectionKind.METERED_CELLULAR && wifiOnlyLargeDownloads && isLarge) {
            return SyncTransferPolicy(
                allowBackgroundFeedCheck = true,
                allowLargePackDownload = false,
                deferralReason = "Large download deferred on metered cellular connection",
            )
        }
        return SyncTransferPolicy(
            allowBackgroundFeedCheck = true,
            allowLargePackDownload = true,
            deferralReason = null,
        )
    }
}
