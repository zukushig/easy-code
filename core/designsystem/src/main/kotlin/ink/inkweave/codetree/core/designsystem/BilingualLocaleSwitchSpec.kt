package ink.inkweave.codetree.core.designsystem

enum class AppLocaleTag(val bcp47: String) {
    ZH_CN("zh-CN"),
    EN("en")
}

object BilingualLocaleSwitchSpec {
    fun resolveTag(raw: String): AppLocaleTag {
        return if (raw.trim().lowercase().startsWith("zh")) AppLocaleTag.ZH_CN else AppLocaleTag.EN
    }
}
