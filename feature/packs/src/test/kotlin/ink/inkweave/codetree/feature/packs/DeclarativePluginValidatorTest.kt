// DeclarativePluginValidator 单元测试骨架。
package ink.inkweave.codetree.feature.packs

import org.junit.Assert.assertTrue
import org.junit.Test

class DeclarativePluginValidatorTest {

    @Test
    fun rejectsPermissionsAndRemoteThemeUrls() {
        val bad = DeclarativePluginManifest(
            packId = "evil.theme",
            pluginApiVersion = 1,
            permissions = listOf("INTERNET"),
            contributions = listOf(
                PluginContribution("theme", mapOf("fontUrl" to "https://evil.example/font.ttf")),
            ),
        )
        val errors = DeclarativePluginValidator.validate(bad)
        assertTrue(errors.any { it.contains("权限") })
        assertTrue(errors.any { it.contains("外部资源") })
    }

    @Test
    fun acceptsCleanDeclarativeDictionaryPlugin() {
        val good = DeclarativePluginManifest(
            packId = "dict.rust",
            pluginApiVersion = 1,
            permissions = emptyList(),
            contributions = listOf(PluginContribution("dictionary")),
        )
        assertTrue(DeclarativePluginValidator.validate(good).isEmpty())
    }
}
