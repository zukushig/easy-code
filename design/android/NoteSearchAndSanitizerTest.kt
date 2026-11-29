package ink.inkweave.codetree.core.common

import ink.inkweave.codetree.feature.terminal.TerminalEnvironmentSanitizer
import org.junit.Assert.assertEquals
import org.junit.Test

class NoteSearchAndSanitizerTest {
    @Test
    fun `search filters notes by both keyword and tag`() {
        val notes = listOf(
            StudyNoteEntry("n1", "tcp.bbr", "BBR uses BtlBw and RTprop", setOf("network", "core")),
            StudyNoteEntry("n2", "db.wal", "WAL flushes LSN before page", setOf("database"))
        )
        val hits = TopicStudyNoteSearchEngine.search(notes, "btlbw", requiredTag = "NETWORK")
        assertEquals(listOf("n1"), hits.map { it.noteId })
    }

    @Test
    fun `sanitizer strips secret tokens and keeps allowlisted keys`() {
        val clean = TerminalEnvironmentSanitizer.sanitize(
            mapOf("TERM" to "xterm-256color", "OPENAI_API_KEY" to "sk-secret", "HOME" to "/sandbox")
        )
        assertEquals(setOf("TERM", "HOME"), clean.keys)
    }
}
