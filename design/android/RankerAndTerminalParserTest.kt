package ink.inkweave.codetree.app

import ink.inkweave.codetree.feature.packs.PackSearchRanker
import ink.inkweave.codetree.feature.packs.SearchablePackItem
import ink.inkweave.codetree.feature.terminal.TerminalCommand
import ink.inkweave.codetree.feature.terminal.TerminalInputCommandParser
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class RankerAndTerminalParserTest {
    @Test
    fun `search ranker prioritizes exact id and installed packs`() {
        val items = listOf(
            SearchablePackItem("algorithms.strings", "字符串算法", "String Algorithms", "algorithms", false),
            SearchablePackItem("sql.databases", "SQL 数据库", "SQL Databases", "databases", true),
            SearchablePackItem("databases.internals", "数据库内核", "Database Internals", "databases", false)
        )
        val matches = PackSearchRanker.rank(items, "sql")
        assertEquals("sql.databases", matches.first().item.packId)
    }

    @Test
    fun `terminal parser blocks network commands offline and parses python inline`() {
        val blocked = TerminalInputCommandParser.parse("curl https://example.com")
        assertTrue(blocked is TerminalCommand.BlockedOffline)

        val inline = TerminalInputCommandParser.parse("python3 -c \"print(42)\"")
        assertEquals(TerminalCommand.RunPythonInline("print(42)"), inline)

        assertEquals(TerminalCommand.ResetSandbox, TerminalInputCommandParser.parse("reset"))
    }
}
