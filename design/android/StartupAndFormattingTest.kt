// 启动阶段编排预算与双语格式化工具单元测试。
package ink.inkweave.codetree.app

import ink.inkweave.codetree.core.designsystem.LocaleFormattingHelper
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class StartupAndFormattingTest {
    @Test
    fun `startup orchestrator isolates main critical tasks within 16ms frame budget`() {
        val plan = AppStartupOrchestrator.buildPlan(
            listOf(
                StartupTaskSpec("di_graph", StartupStage.MAIN_CRITICAL, 6),
                StartupTaskSpec("theme_tokens", StartupStage.MAIN_CRITICAL, 3),
                StartupTaskSpec("fts_warmup", StartupStage.BACKGROUND_WARMUP, 120),
                StartupTaskSpec("pack_audit", StartupStage.BACKGROUND_WARMUP, 80),
            ),
        )
        assertEquals(2, plan.criticalTasks.size)
        assertEquals(2, plan.backgroundTasks.size)
        assertEquals(9, plan.criticalBudgetMillis)
        assertTrue(plan.fitsSingleFrameBudget)
    }

    @Test
    fun `locale formatting helper formats zh-CN and en strings cleanly`() {
        assertEquals("15 分钟", LocaleFormattingHelper.formatMinutes(15, isZhCn = true))
        assertEquals("15 min", LocaleFormattingHelper.formatMinutes(15, isZhCn = false))
        assertEquals("1 topic", LocaleFormattingHelper.formatNodeCount(1, isZhCn = false))
        assertEquals("3 个知识节点", LocaleFormattingHelper.formatNodeCount(3, isZhCn = true))
    }
}
