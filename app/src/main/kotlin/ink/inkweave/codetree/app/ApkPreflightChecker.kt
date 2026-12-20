package ink.inkweave.codetree.app

object ApkPreflightChecker {
    val requiredProjectPaths: List<String> = listOf(
        "settings.gradle.kts",
        "build.gradle.kts",
        "gradle/libs.versions.toml",
        "gradle/wrapper/gradle-wrapper.properties",
        "app/build.gradle.kts",
        "app/proguard-rules.pro",
        "app/src/main/AndroidManifest.xml",
        "app/src/main/baseline-prof.txt",
        "app/src/main/res/xml/file_paths.xml",
        "app/src/main/res/xml/network_security_config.xml",
        "app/src/main/assets/catalog-index.json",
        "app/src/main/assets/seed/core.seed/manifest.json"
    )

    fun missingEntries(presentPaths: Set<String>): List<String> {
        return requiredProjectPaths.filter { it !in presentPaths }
    }
}
