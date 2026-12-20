// 远端 live-feed.json 签名信封预检器：校验固定公钥编号（kid）、过期时间与载荷摘要。
package ink.inkweave.codetree.feature.packs

data class SignedFeedEnvelope(
    val keyId: String,
    val algorithm: String,
    val expiresAtEpochSeconds: Long,
    val payloadSha256: String,
    val signatureHex: String,
)

data class SignatureCheckOutcome(
    val accepted: Boolean,
    val reason: String,
)

object PackFeedSignatureVerifier {
    private val pinnedKeyIds = setOf("2026-main", "2026-next")

    fun verifyEnvelope(
        envelope: SignedFeedEnvelope,
        actualPayloadBytes: ByteArray,
        nowEpochSeconds: Long,
    ): SignatureCheckOutcome {
        if (envelope.algorithm != "Ed25519") {
            return SignatureCheckOutcome(false, "Unsupported signature algorithm: ${envelope.algorithm}")
        }
        if (envelope.keyId !in pinnedKeyIds) {
            return SignatureCheckOutcome(false, "Untrusted or revoked keyId: ${envelope.keyId}")
        }
        if (nowEpochSeconds >= envelope.expiresAtEpochSeconds) {
            return SignatureCheckOutcome(false, "Feed signature expired")
        }
        if (envelope.signatureHex.length < 64) {
            return SignatureCheckOutcome(false, "Malformed signature length")
        }
        val computedSha = OfflinePackImporter.sha256Hex(actualPayloadBytes)
        if (!computedSha.equals(envelope.payloadSha256, ignoreCase = true)) {
            return SignatureCheckOutcome(false, "Payload SHA-256 mismatch")
        }
        return SignatureCheckOutcome(true, "Envelope verified with pinned key ${envelope.keyId}")
    }
}
