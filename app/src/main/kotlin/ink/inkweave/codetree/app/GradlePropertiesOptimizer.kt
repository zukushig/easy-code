package ink.inkweave.codetree.app

object GradlePropertiesOptimizer {
    val recommendedProperties: Map<String, String> = linkedMapOf(
        "org.gradle.jvmargs" to "-Xmx4096m -Dfile.encoding=UTF-8",
        "org.gradle.parallel" to "true",
        "org.gradle.configuration-cache" to "true",
        "android.useAndroidX" to "true",
        "android.nonTransitiveRClass" to "true",
        "kotlin.code.style" to "official"
    )

    fun renderPropertiesFile(): String =
        recommendedProperties.entries.joinToString(separator = "\n") { "${it.key}=${it.value}" } + "\n"

    fun hasRequiredFlags(raw: String): Boolean =
        listOf("android.useAndroidX=true", "android.nonTransitiveRClass=true", "org.gradle.configuration-cache=true")
            .all { it in raw }
}
