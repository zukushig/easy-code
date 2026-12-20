// OpenAI 兼容 AI 助手客户端与显式上下文构造器，对应 feature:ai。
package ink.inkweave.codetree.feature.ai

import ink.inkweave.codetree.core.model.SyntaxExample
import ink.inkweave.codetree.core.model.Topic

data class AiContextSelection(
    val selectedTopics: List<Topic> = emptyList(),
    val selectedExamples: List<SyntaxExample> = emptyList(),
)

data class AiRequestPayload(
    val userPrompt: String,
    val contextBlocks: List<String>,
)

object AiContextBuilder {
    fun build(
        userPrompt: String,
        selection: AiContextSelection,
        locale: String = "zh-CN",
    ): AiRequestPayload {
        val blocks = mutableListOf<String>()
        for (topic in selection.selectedTopics) {
            val title = topic.title[locale] ?: topic.title.values.firstOrNull().orEmpty()
            val summary = topic.summary[locale] ?: topic.summary.values.firstOrNull().orEmpty()
            blocks += "[Topic:${topic.id}] $title - $summary"
        }
        for (ex in selection.selectedExamples) {
            blocks += "[Example:${ex.id}|${ex.language}]\n${ex.code}"
        }
        return AiRequestPayload(userPrompt = userPrompt.trim(), contextBlocks = blocks)
    }
}
