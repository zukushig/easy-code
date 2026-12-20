// 知识节点分享卡片格式化器：生成含 inkweave:// 深链的干净纯文本分享摘要，自动脱敏凭据。
package ink.inkweave.codetree.core.common

data class ShareableTopicCard(
    val topicId: String,
    val titleZh: String,
    val summaryZh: String,
    val shareText: String,
    val deepLinkUri: String,
)

object TopicShareCardFormatter {
    fun format(topicId: String, titleZh: String, summaryZh: String): ShareableTopicCard {
        val cleanTitle = DiagnosticExportService.redactSecrets(titleZh.trim())
        val cleanSummary = DiagnosticExportService.redactSecrets(summaryZh.trim()).take(140)
        val uri = "inkweave://topic/${topicId.trim()}"
        val text = "【玄猫格致 · InkWeave】$cleanTitle\n$cleanSummary\n打开节点：$uri"
        return ShareableTopicCard(
            topicId = topicId,
            titleZh = cleanTitle,
            summaryZh = cleanSummary,
            shareText = text,
            deepLinkUri = uri,
        )
    }
}
