// 词典与知识节点搜索历史管理器：LRU 去重保留最近 15 条并过滤敏感凭据输入。
package ink.inkweave.codetree.feature.dict

import ink.inkweave.codetree.core.common.DiagnosticExportService

class SearchHistoryStore(
    private val maxEntries: Int = 15,
) {
    private val items = ArrayDeque<String>()

    fun recordQuery(rawQuery: String): List<String> {
        val cleaned = rawQuery.trim()
        if (cleaned.isEmpty()) return snapshot()
        if (DiagnosticExportService.redactSecrets(cleaned) != cleaned) {
            return snapshot()
        }
        items.remove(cleaned)
        items.addFirst(cleaned)
        while (items.size > maxEntries) {
            items.removeLast()
        }
        return snapshot()
    }

    fun snapshot(): List<String> = items.toList()

    fun clear() {
        items.clear()
    }
}
