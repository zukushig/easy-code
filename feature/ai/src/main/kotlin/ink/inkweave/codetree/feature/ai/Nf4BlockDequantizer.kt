package ink.inkweave.codetree.feature.ai

object Nf4BlockDequantizer {
    private val nf4Codebook = doubleArrayOf(
        -1.0, -0.6961928009986877, -0.5250730514526367, -0.39491748809814453,
        -0.28444138169288635, -0.18477343022823334, -0.09105003625154495, 0.0,
        0.07958029955625534, 0.16093020141124725, 0.24611230194568634, 0.33791524171829224,
        0.44070982933044434, 0.5626170039176941, 0.7229568362236023, 1.0,
    )

    fun dequantizeByte(packedByte: Int, absmaxScale: Double): Pair<Double, Double> {
        val hiIndex = (packedByte ushr 4) and 0x0F
        val loIndex = packedByte and 0x0F
        return (nf4Codebook[hiIndex] * absmaxScale) to (nf4Codebook[loIndex] * absmaxScale)
    }

    fun dequantizeBlock(packedBytes: IntArray, absmaxScale: Double): DoubleArray {
        val out = DoubleArray(packedBytes.size * 2)
        for (i in packedBytes.indices) {
            val (hi, lo) = dequantizeByte(packedBytes[i], absmaxScale)
            out[i * 2] = hi
            out[i * 2 + 1] = lo
        }
        return out
    }
}
