// Google Play In-App Updates 与直装渠道双轨更新协调器骨架。
package ink.inkweave.codetree.feature.packs

enum class ReleaseChannel { STABLE, BETA, OFFLINE_ARCHIVE }

data class AppUpdateOffer(
    val channel: ReleaseChannel,
    val versionName: String,
    val versionCode: Int,
    val sha256: String,
    val isPlayManaged: Boolean,
)

interface UpdateCheckTransport {
    suspend fun checkLatest(channel: ReleaseChannel, currentCode: Int): AppUpdateOffer?
}

class PlayInAppUpdateCoordinator(
    private val transport: UpdateCheckTransport,
) {
    suspend fun checkForUpdate(channel: ReleaseChannel, currentCode: Int): AppUpdateOffer? {
        if (channel == ReleaseChannel.OFFLINE_ARCHIVE) return null
        val offer = transport.checkLatest(channel, currentCode) ?: return null
        return offer.takeIf { it.versionCode > currentCode }
    }
}
