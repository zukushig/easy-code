package ink.inkweave.codetree.feature.packs

import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.material3.FilterChip
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp

enum class PackSortOrder(val label: String) {
    RECOMMENDED("推荐"),
    MOST_TOPICS("节点最多"),
    SMALLEST_SIZE("体积最小"),
    ALPHABETICAL("名称排序")
}

data class SortablePackMeta(
    val packId: String,
    val topicCount: Int,
    val sizeBytes: Long,
    val installed: Boolean
)

object PackCatalogSorter {
    fun sort(items: List<SortablePackMeta>, order: PackSortOrder): List<SortablePackMeta> =
        when (order) {
            PackSortOrder.RECOMMENDED -> items.sortedWith(
                compareByDescending<SortablePackMeta> { it.installed }
                    .thenByDescending { it.topicCount }
                    .thenBy { it.packId }
            )
            PackSortOrder.MOST_TOPICS -> items.sortedWith(
                compareByDescending<SortablePackMeta> { it.topicCount }.thenBy { it.packId }
            )
            PackSortOrder.SMALLEST_SIZE -> items.sortedWith(
                compareBy<SortablePackMeta> { it.sizeBytes }.thenBy { it.packId }
            )
            PackSortOrder.ALPHABETICAL -> items.sortedBy { it.packId }
        }
}

@Composable
fun PackCatalogSortOrderPicker(
    selectedOrder: PackSortOrder,
    onSelectOrder: (PackSortOrder) -> Unit,
    modifier: Modifier = Modifier
) {
    Row(
        modifier = modifier
            .fillMaxWidth()
            .horizontalScroll(rememberScrollState())
            .padding(horizontal = 16.dp, vertical = 4.dp),
        horizontalArrangement = Arrangement.spacedBy(8.dp)
    ) {
        PackSortOrder.entries.forEach { order ->
            FilterChip(
                selected = selectedOrder == order,
                onClick = { onSelectOrder(order) },
                label = { Text(order.label) }
            )
        }
    }
}
