package ink.inkweave.codetree.core.common

data class PackFilterTarget(
    val packId: String,
    val domain: String,
    val title: String,
    val installed: Boolean
)

data class PackFilterCriteria(
    val domain: String? = null,
    val installedOnly: Boolean = false,
    val query: String = ""
)

object PackCatalogFilterEvaluator {
    fun filter(items: List<PackFilterTarget>, criteria: PackFilterCriteria): List<PackFilterTarget> {
        val dom = criteria.domain?.trim()?.lowercase()?.takeIf { it.isNotEmpty() }
        val needle = criteria.query.trim().lowercase()
        return items.filter { item ->
            val domOk = dom == null || item.domain.lowercase() == dom
            val instOk = !criteria.installedOnly || item.installed
            val qOk = needle.isEmpty() ||
                item.title.lowercase().contains(needle) ||
                item.packId.lowercase().contains(needle)
            domOk && instOk && qOk
        }
    }
}
