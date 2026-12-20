package ink.inkweave.codetree.core.common

data class StrictModePolicy(
    val detectDiskReadsInDebug: Boolean,
    val detectLeakedClosableObjects: Boolean,
    val detectUnsafeIntentLaunch: Boolean,
    val penaltyLogInDebug: Boolean,
    val allowReleaseBypass: Boolean,
)

object StrictModePolicyConfigurator {
    fun isSafeForBuild(policy: StrictModePolicy, isDebugBuild: Boolean): Boolean =
        if (isDebugBuild) {
            policy.detectDiskReadsInDebug &&
                policy.detectLeakedClosableObjects &&
                policy.detectUnsafeIntentLaunch &&
                policy.penaltyLogInDebug
        } else {
            policy.allowReleaseBypass
        }
}
