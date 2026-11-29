// 知识包实时同步版本冲突裁决器：保留本地学习进度，原子替换内容数据。
package ink.inkweave.codetree.feature.packs

data class SyncStateSnapshot(
    val packId: String,
    val localVersion: String,
    val localEtag: String,
    val remoteVersion: String,
    val remoteEtag: String,
)

enum class ConflictAction {
    NO_OP,
    APPLY_REMOTE_PRESERVE_PROGRESS,
    REJECT_DOWNGRADE,
}

data class ConflictResolution(
    val packId: String,
    val action: ConflictAction,
    val reason: String,
)

object SyncConflictResolver {
    fun resolve(snapshot: SyncStateSnapshot): ConflictResolution {
        if (snapshot.localEtag == snapshot.remoteEtag) {
            return ConflictResolution(snapshot.packId, ConflictAction.NO_OP, "ETag identical")
        }
        val cmp = compareSemver(snapshot.remoteVersion, snapshot.localVersion)
        return if (cmp < 0) {
            ConflictResolution(
                snapshot.packId,
                ConflictAction.REJECT_DOWNGRADE,
                "Remote ${snapshot.remoteVersion} older than local ${snapshot.localVersion}",
            )
        } else {
            ConflictResolution(
                snapshot.packId,
                ConflictAction.APPLY_REMOTE_PRESERVE_PROGRESS,
                "Upgrade ${snapshot.localVersion} -> ${snapshot.remoteVersion} preserving user mastery",
            )
        }
    }

    internal fun compareSemver(a: String, b: String): Int {
        val pa = a.split('.').map { it.toIntOrNull() ?: 0 }
        val pb = b.split('.').map { it.toIntOrNull() ?: 0 }
        val maxLen = maxOf(pa.size, pb.size)
        for (i in 0 until maxLen) {
            val va = pa.getOrElse(i) { 0 }
            val vb = pb.getOrElse(i) { 0 }
            if (va != vb) return va.compareTo(vb)
        }
        return 0
    }
}
