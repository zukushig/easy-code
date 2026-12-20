package ink.inkweave.codetree.core.common

data class ForegroundServicePolicy(
    val allowedServiceTypes: Set<String>,
    val dataSyncTimeoutSeconds: Int,
    val requireNotificationChannel: Boolean,
    val stopSelfOnTimeout: Boolean,
    val enforceAndroid14TypeDeclaration: Boolean,
)

object ForegroundServicePolicyGuard {
    fun isCompliant(
        policy: ForegroundServicePolicy,
        requestedType: String,
        requestedTimeoutSeconds: Int,
        hasNotificationChannel: Boolean,
    ): Boolean {
        if (!policy.enforceAndroid14TypeDeclaration) return false
        if (requestedType !in policy.allowedServiceTypes) return false
        if (requestedTimeoutSeconds <= 0 || requestedTimeoutSeconds > policy.dataSyncTimeoutSeconds) return false
        if (policy.requireNotificationChannel && !hasNotificationChannel) return false
        return policy.stopSelfOnTimeout
    }
}
