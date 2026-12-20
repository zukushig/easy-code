package ink.inkweave.codetree.app

import ink.inkweave.codetree.core.data.SavepointTransactionGuard
import ink.inkweave.codetree.feature.ai.DelegateFallbackPolicy
import ink.inkweave.codetree.feature.ai.InferenceDelegate
import ink.inkweave.codetree.feature.ai.InferenceDelegateFallbackPlanner
import ink.inkweave.codetree.feature.learn.HeavyLightPathPlanner
import org.junit.Assert.assertEquals
import org.junit.Test

class DelegateSavepointAndHldTest {
    @Test
    fun delegatePlannerFallsBackOnThermalThrottle() {
        val policy = DelegateFallbackPolicy(
            preferVulkanOrGpu = true,
            allowNnapiFallback = true,
            cpuThreadBudget = 4,
            maxModelMemoryMb = 2048,
            requireThermalThrottleHook = true,
        )
        assertEquals(
            InferenceDelegate.VULKAN_GPU,
            InferenceDelegateFallbackPlanner.selectDelegate(policy, true, true, false, 4096),
        )
        assertEquals(
            InferenceDelegate.CPU_XNNPACK,
            InferenceDelegateFallbackPlanner.selectDelegate(policy, true, true, true, 4096),
        )
    }

    @Test
    fun savepointGuardAlwaysReleasesOnRollback() {
        val rollbackOps = SavepointTransactionGuard.buildStatements("sp_pack_sync", succeeded = false)
        assertEquals(
            listOf("SAVEPOINT sp_pack_sync", "ROLLBACK TO SAVEPOINT sp_pack_sync", "RELEASE SAVEPOINT sp_pack_sync"),
            rollbackOps,
        )
    }

    @Test
    fun heavyLightPlannerComputesLca() {
        val adj = listOf(
            listOf(1, 2),
            listOf(0, 3, 4),
            listOf(0),
            listOf(1),
            listOf(1),
        )
        val planner = HeavyLightPathPlanner(5, adj, root = 0)
        assertEquals(1, planner.lca(3, 4))
        assertEquals(0, planner.lca(3, 2))
    }
}
