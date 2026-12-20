package ink.inkweave.codetree.core.network

data class WebViewSecurityPolicy(
    val allowFileAccess: Boolean,
    val allowContentAccess: Boolean,
    val mixedContentMode: String,
    val safeBrowsingEnabled: Boolean,
    val allowedOrigins: List<String>,
)

object WebViewSecurityPolicyEnforcer {
    fun isCompliant(policy: WebViewSecurityPolicy): Boolean =
        !policy.allowFileAccess &&
            !policy.allowContentAccess &&
            policy.mixedContentMode == "NEVER_ALLOW" &&
            policy.safeBrowsingEnabled &&
            policy.allowedOrigins.isNotEmpty() &&
            policy.allowedOrigins.all { it.startsWith("https://") }
}
