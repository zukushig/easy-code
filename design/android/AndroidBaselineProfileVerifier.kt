package ink.inkweave.codetree.app

object AndroidBaselineProfileVerifier {
    private val requiredPrefixes = listOf(
        "L/ink/inkweave/codetree/app/MainActivity;",
        "L/ink/inkweave/codetree/app/InkWeaveAppShellKt;",
        "L/ink/inkweave/codetree/feature/ui/DesktopIdeWorkspaceScreenKt;"
    )

    fun missingStartupRules(profileText: String): List<String> {
        val normalized = profileText.lines().map { it.trim() }.filter { it.isNotEmpty() && !it.startsWith("#") }
        return requiredPrefixes.filter { prefix ->
            normalized.none { it.replaceFirst(Regex("^[HSP]+"), "").startsWith(prefix) }
        }
    }
}
