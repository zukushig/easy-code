package ink.inkweave.codetree.feature.packs

data class MirrorEndpoint(
    val id: String,
    val baseUrl: String,
    val latencyMs: Int,
    val cooldownUntilEpochMs: Long = 0L
)

object PackMirrorFailoverSelector {
    fun selectCandidates(
        mirrors: List<MirrorEndpoint>,
        nowEpochMs: Long
    ): List<MirrorEndpoint> {
        val healthy = mirrors
            .filter { it.cooldownUntilEpochMs <= nowEpochMs }
            .sortedWith(compareBy<MirrorEndpoint> { it.latencyMs }.thenBy { it.id })
        if (healthy.isNotEmpty()) return healthy

        return mirrors.sortedWith(
            compareBy<MirrorEndpoint> { it.cooldownUntilEpochMs }
                .thenBy { it.latencyMs }
                .thenBy { it.id }
        )
    }

    fun markFailed(
        mirror: MirrorEndpoint,
        nowEpochMs: Long,
        cooldownMs: Long = 60_000L
    ): MirrorEndpoint = mirror.copy(cooldownUntilEpochMs = nowEpochMs + cooldownMs.coerceAtLeast(0L))
}
