package ink.inkweave.codetree.app

import ink.inkweave.codetree.feature.learn.HotspotTopicMatcher
import ink.inkweave.codetree.feature.learn.PackIndexSummary
import ink.inkweave.codetree.feature.packs.HotspotSyncOutcome
import ink.inkweave.codetree.feature.packs.TechHotspotItem
import ink.inkweave.codetree.feature.packs.TechHotspotsFeedClient
import ink.inkweave.codetree.feature.packs.TechHotspotsFeedSnapshot
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class TechHotspotsAndMatcherTest {
    @Test
    fun matchesHotspotsToPacksAndEvaluatesConditionalSync() {
        val item = TechHotspotItem(
            id = "hotspot-sqlite-fts5",
            title = "SQLite FTS5 & JSONB On-Device Search",
            source = "SQLite News",
            category = "databases",
            publishedAt = "2026-12-12T08:00:00Z",
            url = "https://www.sqlite.org/jsonb.html",
            summary = "Fast offline search using SQLite FTS5 BM25 and WAL checkpoints.",
            tags = listOf("sqlite", "fts5", "wal"),
            matchedPackIds = emptyList(),
        )
        val catalog = listOf(
            PackIndexSummary("databases.sqlite-fts5-ranking", "SQLite FTS5 Ranking", "databases"),
            PackIndexSummary("algorithms.mo-algorithm-offline-queries", "Mo's Algorithm", "algorithms"),
        )
        val matched = HotspotTopicMatcher.matchTopPacks(item, catalog)
        assertEquals(listOf("databases.sqlite-fts5-ranking"), matched)
        assertTrue(TechHotspotsFeedClient.isSafeExternalUrl(item.url))
        assertFalse(TechHotspotsFeedClient.isSafeExternalUrl("http://insecure.example.com"))

        val snap = TechHotspotsFeedSnapshot(1, "offline-curated", "etag-v220", 3600, listOf(item))
        assertTrue(TechHotspotsFeedClient.evaluateConditionalSync("etag-v220", 304, null) is HotspotSyncOutcome.NotModified)
        val updated = TechHotspotsFeedClient.evaluateConditionalSync("old-etag", 200, snap)
        assertTrue(updated is HotspotSyncOutcome.Updated)
    }
}
