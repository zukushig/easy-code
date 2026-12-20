package ink.inkweave.codetree.app

sealed interface DeepLinkDestination {
    data class TopicDetail(val topicId: String) : DeepLinkDestination
    data class IdeFile(val fileName: String) : DeepLinkDestination
    data object Home : DeepLinkDestination
}

object AndroidDeepLinkRouter {
    fun resolve(uri: String): DeepLinkDestination {
        val trimmed = uri.trim()
        return when {
            trimmed.startsWith("codetree://topic/") -> {
                val id = trimmed.removePrefix("codetree://topic/").substringBefore("?").trim()
                if (id.isNotEmpty()) DeepLinkDestination.TopicDetail(id) else DeepLinkDestination.Home
            }
            trimmed.startsWith("codetree://ide?file=") -> {
                val file = trimmed.removePrefix("codetree://ide?file=").substringBefore("&").trim()
                if (file.isNotEmpty()) DeepLinkDestination.IdeFile(file) else DeepLinkDestination.Home
            }
            else -> DeepLinkDestination.Home
        }
    }
}
