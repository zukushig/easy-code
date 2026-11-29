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

enum class BookmarkFilterTab(val label: String) {
    ALL("全部收藏"),
    WITH_NOTES("含笔记"),
    DUE_REVIEW("待复习")
}

@Composable
fun TopicBookmarkFilterBar(
    selectedTab: BookmarkFilterTab,
    counts: Map<BookmarkFilterTab, Int>,
    onSelectTab: (BookmarkFilterTab) -> Unit,
    modifier: Modifier = Modifier
) {
    Row(
        modifier = modifier
            .fillMaxWidth()
            .horizontalScroll(rememberScrollState())
            .padding(horizontal = 16.dp, vertical = 6.dp),
        horizontalArrangement = Arrangement.spacedBy(8.dp)
    ) {
        BookmarkFilterTab.entries.forEach { tab ->
            val cnt = counts[tab] ?: 0
            FilterChip(
                selected = selectedTab == tab,
                onClick = { onSelectTab(tab) },
                label = { Text("${tab.label} ($cnt)") }
            )
        }
    }
}
