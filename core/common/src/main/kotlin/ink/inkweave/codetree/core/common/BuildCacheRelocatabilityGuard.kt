package ink.inkweave.codetree.core.common

data class CacheRelocatabilityCheck(
    val isCacheable: Boolean,
    val allowRemotePush: Boolean,
    val issues: List<String>,
)

object BuildCacheRelocatabilityGuard {
    fun evaluate(
        pathSensitivity: String,
        isCiEnvironment: Boolean,
        reproducibleArchives: Boolean,
        hasAbsolutePathsInBuildConfig: Boolean = false,
    ): CacheRelocatabilityCheck {
        val issues = mutableListOf<String>()
        if (pathSensitivity != "RELATIVE") {
            issues.add("PathSensitivity must be RELATIVE (got $pathSensitivity)")
        }
        if (!reproducibleArchives) {
            issues.add("Reproducible file order and timestamps must be enabled")
        }
        if (hasAbsolutePathsInBuildConfig) {
            issues.add("BuildConfig must not embed host-specific absolute paths")
        }
        return CacheRelocatabilityCheck(
            isCacheable = issues.isEmpty(),
            allowRemotePush = issues.isEmpty() && isCiEnvironment,
            issues = issues,
        )
    }
}
