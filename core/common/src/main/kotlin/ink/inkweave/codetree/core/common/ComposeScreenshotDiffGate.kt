package ink.inkweave.codetree.core.common

data class ScreenshotDiffResult(
    val passed: Boolean,
    val diffRatio: Double,
    val requireOwnerApproval: Boolean,
    val reason: String,
)

object ComposeScreenshotDiffGate {
    fun evaluate(
        diffPixels: Int,
        totalPixels: Int,
        maxDiffRatio: Double = 0.005,
        isGoldenUpdate: Boolean = false,
    ): ScreenshotDiffResult {
        require(totalPixels > 0 && diffPixels in 0..totalPixels) { "Invalid pixel counts" }
        val ratio = diffPixels.toDouble() / totalPixels.toDouble()
        if (isGoldenUpdate) {
            return ScreenshotDiffResult(
                passed = true,
                diffRatio = ratio,
                requireOwnerApproval = true,
                reason = "Golden PNG updated; design owner approval required",
            )
        }
        val ok = ratio <= maxDiffRatio
        return ScreenshotDiffResult(
            passed = ok,
            diffRatio = ratio,
            requireOwnerApproval = false,
            reason = if (ok) "Pixel diff within tolerance" else "Pixel diff exceeded threshold",
        )
    }
}
