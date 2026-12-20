// 应用内安全 Deep Link 路由解析器，仅放行 inkweave:// 合法目标并校验标识符字符集。
package ink.inkweave.codetree.app

sealed interface InkWeaveDestination {
    data class Topic(val topicId: String) : InkWeaveDestination
    data class Term(val termId: String) : InkWeaveDestination
    data class Pack(val packId: String) : InkWeaveDestination
    data class LearningPath(val pathId: String) : InkWeaveDestination
}

object DeepLinkRouter {
    private val safeIdRegex = Regex("""^[a-zA-Z0-9._\-]{1,96}$""")

    fun parse(uriString: String): InkWeaveDestination? {
        val trimmed = uriString.trim()
        if (!trimmed.startsWith("inkweave://")) return null
        val rest = trimmed.removePrefix("inkweave://")
        val parts = rest.split('/', limit = 3)
        if (parts.size != 2) return null
        val kind = parts[0]
        val targetId = parts[1]
        if (!safeIdRegex.matches(targetId)) return null

        return when (kind) {
            "topic" -> InkWeaveDestination.Topic(targetId)
            "term" -> InkWeaveDestination.Term(targetId)
            "pack" -> InkWeaveDestination.Pack(targetId)
            "path" -> InkWeaveDestination.LearningPath(targetId)
            else -> null
        }
    }
}
