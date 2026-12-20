package ink.inkweave.codetree.feature.ai

enum class InferenceDelegate {
    VULKAN_GPU,
    NNAPI_NPU,
    CPU_XNNPACK,
}

data class DelegateFallbackPolicy(
    val preferVulkanOrGpu: Boolean,
    val allowNnapiFallback: Boolean,
    val cpuThreadBudget: Int,
    val maxModelMemoryMb: Int,
    val requireThermalThrottleHook: Boolean,
)

object InferenceDelegateFallbackPlanner {
    fun selectDelegate(
        policy: DelegateFallbackPolicy,
        hasVulkanCompute: Boolean,
        hasNnapiDevice: Boolean,
        thermalThrottled: Boolean,
        availableRamMb: Int,
    ): InferenceDelegate {
        if (availableRamMb < policy.maxModelMemoryMb / 2 || (policy.requireThermalThrottleHook && thermalThrottled)) {
            return InferenceDelegate.CPU_XNNPACK
        }
        if (policy.preferVulkanOrGpu && hasVulkanCompute) {
            return InferenceDelegate.VULKAN_GPU
        }
        if (policy.allowNnapiFallback && hasNnapiDevice) {
            return InferenceDelegate.NNAPI_NPU
        }
        return InferenceDelegate.CPU_XNNPACK
    }
}
