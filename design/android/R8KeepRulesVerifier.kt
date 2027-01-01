package ink.inkweave.codetree.feature.packs

data class R8RuleCheckResult(
    val passed: Boolean,
    val missingKeepTargets: List<String>,
)

object R8KeepRulesVerifier {
    private val REQUIRED_KEEP_PATTERNS = listOf(
        "ink.inkweave.codetree.**",
        "kotlinx.serialization",
        "${"$"}${"$"}serializer",
    )

    fun verify(proguardRulesText: String): R8RuleCheckResult {
        val missing = REQUIRED_KEEP_PATTERNS.filterNot { pattern ->
            proguardRulesText.contains(pattern)
        }
        return R8RuleCheckResult(
            passed = missing.isEmpty(),
            missingKeepTargets = missing,
        )
    }
}
