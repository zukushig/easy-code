package ink.inkweave.codetree.feature.terminal

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class IdeEditorBufferEngineTest {
    @Test
    fun `editor engine supports tab switching, undo, and redo`() {
        val engine = IdeEditorBufferEngine(
            listOf(
                IdeTabBuffer("main.py", "python", "print(1)"),
                IdeTabBuffer("test.py", "python", "assert True")
            )
        )
        engine.updateActiveContent("print(2)")
        assertTrue(engine.activeTab()?.isDirty == true)
        assertEquals("print(1)", engine.undo()?.content)
        assertEquals("print(2)", engine.redo()?.content)
        assertEquals("test.py", engine.openOrSelectTab("test.py")?.path)
    }

    @Test
    fun `cursor position and smart indent compute line, column, and colon indent`() {
        val pos = IdeEditorBufferEngine.computeCursorPosition("def f():\n    pass", 15)
        assertEquals(2, pos.line)
        assertEquals(7, pos.column)
        assertEquals("        ", IdeEditorBufferEngine.smartNewlineIndent("    if ok:"))
    }
}
