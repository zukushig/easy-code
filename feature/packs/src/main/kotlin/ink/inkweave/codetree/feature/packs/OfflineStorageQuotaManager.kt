// 离线知识包存储配额管理器：统计磁盘占用并推荐可清理的非核心旧包（永不驱逐 core.seed）。
package ink.inkweave.codetree.feature.packs

data class PackDiskUsage(
    val packId: String,
    val sizeBytes: Long,
    val lastOpenedEpochDay: Long,
)

data class StorageQuotaReport(
    val usedBytes: Long,
    val budgetBytes: Long,
    val overBudget: Boolean,
    val suggestedEvictions: List<String>,
)

object OfflineStorageQuotaManager {
    fun evaluate(
        installed: List<PackDiskUsage>,
        budgetBytes: Long,
    ): StorageQuotaReport {
        require(budgetBytes > 0L) { "budgetBytes must be positive" }
        val totalUsed = installed.sumOf { it.sizeBytes.coerceAtLeast(0L) }
        if (totalUsed <= budgetBytes) {
            return StorageQuotaReport(totalUsed, budgetBytes, overBudget = false, suggestedEvictions = emptyList())
        }

        val candidates = installed
            .filter { it.packId != "core.seed" }
            .sortedWith(compareBy<PackDiskUsage> { it.lastOpenedEpochDay }.thenByDescending { it.sizeBytes })

        var remaining = totalUsed
        val evict = mutableListOf<String>()
        for (item in candidates) {
            if (remaining <= budgetBytes) break
            evict.add(item.packId)
            remaining -= item.sizeBytes
        }
        return StorageQuotaReport(
            usedBytes = totalUsed,
            budgetBytes = budgetBytes,
            overBudget = true,
            suggestedEvictions = evict,
        )
    }
}
