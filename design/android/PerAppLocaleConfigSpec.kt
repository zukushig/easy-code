package ink.inkweave.codetree.app

object PerAppLocaleConfigSpec {
    fun supportsRequiredLocales(localesXml: String): Boolean {
        return "zh-CN" in localesXml && "en" in localesXml
    }
}
