package ink.inkweave.codetree.feature.terminal

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class IdeIntelliSenseAndDebugTest {
    @Test
    fun `intellisense ranks local symbols alongside python builtins`() {
        val code = "def binary_search(arr):\n    pass"
        val hits = IdeIntelliSenseProvider.complete("bi", code)
        assertEquals(listOf("binary_search"), hits.map { it.label })
        assertTrue(IdeIntelliSenseProvider.complete("pr", code).any { it.label == "print" })
    }

    @Test
    fun `debug session toggles breakpoints, steps, and resumes cleanly`() {
        var session = IdeDebugSession().toggleBreakpoint(4).toggleBreakpoint(7)
        assertEquals(setOf(4, 7), session.breakpoints)
        session = session.toggleBreakpoint(4)
        assertEquals(setOf(7), session.breakpoints)
        session = session.stepTo(7, listOf(DebugWatchVariable("mid", "3", "int")))
        assertEquals(7, session.pausedLine)
        assertEquals("mid", session.variables.first().name)
        session = session.resume()
        assertNull(session.pausedLine)
    }
}
