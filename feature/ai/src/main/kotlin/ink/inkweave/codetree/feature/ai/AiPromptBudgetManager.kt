// AI 助手客户端提示词预算裁剪与敏感凭证脱敏保护器。
package ink.inkweave.codetree.feature.ai

import ink.inkweave.codetree.core.common.DiagnosticExportService

data class PromptBudgetResult(
    val sanitizedPrompt: String,
    val estimatedTokens: Int,
    val wasTruncated: Boolean,
)

object AiPromptBudgetManager {
    fun buildBoundedPrompt(
        userQuestion: String,
        topicSummary: String?,
        codeSnippet: String?,
        maxChars: Int = 2400,
    ): PromptBudgetResult {
        require(maxChars >= 120) { "maxChars must be >= 120" }
        val raw = buildString {
            append("Question: ").append(userQuestion.trim())
            if (!topicSummary.isNullOrBlank()) {
                append("\nSummary: ").append(topicSummary.trim())
            }
            if (!codeSnippet.isNullOrBlank()) {
                append("\nCode:\n").append(codeSnippet.trim())
            }
        }
        val redacted = DiagnosticExportService.redactSecrets(raw)
        val truncated = redacted.length > maxChars
        val finalPrompt = if (truncated) redacted.take(maxChars) else redacted
        val estTokens = (finalPrompt.length + 3) / 4
        return PromptBudgetResult(
            sanitizedPrompt = finalPrompt,
            estimatedTokens = estTokens,
            wasTruncated = truncated,
        )
    }
}
