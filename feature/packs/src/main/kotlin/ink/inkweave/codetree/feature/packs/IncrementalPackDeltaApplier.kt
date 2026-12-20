package ink.inkweave.codetree.feature.packs

data class PackDeltaPatch(
    val packId: String,
    val upserts: Map<String, String>,
    val deletes: Set<String>
)

object IncrementalPackDeltaApplier {
    fun apply(baseTopics: Map<String, String>, patch: PackDeltaPatch): Map<String, String> {
        val next = baseTopics.toMutableMap()
        patch.deletes.forEach { next.remove(it) }
        next.putAll(patch.upserts)
        return next
    }
}
