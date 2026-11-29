package ink.inkweave.codetree.app

import ink.inkweave.codetree.core.common.ExportableTopicNote
import ink.inkweave.codetree.core.common.TopicNoteExportFormatter
import ink.inkweave.codetree.feature.packs.PackCatalogSorter
import ink.inkweave.codetree.feature.packs.PackSortOrder
import ink.inkweave.codetree.feature.packs.SortablePackMeta
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class CatalogSortAndNoteExportTest {
    @Test
    fun `catalog sorter orders by smallest size and most topics accurately`() {
        val items = listOf(
            SortablePackMeta("b", topicCount = 6, sizeBytes = 5000L, installed = false),
            SortablePackMeta("a", topicCount = 16, sizeBytes = 12000L, installed = true)
        )
        assertEquals(listOf("b", "a"), PackCatalogSorter.sort(items, PackSortOrder.SMALLEST_SIZE).map { it.packId })
        assertEquals(listOf("a", "b"), PackCatalogSorter.sort(items, PackSortOrder.MOST_TOPICS).map { it.packId })
    }

    @Test
    fun `note export formatter renders markdown with extracted tags and refs`() {
        val md = TopicNoteExportFormatter.formatMarkdown(
            listOf(
                ExportableTopicNote(
                    topicId = "raft.term.vote",
                    topicTitle = "Raft 任期投票",
                    body = "重点 #Consensus 关联 [[raft.log.matching]]",
                    updatedDateIso = "2026-11-29"
                )
            )
        )
        assertTrue(md.contains("## Raft 任期投票 (`raft.term.vote`)"))
        assertTrue(md.contains("#consensus"))
        assertTrue(md.contains("raft.log.matching"))
    }
}
