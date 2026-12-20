package ink.inkweave.codetree.core.common

data class R8AuditResult(
    val passed: Boolean,
    val violations: List<String>,
)

object R8MappingPolicyValidator {
    fun validate(
        rules: List<String>,
        enableR8FullMode: Boolean,
        archiveMappingTxt: Boolean,
    ): R8AuditResult {
        val violations = mutableListOf<String>()
        if (!enableR8FullMode) {
            violations.add("R8 full mode must be enabled")
        }
        if (!archiveMappingTxt) {
            violations.add("Release mapping.txt archiving is required")
        }
        for (rule in rules) {
            val trimmed = rule.trim()
            if (trimmed.startsWith("-keep class **") || trimmed.startsWith("-keep class * { *; }")) {
                violations.add("Overly broad -keep rule detected: $trimmed")
            }
        }
        return R8AuditResult(passed = violations.isEmpty(), violations = violations)
    }
}
