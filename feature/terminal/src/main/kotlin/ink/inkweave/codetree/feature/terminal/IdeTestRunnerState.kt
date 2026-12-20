package ink.inkweave.codetree.feature.terminal

enum class TestCaseStatus {
    PENDING,
    RUNNING,
    PASSED,
    FAILED
}

data class IdeTestCaseResult(
    val id: String,
    val name: String,
    val status: TestCaseStatus,
    val durationMs: Long = 0L,
    val message: String = ""
)

data class IdeTestSuiteSummary(
    val total: Int,
    val passed: Int,
    val failed: Int,
    val cases: List<IdeTestCaseResult>
)

object IdeTestRunnerState {
    fun summarize(cases: List<IdeTestCaseResult>): IdeTestSuiteSummary {
        return IdeTestSuiteSummary(
            total = cases.size,
            passed = cases.count { it.status == TestCaseStatus.PASSED },
            failed = cases.count { it.status == TestCaseStatus.FAILED },
            cases = cases
        )
    }

    fun markAllPassed(cases: List<IdeTestCaseResult>, durationMs: Long = 12L): IdeTestSuiteSummary {
        val updated = cases.map { it.copy(status = TestCaseStatus.PASSED, durationMs = durationMs, message = "OK") }
        return summarize(updated)
    }
}
