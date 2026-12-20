package ink.inkweave.codetree.app

data class AbiApkEstimate(
    val abi: String,
    val baseDexAndResMb: Double,
    val nativeLibsMb: Double,
    val offlinePacksMb: Double
) {
    val totalMb: Double get() = baseDexAndResMb + nativeLibsMb + offlinePacksMb
    fun fitsPlayStoreLimit(limitMb: Double = 150.0): Boolean = totalMb <= limitMb
}

object AndroidSplitAbiSizeEstimator {
    fun estimateAll(offlinePacksMb: Double): List<AbiApkEstimate> = listOf(
        AbiApkEstimate("arm64-v8a", 12.4, 9.8, offlinePacksMb),
        AbiApkEstimate("armeabi-v7a", 12.4, 8.6, offlinePacksMb),
        AbiApkEstimate("x86_64", 12.4, 10.5, offlinePacksMb),
        AbiApkEstimate("universal", 12.4, 28.9, offlinePacksMb)
    )
}
