package ink.inkweave.codetree.feature.ui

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

data class DifficultyBucketCount(
    val key: String?,
    val label: String,
    val count: Int
)

@Composable
fun TopicDifficultyFilterChips(
    buckets: List<DifficultyBucketCount>,
    selectedDifficulty: String?,
    onSelect: (String?) -> Unit,
    modifier: Modifier = Modifier
) {
    Row(
        modifier = modifier
            .fillMaxWidth()
            .horizontalScroll(rememberScrollState())
            .padding(horizontal = 16.dp, vertical = 4.dp),
        horizontalArrangement = Arrangement.spacedBy(8.dp)
    ) {
        buckets.forEach { bucket ->
            FilterChip(
                selected = selectedDifficulty == bucket.key,
                onClick = { onSelect(bucket.key) },
                label = { Text("${bucket.label} (${bucket.count})") }
            )
        }
    }
}
