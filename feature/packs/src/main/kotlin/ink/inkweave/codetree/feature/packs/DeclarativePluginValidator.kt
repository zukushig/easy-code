// 声明式插件安全门禁校验器，对应 docs/05-DATA-CONTENT-PLUGIN.md 与 docs/07-SECURITY-RELEASE.md。
package ink.inkweave.codetree.feature.packs

data class PluginContribution(
    val type: String,
    val payload: Map<String, String> = emptyMap(),
)

data class DeclarativePluginManifest(
    val packId: String,
    val pluginApiVersion: Int,
    val permissions: List<String>,
    val contributions: List<PluginContribution>,
)

object DeclarativePluginValidator {
    private val allowedContribTypes = setOf("content", "dictionary", "syntax", "theme")
    private val forbiddenThemeValues = listOf("http://", "https://", "linearGradient", "radialGradient", "<script")

    fun validate(manifest: DeclarativePluginManifest, supportedApiVersion: Int = 1): List<String> {
        val errors = mutableListOf<String>()
        if (manifest.pluginApiVersion > supportedApiVersion) {
            errors += "插件 API 版本过高：${manifest.pluginApiVersion} > $supportedApiVersion"
        }
        if (manifest.permissions.isNotEmpty()) {
            errors += "P0 安全策略禁止声明额外权限：${manifest.permissions}"
        }
        for (contrib in manifest.contributions) {
            if (contrib.type !in allowedContribTypes) {
                errors += "不支持的插件贡献类型：${contrib.type}"
            }
            if (contrib.type == "theme") {
                for ((k, v) in contrib.payload) {
                    if (forbiddenThemeValues.any { v.contains(it, ignoreCase = true) }) {
                        errors += "主题插件禁止注入外部资源或渐变：$k=$v"
                    }
                }
            }
        }
        return errors
    }
}
