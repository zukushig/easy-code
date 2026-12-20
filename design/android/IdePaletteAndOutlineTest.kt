package ink.inkweave.codetree.feature.terminal

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class IdePaletteAndOutlineTest {
    @Test
    fun `command palette matches by id and title`() {
        val hits = IdeCommandPaletteEngine.search("outline")
        assertEquals(listOf("toggle_outline"), hits.map { it.id })
    }

    @Test
    fun `outline parser extracts python and kotlin symbols with 1-based lines`() {
        val symbols = IdeSymbolOutlineParser.parse("class Tree:\n    def search(self):\n        pass")
        assertEquals(2, symbols.size)
        assertEquals("Tree", symbols[0].name)
        assertEquals(2, symbols[1].lineNumber)
    }

    @Test
    fun `split diff flags added and removed lines`() {
        val diff = IdeSplitDiffCalculator.compute("a\nb", "a\nc")
        assertTrue(diff.any { it.kind == DiffLineKind.REMOVED && it.text == "b" })
        assertTrue(diff.any { it.kind == DiffLineKind.ADDED && it.text == "c" })
    }
}
