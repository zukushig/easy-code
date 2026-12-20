package ink.inkweave.codetree.app

import ink.inkweave.codetree.core.common.SimHashHotspotDeduplicator
import ink.inkweave.codetree.feature.packs.HotspotSyncScheduleSpec
import ink.inkweave.codetree.feature.packs.HotspotSyncWorkScheduler
import ink.inkweave.codetree.feature.packs.TechHotspotItem
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class HotspotSyncAndDedupTest {
    @Test
    fun schedulesPeriodicSyncDeduplicatesNearIdenticalNewsAndTogglesBookmarks() {
        val clamped = HotspotSyncScheduleSpec(repeatIntervalMinutes = 5L, flexIntervalMinutes = 2L)
        assertEquals(15L, clamped.effectiveRepeatMinutes())
        assertEquals(5L, clamped.effectiveFlexMinutes())
        assertEquals(360L, HotspotSyncWorkScheduler.defaultSpec(wifiOnly = true).effectiveRepeatMinutes())

        val textA = "Android 15 16KB page size alignment guide for native shared libraries"
        val textB = "Android 15 16KB page size alignment guide for native shared libraries"
        assertTrue(SimHashHotspotDeduplicator.isNearDuplicate(textA, textB))

        val vm = HotspotReaderViewModel()
        val item1 = TechHotspotItem("h1", "Android 16KB Page Size", "Android Blog", "systems", "2026-12-12", "https://a.dev/1", "16KB alignment for native so libraries", listOf("android"), listOf("devtools.android-16kb-ndk"))
        val item2 = item1.copy(id = "h2", url = "https://a.dev/1")
        val item3 = TechHotspotItem("h3", "SQLite JSONB Binary", "SQLite", "databases", "2026-12-11", "https://sqlite.org/jsonb.html", "Binary JSONB format in SQLite 3.45", listOf("sqlite"), listOf("databases.sqlite-jsonb-binary"))
        vm.applyFeed(listOf(item1, item2, item3), "live-rss")
        assertEquals(2, vm.currentState().items.size)

        vm.selectCategory("databases")
        assertEquals(listOf("h3"), vm.visibleItems().map { it.id })
        vm.toggleBookmark("h3")
        assertTrue("h3" in vm.currentState().bookmarkedIds)
    }
}
