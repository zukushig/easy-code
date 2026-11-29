package ink.inkweave.codetree.feature.packs

data class MirrorHealthRecord(
    val mirrorId: String,
    val ewmaLatencyMs: Double,
    val consecutiveFailures: Int,
    val degraded: Boolean
)

class PackMirrorHealthStore(
    private val failureThreshold: Int = 3,
    private val alpha: Double = 0.3
) {
    private val records = linkedMapOf<String, MirrorHealthRecord>()

    fun recordSuccess(mirrorId: String, latencyMs: Int) {
        val safeLat = latencyMs.coerceAtLeast(1).toDouble()
        val prev = records[mirrorId]
        val nextEwma = if (prev == null) {
            safeLat
        } else {
            alpha * safeLat + (1.0 - alpha) * prev.ewmaLatencyMs
        }
        records[mirrorId] = MirrorHealthRecord(
            mirrorId = mirrorId,
            ewmaLatencyMs = nextEwma,
            consecutiveFailures = 0,
            degraded = false
        )
    }

    fun recordFailure(mirrorId: String) {
        val prev = records[mirrorId]
        val nextFailures = (prev?.consecutiveFailures ?: 0) + 1
        records[mirrorId] = MirrorHealthRecord(
            mirrorId = mirrorId,
            ewmaLatencyMs = prev?.ewmaLatencyMs ?: 999.0,
            consecutiveFailures = nextFailures,
            degraded = nextFailures >= failureThreshold.coerceAtLeast(1)
        )
    }

    fun getRecord(mirrorId: String): MirrorHealthRecord? = records[mirrorId]
}
