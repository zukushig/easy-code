package ink.inkweave.codetree.feature.packs

import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.material3.FilterChip
import androidx.compose.material3.FilterChipDefaults
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import ink.inkweave.codetree.core.designsystem.InkWeaveTokens

data class PackCatalogFilterState(
    val selectedDomain: String? = null,
    val installedOnly: Boolean = false,
    val difficulty: String? = null
)

@Composable
fun PackCatalogFilterChipBar(
    domains: List<String>,
    state: PackCatalogFilterState,
    onToggleDomain: (String?) -> Unit,
    onToggleInstalledOnly: (Boolean) -> Unit,
    onToggleDifficulty: (String?) -> Unit,
    modifier: Modifier = Modifier
) {
    Row(
        modifier = modifier
            .fillMaxWidth()
            .horizontalScroll(rememberScrollState())
            .padding(horizontal = 16.dp, vertical = 8.dp),
        horizontalArrangement = Arrangement.spacedBy(8.dp)
    ) {
        FilterChip(
            selected = state.installedOnly,
            onClick = { onToggleInstalledOnly(!state.installedOnly) },
            label = { Text("已离线安装") },
            colors = FilterChipDefaults.filterChipColors(
                selectedContainerColor = InkWeaveTokens.ColorAccentPrimary.copy(alpha = 0.16f),
                selectedLabelColor = InkWeaveTokens.ColorAccentPrimary
            )
        )
        listOf("beginner" to "入门", "intermediate" to "进阶", "advanced" to "深入").forEach { (key, label) ->
            val selected = state.difficulty == key
            FilterChip(
                selected = selected,
                onClick = { onToggleDifficulty(if (selected) null else key) },
                label = { Text(label) }
            )
        }
        domains.forEach { domain ->
            val selected = state.selectedDomain == domain
            FilterChip(
                selected = selected,
                onClick = { onToggleDomain(if (selected) null else domain) },
                label = { Text(domain) }
            )
        }
    }
}
