// 应用启动阶段编排器：严格隔离主线程关键路径与后台延迟预热任务。
package ink.inkweave.codetree.app

enum class StartupStage {
    MAIN_CRITICAL,
    BACKGROUND_WARMUP,
}

data class StartupTaskSpec(
    val name: String,
    val stage: StartupStage,
    val estimatedMillis: Int,
)

data class StartupPlan(
    val criticalTasks: List<StartupTaskSpec>,
    val backgroundTasks: List<StartupTaskSpec>,
    val criticalBudgetMillis: Int,
    val fitsSingleFrameBudget: Boolean,
)

object AppStartupOrchestrator {
    fun buildPlan(tasks: List<StartupTaskSpec>): StartupPlan {
        val critical = tasks.filter { it.stage == StartupStage.MAIN_CRITICAL }
        val background = tasks.filter { it.stage == StartupStage.BACKGROUND_WARMUP }
        val criticalMs = critical.sumOf { it.estimatedMillis }
        return StartupPlan(
            criticalTasks = critical,
            backgroundTasks = background,
            criticalBudgetMillis = criticalMs,
            fitsSingleFrameBudget = criticalMs <= 16,
        )
    }
}
