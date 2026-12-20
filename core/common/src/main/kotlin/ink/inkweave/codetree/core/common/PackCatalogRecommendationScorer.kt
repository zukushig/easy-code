package ink.inkweave.codetree.core.common

data class PackRecommendationInput(
    val packId: String,
    val domainMatchScore: Float,
    val prerequisiteCoverage: Float,
    val estimatedMinutes: Int
)

object PackCatalogRecommendationScorer {
    fun score(item: PackRecommendationInput): Float {
        val domain = item.domainMatchScore.coerceIn(0f, 1f)
        val prereq = item.prerequisiteCoverage.coerceIn(0f, 1f)
        val lengthPenalty = (item.estimatedMinutes.coerceAtLeast(15) / 180f).coerceAtMost(0.4f)
        return domain * 0.6f + prereq * 0.4f - lengthPenalty * 0.1f
    }

    fun rank(items: List<PackRecommendationInput>): List<PackRecommendationInput> =
        items.sortedWith(compareByDescending<PackRecommendationInput> { score(it) }.thenBy { it.packId })
}
