package ink.inkweave.codetree.core.common

import ink.inkweave.codetree.feature.terminal.TerminalOutputLineWrapper
import org.junit.Assert.assertEquals
import org.junit.Test

class CatalogDiffAndWrapperTest {
    @Test
    fun `diff detects added, upgradable, and removed packs`() {
        val result = PackCatalogDiffDetector.diff(
            installedVersions = mapOf("a" to "0.1.0", "b" to "0.1.0", "legacy" to "0.1.0"),
            remoteVersions = mapOf("a" to "0.1.0", "b" to "0.2.0", "new.pack" to "0.1.0")
        )
        assertEquals(listOf("new.pack"), result.newPackIds)
        assertEquals(listOf("b"), result.upgradablePackIds)
        assertEquals(listOf("legacy"), result.removedPackIds)
    }

    @Test
    fun `line wrapper splits long lines at column width`() {
        val wrapped = TerminalOutputLineWrapper.wrap("abcdefghij", maxColumns = 8)
        assertEquals(listOf("abcdefgh", "ij"), wrapped)
    }
}
