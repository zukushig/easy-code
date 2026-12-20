package ink.inkweave.codetree.core.common

data class InstallOrderResult(
    val orderedPackIds: List<String>,
    val missingDependencies: Set<String>
)

object PackCatalogDependencyTreeBuilder {
    fun resolveInstallOrder(
        targetPackId: String,
        dependenciesMap: Map<String, List<String>>
    ): InstallOrderResult {
        val visited = HashSet<String>()
        val ordered = ArrayList<String>()
        val missing = HashSet<String>()

        fun dfs(id: String) {
            if (!visited.add(id)) return
            val deps = dependenciesMap[id]
            if (deps == null) {
                missing.add(id)
                return
            }
            for (dep in deps) {
                dfs(dep)
            }
            ordered.add(id)
        }

        dfs(targetPackId)
        return InstallOrderResult(ordered, missing)
    }
}
