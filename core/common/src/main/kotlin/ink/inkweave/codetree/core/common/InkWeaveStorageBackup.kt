// 学习进度本地 JSON 备份与 SAF 校验恢复工具。
package ink.inkweave.codetree.core.common

import kotlinx.serialization.Serializable
import kotlinx.serialization.encodeToString
import kotlinx.serialization.json.Json

@Serializable
data class ProgressBackupSnapshot(
    val schemaVersion: Int = 1,
    val masteredTopicIds: List<String>,
    val streakDays: Int,
)

object InkWeaveStorageBackup {
    private val json = Json { prettyPrint = true; ignoreUnknownKeys = true }

    fun exportSnapshot(masteredIds: List<String>, streakDays: Int): String {
        return json.encodeToString(ProgressBackupSnapshot(1, masteredIds.sorted(), streakDays))
    }

    fun importSnapshot(rawJson: String): ProgressBackupSnapshot? {
        return runCatching {
            val snap = json.decodeFromString<ProgressBackupSnapshot>(rawJson)
            snap.takeIf { it.schemaVersion == 1 && it.streakDays >= 0 }
        }.getOrNull()
    }
}
