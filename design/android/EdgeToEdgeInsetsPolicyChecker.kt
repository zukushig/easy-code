package ink.inkweave.codetree.core.designsystem

data class EdgeToEdgePolicy(
    val enforceEdgeToEdge: Boolean,
    val enableOnBackInvokedCallback: Boolean,
    val targetSdk: Int,
    val imePaddingEnabled: Boolean,
    val systemBarContrastEnforcement: Boolean,
)

object EdgeToEdgeInsetsPolicyChecker {
    fun isCompliant(policy: EdgeToEdgePolicy): Boolean =
        policy.enforceEdgeToEdge &&
            policy.enableOnBackInvokedCallback &&
            policy.targetSdk >= 35 &&
            policy.imePaddingEnabled &&
            !policy.systemBarContrastEnforcement
}
