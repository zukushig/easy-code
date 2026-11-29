package ink.inkweave.codetree.core.common

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class NoteTagExtractorTest {
    @Test
    fun `extracts deduplicated hashtags and wiki topic references`() {
        val note = "复习 #Raft #raft 与 [[raft.term.vote]]，关联 [[tx.mvcc.snapshot]] 和 #MVCC"
        val res = TopicNoteTagExtractor.extract(note)
        assertEquals(listOf("raft", "mvcc"), res.tags)
        assertEquals(listOf("raft.term.vote", "tx.mvcc.snapshot"), res.topicRefs)
    }

    @Test
    fun `blank note returns empty collections`() {
        val res = TopicNoteTagExtractor.extract("   \n ")
        assertTrue(res.tags.isEmpty())
        assertTrue(res.topicRefs.isEmpty())
    }
}
