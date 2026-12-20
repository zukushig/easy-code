package ink.inkweave.codetree.feature.ai

data class GgufHeaderSummary(
    val validMagic: Boolean,
    val formatVersion: Int,
    val aligned32ByteOffset: Long,
)

object GgufHeaderMetadataReader {
    private val GGUF_MAGIC = byteArrayOf('G'.code.toByte(), 'G'.code.toByte(), 'U'.code.toByte(), 'F'.code.toByte())

    fun parseHeaderPrefix(bytes: ByteArray, rawDataOffset: Long = 0L): GgufHeaderSummary {
        val validMagic = bytes.size >= 8 && bytes.copyOfRange(0, 4).contentEquals(GGUF_MAGIC)
        val version = if (bytes.size >= 8) {
            (bytes[4].toInt() and 0xFF) or
                ((bytes[5].toInt() and 0xFF) shl 8) or
                ((bytes[6].toInt() and 0xFF) shl 16) or
                ((bytes[7].toInt() and 0xFF) shl 24)
        } else {
            0
        }
        val aligned = ((rawDataOffset + 31L) / 32L) * 32L
        return GgufHeaderSummary(
            validMagic = validMagic,
            formatVersion = version,
            aligned32ByteOffset = aligned,
        )
    }
}
