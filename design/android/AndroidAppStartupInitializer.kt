package ink.inkweave.codetree.app

import ink.inkweave.codetree.core.common.BundledAssetChecksumEntry
import ink.inkweave.codetree.core.common.OfflineAssetChecksumVerifier

data class StartupBootResult(
    val ready: Boolean,
    val failedAssetPaths: List<String>,
    val scheduleBackgroundSync: Boolean,
)

class AndroidAppStartupInitializer(
    private val assetLoader: (String) -> ByteArray?,
) {
    fun initializeOfflineFirst(
        checksumEntries: List<BundledAssetChecksumEntry>,
        networkAvailable: Boolean,
    ): StartupBootResult {
        val failed = OfflineAssetChecksumVerifier.verifyAll(checksumEntries, assetLoader)
        return StartupBootResult(
            ready = failed.isEmpty(),
            failedAssetPaths = failed,
            scheduleBackgroundSync = failed.isEmpty() && networkAvailable,
        )
    }
}
