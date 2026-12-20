package ink.inkweave.codetree.app

data class ApkComponentSizesMb(
    val dexMb: Double,
    val resourcesMb: Double,
    val nativeLibsMb: Double,
    val assetsMb: Double
) {
    fun totalMb(): Double = dexMb + resourcesMb + nativeLibsMb + assetsMb
}

object ApkSizeBudgetAnalyzer {
    fun exceedsLimit(sizes: ApkComponentSizesMb, maxTotalMb: Double = 50.0): Boolean {
        return sizes.totalMb() > maxTotalMb
    }
}
