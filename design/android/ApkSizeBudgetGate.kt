package ink.inkweave.codetree.core.common

data class ApkSizeBudgetPolicy(
    val maxBaseDownloadMb: Double,
    val enableR8Minify: Boolean,
    val enableShrinkResources: Boolean,
    val keptResourceLocales: Set<String>,
    val preferVectorAndWebp: Boolean,
)

object ApkSizeBudgetGate {
    fun isWithinBudget(
        policy: ApkSizeBudgetPolicy,
        measuredDownloadMb: Double,
        packagedLocales: Set<String>,
    ): Boolean =
        policy.enableR8Minify &&
            policy.enableShrinkResources &&
            policy.preferVectorAndWebp &&
            measuredDownloadMb in 0.0..policy.maxBaseDownloadMb &&
            packagedLocales.isNotEmpty() &&
            packagedLocales.all { it in policy.keptResourceLocales }
}
