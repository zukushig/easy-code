package ink.inkweave.codetree.core.common

import ink.inkweave.codetree.feature.terminal.TerminalWorkspacePathValidator
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class DependencyTreeAndPathValidatorTest {
    @Test
    fun `resolveInstallOrder orders dependencies before target and flags missing`() {
        val result = PackCatalogDependencyTreeBuilder.resolveInstallOrder(
            targetPackId = "app",
            dependenciesMap = mapOf(
                "app" to listOf("net", "missing.core"),
                "net" to listOf("base"),
                "base" to emptyList()
            )
        )
        assertEquals(listOf("base", "net", "app"), result.orderedPackIds)
        assertEquals(setOf("missing.core"), result.missingDependencies)
    }

    @Test
    fun `workspace path validator blocks directory traversal and absolute paths`() {
        assertTrue(TerminalWorkspacePathValidator.isWithinWorkspace("scripts/demo.py"))
        assertFalse(TerminalWorkspacePathValidator.isWithinWorkspace("../../etc/passwd"))
        assertFalse(TerminalWorkspacePathValidator.isWithinWorkspace("/root/secret"))
    }
}
