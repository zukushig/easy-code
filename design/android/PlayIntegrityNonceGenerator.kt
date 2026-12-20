package ink.inkweave.codetree.core.common

import java.security.MessageDigest
import java.security.SecureRandom
import java.util.Base64

object PlayIntegrityNonceGenerator {
    private val secureRandom = SecureRandom()

    fun generate(requestPayload: String, saltBytes: Int = 16): String {
        require(saltBytes >= 16) { "Play Integrity nonce salt must be at least 16 bytes" }
        val salt = ByteArray(saltBytes)
        secureRandom.nextBytes(salt)
        val digest = MessageDigest.getInstance("SHA-256").apply {
            update(requestPayload.toByteArray(Charsets.UTF_8))
            update(salt)
        }.digest()
        val combined = digest + salt
        return Base64.getUrlEncoder().withoutPadding().encodeToString(combined)
    }

    fun isValidFormat(nonce: String): Boolean =
        nonce.length in 16..500 && !nonce.contains('=') && !nonce.contains('+') && !nonce.contains('/')
}
