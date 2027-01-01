package ink.inkweave.codetree.feature.terminal

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class IdeDiagnosticsAndSearchTest {
    @Test
    fun detectsAndFixesLintDiagnostics() {
        val code = "def f(x):\n    if x == None:   \n        return 0"
        val issues = IdeDiagnosticsLinter.analyze("main.py", code)
        assertEquals(2, issues.size)
        val fixed = IdeDiagnosticsLinter.quickFix(code)
        assertTrue("is None" in fixed)
        assertTrue(IdeDiagnosticsLinter.analyze("main.py", fixed).isEmpty())
    }

    @Test
    fun searchesAndReplacesAcrossWorkspace() {
        val files = mapOf(
            "main.py" to "def binary_search(arr):\n    return 0",
            "test_main.py" to "assert binary_search([1]) == 0"
        )
        val hits = IdeGlobalSearchEngine.search(files, "binary_search")
        assertEquals(2, hits.size)
        val replaced = IdeGlobalSearchEngine.replaceAll(files, "binary_search", "bsearch")
        assertTrue("bsearch" in replaced.getValue("test_main.py"))
    }
}
