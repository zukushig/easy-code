package ink.inkweave.codetree.core.common

data class MirrorHealthSample(
    val mirrorId: String,
    val rttMs: Int,
    val errorRate: Float
)

object PackMirrorLatencyComparator {
    fun score(sample: MirrorHealthSample): Float {
        val clampedRtt = sample.rttMs.coerceAtLeast(1)
        val clampedErr = sample.errorRate.coerceIn(0.0f, 1.0f)
        return clampedRtt * (1.0f + clampedErr * 4.0f)
    }

    fun rankMirrors(samples: List<MirrorHealthSample>): List<MirrorHealthSample> =
        samples.sortedWith(compareBy<MirrorHealthSample> { score(it) }.thenBy { it.mirrorId })
}
