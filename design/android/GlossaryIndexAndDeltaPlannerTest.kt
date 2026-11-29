package ink.inkweave.codetree.app

import ink.inkweave.codetree.feature.dict.DictionaryEntry
import ink.inkweave.codetree.feature.dict.OfflineGlossaryIndexBuilder
import ink.inkweave.codetree.feature.packs.PackFeedDeltaPlanner
import ink.inkweave.codetree.feature.packs.PackFileManifestEntry
import org.junit.Assert.assertEquals
import org.junit.Test

class GlossaryIndexAndDeltaPlannerTest {
    @Test
    fun `glossary index resolves bilingual prefix buckets quickly`() {
        val entries = listOf(
            DictionaryEntry("term.kv-cache", "KV Cache", listOf("键值缓存")),
            DictionaryEntry("term.io-uring", "io_uring", listOf("异步环形队列"))
        )
        val index = OfflineGlossaryIndexBuilder.build(entries)
        assertEquals(listOf("term.kv-cache"), index.lookupPrefix("kv").map { it.termId })
        assertEquals(listOf("term.io-uring"), index.lookupPrefix("异步").map { it.termId })
    }

    @Test
    fun `delta planner downloads only changed files and deletes removed ones`() {
        val local = mapOf(
            "content/topics.json" to PackFileManifestEntry("content/topics.json", "aaa", 100),
            "content/legacy.json" to PackFileManifestEntry("content/legacy.json", "bbb", 50)
        )
        val remote = listOf(
            PackFileManifestEntry("content/topics.json", "aaa", 100),
            PackFileManifestEntry("content/examples.json", "ccc", 200)
        )
        val plan = PackFeedDeltaPlanner.plan(local, remote)
        assertEquals(listOf("content/examples.json"), plan.toDownload.map { it.path })
        assertEquals(listOf("content/topics.json"), plan.unchangedPaths)
        assertEquals(listOf("content/legacy.json"), plan.toDeletePaths)
    }
}
