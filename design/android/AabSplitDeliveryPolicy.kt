package ink.inkweave.codetree.core.common

data class AabSplitCheckResult(
    val withinBudget: Boolean,
    val estimatedSavingRatio: Double,
    val issues: List<String>,
)

object AabSplitDeliveryPolicy {
    fun evaluate(
        baseDownloadMb: Double,
        universalApkMb: Double,
        maxBaseBudgetMb: Double = 25.0,
        enableAbiSplit: Boolean = true,
        enableDensitySplit: Boolean = true,
        enableLanguageSplit: Boolean = true,
    ): AabSplitCheckResult {
        require(baseDownloadMb > 0.0 && universalApkMb > 0.0) { "APK sizes must be positive" }
        val issues = mutableListOf<String>()
        if (baseDownloadMb > maxBaseBudgetMb) {
            issues.add("Base split ($baseDownloadMb MB) exceeds budget ($maxBaseBudgetMb MB)")
        }
        if (!enableAbiSplit) issues.add("ABI split must be enabled")
        if (!enableDensitySplit) issues.add("Density split must be enabled")
        if (!enableLanguageSplit) issues.add("Language split must be enabled")
        val saving = ((universalApkMb - baseDownloadMb) / universalApkMb).coerceAtLeast(0.0)
        return AabSplitCheckResult(
            withinBudget = issues.isEmpty(),
            estimatedSavingRatio = saving,
            issues = issues,
        )
    }
}
