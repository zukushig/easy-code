package ink.inkweave.codetree.core.common

data class BenchmarkGateOutcome(
    val passed: Boolean,
    val regressionRatio: Double,
    val message: String,
)

object MacrobenchmarkRegressionGate {
    fun evaluateP90(
        baselineP90Ms: Double,
        currentP90Ms: Double,
        maxAllowedRegressionRatio: Double = 0.10,
    ): BenchmarkGateOutcome {
        require(baselineP90Ms > 0.0 && currentP90Ms > 0.0) { "Latency values must be positive" }
        val deltaRatio = (currentP90Ms - baselineP90Ms) / baselineP90Ms
        val passed = deltaRatio <= maxAllowedRegressionRatio
        val msg = if (passed) {
            "P90 latency within regression budget"
        } else {
            "P90 latency regressed beyond ${(maxAllowedRegressionRatio * 100).toInt()}%"
        }
        return BenchmarkGateOutcome(
            passed = passed,
            regressionRatio = deltaRatio,
            message = msg,
        )
    }
}
