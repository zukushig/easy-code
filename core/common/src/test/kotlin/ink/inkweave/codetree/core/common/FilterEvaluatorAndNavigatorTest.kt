package ink.inkweave.codetree.core.common

import ink.inkweave.codetree.feature.terminal.TerminalCommandHistoryNavigator
import org.junit.Assert.assertEquals
import org.junit.Test

class FilterEvaluatorAndNavigatorTest {
    @Test
    fun `filter combines domain, installed state, and keyword`() {
        val items = listOf(
            PackFilterTarget("ai.lora", "ai", "LoRA微调", installed = true),
            PackFilterTarget("ai.rag", "ai", "RAG检索", installed = false),
            PackFilterTarget("db.wal", "databases", "WAL恢复", installed = true)
        )
        val hits = PackCatalogFilterEvaluator.filter(
            items,
            PackFilterCriteria(domain = "AI", installedOnly = true, query = "lora")
        )
        assertEquals(listOf("ai.lora"), hits.map { it.packId })
    }

    @Test
    fun `history navigator steps up through entries and restores draft on step down`() {
        val nav = TerminalCommandHistoryNavigator(listOf("ls", "pwd"))
        assertEquals("pwd", nav.stepUp("py"))
        assertEquals("ls", nav.stepUp("pwd"))
        assertEquals("pwd", nav.stepDown())
        assertEquals("py", nav.stepDown())
    }
}
