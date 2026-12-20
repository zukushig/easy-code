package ink.inkweave.codetree.core.common

enum class KeystoreBackend {
    STRONGBOX,
    TEE,
    REJECTED,
}

data class StrongBoxKeyPolicy(
    val preferStrongBoxBacked: Boolean,
    val allowTeeFallback: Boolean,
    val requireUserAuthBiometricStrong: Boolean,
    val invalidateOnNewEnrollment: Boolean,
    val minRsaKeyBits: Int,
)

object StrongBoxKeyPolicyResolver {
    fun resolveBackend(
        policy: StrongBoxKeyPolicy,
        hasStrongBox: Boolean,
        hasTee: Boolean,
        requestedRsaBits: Int,
    ): KeystoreBackend {
        if (!policy.requireUserAuthBiometricStrong || !policy.invalidateOnNewEnrollment) {
            return KeystoreBackend.REJECTED
        }
        if (requestedRsaBits < policy.minRsaKeyBits) {
            return KeystoreBackend.REJECTED
        }
        if (policy.preferStrongBoxBacked && hasStrongBox) {
            return KeystoreBackend.STRONGBOX
        }
        if (policy.allowTeeFallback && hasTee) {
            return KeystoreBackend.TEE
        }
        return KeystoreBackend.REJECTED
    }
}
