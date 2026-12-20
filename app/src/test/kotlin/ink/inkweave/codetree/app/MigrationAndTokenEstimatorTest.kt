package ink.inkweave.codetree.app

import ink.inkweave.codetree.feature.ai.AiTokenCostEstimator
import ink.inkweave.codetree.feature.packs.OfflinePackMigrationPlan
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class MigrationAndTokenEstimatorTest {
    @Test
    fun `migration plan builds ordered steps and blocks unsupported plugin api`() {
        val ok = OfflinePackMigrationPlan.plan(1, 3, packPluginApiVersion = 1, supportedPluginApiVersion = 1)
        assertTrue(ok.compatible)
        assertEquals(listOf("migrate_v1_to_v2", "migrate_v2_to_v3"), ok.steps)

        val blocked = OfflinePackMigrationPlan.plan(1, 2, packPluginApiVersion = 2, supportedPluginApiVersion = 1)
        assertFalse(blocked.compatible)
    }

    @Test
    fun `token estimator weights CJK denser than ASCII and checks budget`() {
        val small = AiTokenCostEstimator.estimate("Hello Raft", maxBudgetTokens = 50)
        assertTrue(small.withinBudget)
        assertTrue(small.estimatedTokens > 0)

        val over = AiTokenCostEstimator.estimate("玄猫格致".repeat(40), maxBudgetTokens = 20)
        assertFalse(over.withinBudget)
    }
}
