package ink.inkweave.codetree.core.common

data class PackSizeCandidate(
    val packId: String,
    val sizeKb: Int
)

object PackStorageBudgetPlanner {
    fun selectWithinBudget(
        candidates: List<PackSizeCandidate>,
        freeSpaceKb: Int,
        reserveSafetyKb: Int = 5120
    ): List<String> {
        var remaining = (freeSpaceKb - reserveSafetyKb).coerceAtLeast(0)
        val accepted = ArrayList<String>()
        for (item in candidates) {
            val sz = item.sizeKb.coerceAtLeast(0)
            if (sz <= remaining) {
                accepted.add(item.packId)
                remaining -= sz
            }
        }
        return accepted
    }
}
