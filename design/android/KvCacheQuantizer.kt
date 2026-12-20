package ink.inkweave.codetree.feature.ai

import kotlin.math.abs
import kotlin.math.roundToInt

data class QuantizedInt8Tensor(
    val data: ByteArray,
    val scale: Float,
)

object KvCacheQuantizer {
    fun quantizeSymmetricInt8(values: FloatArray): QuantizedInt8Tensor {
        require(values.isNotEmpty()) { "values must not be empty" }
        var maxAbs = 0f
        for (v in values) {
            val a = abs(v)
            if (a > maxAbs) maxAbs = a
        }
        val scale = if (maxAbs == 0f) 1f else maxAbs / 127f
        val out = ByteArray(values.size) { idx ->
            (values[idx] / scale).roundToInt().coerceIn(-127, 127).toByte()
        }
        return QuantizedInt8Tensor(data = out, scale = scale)
    }

    fun dequantizeSymmetricInt8(tensor: QuantizedInt8Tensor): FloatArray =
        FloatArray(tensor.data.size) { idx -> tensor.data[idx].toFloat() * tensor.scale }
}
