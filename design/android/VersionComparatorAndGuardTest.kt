package ink.inkweave.codetree.app

import ink.inkweave.codetree.feature.packs.PackManifestVersionComparator
import ink.inkweave.codetree.feature.terminal.SandboxExecutionTimeoutGuard
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class VersionComparatorAndGuardTest {
    @Test
    fun `semver comparator checks upgrades and app compatibility`() {
        assertTrue(PackManifestVersionComparator.isUpgradeAvailable("0.1.0", "0.2.0"))
        assertFalse(PackManifestVersionComparator.isUpgradeAvailable("1.2.0", "1.2.0"))
        assertTrue(PackManifestVersionComparator.isAppCompatible("0.1.0", "v0.54.0"))
        assertFalse(PackManifestVersionComparator.isAppCompatible("1.0.0", "0.54.0"))
    }

    @Test
    fun `sandbox guard flags timeouts and truncates oversized output`() {
        val huge = "x".repeat(200)
        val res = SandboxExecutionTimeoutGuard.evaluate(
            rawOutput = huge,
            elapsedMs = 4500L,
            timeoutMs = 3000L,
            maxOutputChars = 100
        )
        assertTrue(res.timedOut)
        assertTrue(res.truncated)
        assertEquals(124, res.exitCode)
        assertTrue(res.output.contains("输出已截断"))
    }
}
