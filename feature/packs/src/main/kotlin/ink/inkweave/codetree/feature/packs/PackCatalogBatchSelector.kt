package ink.inkweave.codetree.feature.packs

data class SelectablePackItem(
    val packId: String,
    val sizeKb: Int
)

object PackCatalogBatchSelector {
    fun totalSelectedKb(items: List<SelectablePackItem>, selectedIds: Set<String>): Int =
        items.filter { it.packId in selectedIds }.sumOf { it.sizeKb.coerceAtLeast(0) }

    fun toggleSelection(selectedIds: Set<String>, packId: String): Set<String> =
        if (packId in selectedIds) selectedIds - packId else selectedIds + packId
}
