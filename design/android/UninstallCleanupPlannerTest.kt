package ink.inkweave.codetree.app

import ink.inkweave.codetree.feature.packs.InstalledPackDeps
import ink.inkweave.codetree.feature.packs.PackUninstallCleanupPlanner
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class UninstallCleanupPlannerTest {
    @Test
    fun `blocks uninstall when depended on by another installed pack unless forced`() {
        val packs = listOf(
            InstalledPackDeps("core.seed", 120_000L, emptyList()),
            InstalledPackDeps("databases.sql", 80_000L, listOf("core.seed"))
        )
        val blocked = PackUninstallCleanupPlanner.plan("core.seed", packs, force = false)
        assertFalse(blocked.allowed)
        assertEquals(listOf("databases.sql"), blocked.blockingPackIds)
        assertEquals(0L, blocked.reclaimedBytes)

        val forced = PackUninstallCleanupPlanner.plan("core.seed", packs, force = true)
        assertTrue(forced.allowed)
        assertEquals(120_000L, forced.reclaimedBytes)
    }
}
