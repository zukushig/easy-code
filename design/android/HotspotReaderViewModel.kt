package ink.inkweave.codetree.app

import ink.inkweave.codetree.core.common.SimHashHotspotDeduplicator
import ink.inkweave.codetree.feature.packs.TechHotspotItem

data class HotspotReaderUiState(
    val selectedCategory: String = "all",
    val items: List<TechHotspotItem> = emptyList(),
    val bookmarkedIds: Set<String> = emptySet(),
    val syncModeLabel: String = "offline-curated",
)

class HotspotReaderViewModel {
    private var state = HotspotReaderUiState()

    fun currentState(): HotspotReaderUiState = state

    fun applyFeed(rawItems: List<TechHotspotItem>, modeLabel: String): HotspotReaderUiState {
        val deduped = mutableListOf<TechHotspotItem>()
        for (candidate in rawItems) {
            val isDup = deduped.any { existing ->
                existing.url == candidate.url ||
                    SimHashHotspotDeduplicator.isNearDuplicate(
                        "${existing.title} ${existing.summary}",
                        "${candidate.title} ${candidate.summary}",
                    )
            }
            if (!isDup) deduped.add(candidate)
        }
        state = state.copy(items = deduped, syncModeLabel = modeLabel)
        return state
    }

    fun selectCategory(category: String): HotspotReaderUiState {
        state = state.copy(selectedCategory = category)
        return state
    }

    fun toggleBookmark(hotspotId: String): HotspotReaderUiState {
        val next = if (hotspotId in state.bookmarkedIds) {
            state.bookmarkedIds - hotspotId
        } else {
            state.bookmarkedIds + hotspotId
        }
        state = state.copy(bookmarkedIds = next)
        return state
    }

    fun visibleItems(): List<TechHotspotItem> =
        if (state.selectedCategory == "all") {
            state.items
        } else {
            state.items.filter { it.category == state.selectedCategory }
        }
}
