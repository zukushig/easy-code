package ink.inkweave.codetree.core.network

data class TlsPinningConfig(
    val enforceSpkiPinning: Boolean,
    val pinnedHost: String,
    val pins: List<String>,
    val expirationIsoDate: String,
)

object SpkiPinRotationValidator {
    private val spkiPattern = Regex("^sha256/[A-Za-z0-9+/=]{44}$")

    fun isCompliant(config: TlsPinningConfig): Boolean =
        config.enforceSpkiPinning &&
            config.pinnedHost.isNotBlank() &&
            config.pins.distinct().size >= 2 &&
            config.pins.all { spkiPattern.matches(it) } &&
            config.expirationIsoDate >= "2026-12-13"
}
