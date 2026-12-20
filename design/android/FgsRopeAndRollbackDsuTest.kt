package ink.inkweave.codetree.app

import ink.inkweave.codetree.core.common.ForegroundServicePolicy
import ink.inkweave.codetree.core.common.ForegroundServicePolicyGuard
import ink.inkweave.codetree.feature.ai.RopeFrequencyCacheBuilder
import ink.inkweave.codetree.feature.learn.RollbackDsuDependencyChecker
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class FgsRopeAndRollbackDsuTest {
    @Test
    fun foregroundServicePolicyEnforcesTypeAndTimeout() {
        val policy = ForegroundServicePolicy(
            allowedServiceTypes = setOf("dataSync"),
            dataSyncTimeoutSeconds = 300,
            requireNotificationChannel = true,
            stopSelfOnTimeout = true,
            enforceAndroid14TypeDeclaration = true,
        )
        assertTrue(ForegroundServicePolicyGuard.isCompliant(policy, "dataSync", 180, hasNotificationChannel = true))
        assertFalse(ForegroundServicePolicyGuard.isCompliant(policy, "location", 180, hasNotificationChannel = true))
        assertFalse(ForegroundServicePolicyGuard.isCompliant(policy, "dataSync", 600, hasNotificationChannel = true))
    }

    @Test
    fun ropeCacheGeneratesUnitCirclePairs() {
        val table = RopeFrequencyCacheBuilder.buildTable(headDim = 4, maxSeqLen = 2)
        assertEquals(4, table.size)
        assertEquals(1.0, table[0].cosVal, 1e-6)
        assertEquals(0.0, table[0].sinVal, 1e-6)
    }

    @Test
    fun rollbackDsuRestoresComponentCount() {
        val dsu = RollbackDsuDependencyChecker(4)
        assertTrue(dsu.union(0, 1))
        val snap = dsu.snapshot()
        assertTrue(dsu.union(2, 3))
        assertTrue(dsu.union(1, 2))
        assertEquals(1, dsu.componentCount)
        dsu.rollbackTo(snap)
        assertEquals(3, dsu.componentCount)
    }
}
