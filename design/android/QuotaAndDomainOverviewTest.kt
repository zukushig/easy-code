// 存储配额驱逐策略与难度标签格式化单元测试。
package ink.inkweave.codetree.feature.packs

import ink.inkweave.codetree.core.designsystem.DifficultyLabelFormatter
import ink.inkweave.codetree.core.model.Difficulty
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class QuotaAndDomainOverviewTest {
    @Test
    fun `storage quota manager never evicts core seed and evicts oldest packs first`() {
        val report = OfflineStorageQuotaManager.evaluate(
            installed = listOf(
                PackDiskUsage("core.seed", 600_000L, lastOpenedEpochDay = 1L),
                PackDiskUsage("old.pack", 500_000L, lastOpenedEpochDay = 5L),
                PackDiskUsage("recent.pack", 500_000L, lastOpenedEpochDay = 50L),
            ),
            budgetBytes = 1_100_000L,
        )
        assertTrue(report.overBudget)
        assertFalse("core.seed" in report.suggestedEvictions)
        assertEquals(listOf("old.pack"), report.suggestedEvictions)
    }

    @Test
    fun `difficulty label formatter maps all difficulty levels`() {
        assertEquals("入门", DifficultyLabelFormatter.labelZh(Difficulty.BEGINNER))
        assertEquals("进阶", DifficultyLabelFormatter.labelZh(Difficulty.INTERMEDIATE))
        assertEquals("深入", DifficultyLabelFormatter.labelZh(Difficulty.ADVANCED))
    }
}
