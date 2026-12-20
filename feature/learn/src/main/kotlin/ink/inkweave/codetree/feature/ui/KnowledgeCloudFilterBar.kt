// 知识云域筛选栏与掌握度过滤 Compose 组件。
package ink.inkweave.codetree.feature.ui

import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.material3.FilterChip
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp

data class CloudFilterState(
    val query: String = "",
    val selectedDomain: String? = null,
    val hideMastered: Boolean = false,
)

@Composable
fun KnowledgeCloudFilterBar(
    domains: List<String>,
    state: CloudFilterState,
    onStateChange: (CloudFilterState) -> Unit,
    modifier: Modifier = Modifier,
) {
    Column(
        modifier = modifier.fillMaxWidth().padding(horizontal = 16.dp, vertical = 8.dp),
        verticalArrangement = Arrangement.spacedBy(8.dp),
    ) {
        OutlinedTextField(
            value = state.query,
            onValueChange = { onStateChange(state.copy(query = it)) },
            placeholder = { Text("筛选知识节点或领域…") },
            singleLine = true,
            modifier = Modifier.fillMaxWidth(),
        )
        Row(
            modifier = Modifier.fillMaxWidth().horizontalScroll(rememberScrollState()),
            horizontalArrangement = Arrangement.spacedBy(8.dp),
        ) {
            FilterChip(
                selected = state.selectedDomain == null,
                onClick = { onStateChange(state.copy(selectedDomain = null)) },
                label = { Text("全部领域") },
            )
            domains.forEach { domain ->
                FilterChip(
                    selected = state.selectedDomain == domain,
                    onClick = {
                        val next = if (state.selectedDomain == domain) null else domain
                        onStateChange(state.copy(selectedDomain = next))
                    },
                    label = { Text(domain) },
                )
            }
            FilterChip(
                selected = state.hideMastered,
                onClick = { onStateChange(state.copy(hideMastered = !state.hideMastered)) },
                label = { Text("仅看未掌握") },
            )
        }
    }
}
