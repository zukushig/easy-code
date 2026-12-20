package ink.inkweave.codetree.core.common

data class CodecBudgetDecision(
    val allowHardware: Boolean,
    val fallbackToSoftware: Boolean,
    val reason: String,
)

object MediaCodecHardwareGuard {
    private val defaultAllowedCodecs = setOf("video/avc", "video/hevc", "audio/mp4a-latm")

    fun evaluate(
        mimeType: String,
        activeInstances: Int,
        maxConcurrentInstances: Int = 2,
        isLowMemory: Boolean = false,
        lastFrameDropMs: Int = 0,
        frameDropThresholdMs: Int = 32,
        allowedCodecs: Set<String> = defaultAllowedCodecs,
    ): CodecBudgetDecision {
        if (mimeType !in allowedCodecs) {
            return CodecBudgetDecision(
                allowHardware = false,
                fallbackToSoftware = true,
                reason = "Unsupported hardware MIME type: $mimeType",
            )
        }
        if (isLowMemory) {
            return CodecBudgetDecision(
                allowHardware = false,
                fallbackToSoftware = true,
                reason = "Low-memory signal active; switching to software fallback",
            )
        }
        if (activeInstances >= maxConcurrentInstances) {
            return CodecBudgetDecision(
                allowHardware = false,
                fallbackToSoftware = true,
                reason = "Concurrent hardware codec limit reached ($activeInstances/$maxConcurrentInstances)",
            )
        }
        if (lastFrameDropMs > frameDropThresholdMs) {
            return CodecBudgetDecision(
                allowHardware = false,
                fallbackToSoftware = true,
                reason = "Frame drop budget exceeded (${lastFrameDropMs}ms > ${frameDropThresholdMs}ms)",
            )
        }
        return CodecBudgetDecision(
            allowHardware = true,
            fallbackToSoftware = false,
            reason = "Hardware codec budget satisfied",
        )
    }
}
