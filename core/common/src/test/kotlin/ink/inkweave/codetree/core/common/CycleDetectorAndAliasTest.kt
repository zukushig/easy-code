package ink.inkweave.codetree.core.common

import ink.inkweave.codetree.feature.terminal.TerminalCommandAliasResolver
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class CycleDetectorAndAliasTest {
    @Test
    fun `hasCycle detects cyclic pack dependencies and allows DAGs`() {
        assertFalse(PackDependencyCycleDetector.hasCycle(mapOf("a" to listOf("b"), "b" to listOf("c"), "c" to emptyList())))
        assertTrue(PackDependencyCycleDetector.hasCycle(mapOf("a" to listOf("b"), "b" to listOf("a"))))
    }

    @Test
    fun `alias resolver expands short commands while preserving arguments`() {
        assertEquals("python3 -m pytest", TerminalCommandAliasResolver.resolve("py -m pytest"))
        assertEquals("ls -la", TerminalCommandAliasResolver.resolve("ll"))
    }
}
