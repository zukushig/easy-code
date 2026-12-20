package ink.inkweave.codetree.feature.packs

data class BackupPackEntry(
    val packId: String,
    val version: String,
    val sha256: String
)

object PackBackupArchiveManifest {
    private const val HEADER = "INKWEAVE_BACKUP_V1"

    fun encode(entries: List<BackupPackEntry>): String {
        val lines = mutableListOf(HEADER)
        entries.sortedBy { it.packId }.forEach { entry ->
            lines += "${entry.packId}|${entry.version}|${entry.sha256}"
        }
        return lines.joinToString("\n")
    }

    fun decode(raw: String): List<BackupPackEntry> {
        val lines = raw.lines().map { it.trim() }.filter { it.isNotEmpty() }
        if (lines.firstOrNull() != HEADER) return emptyList()
        return lines.drop(1).mapNotNull { line ->
            val parts = line.split('|')
            if (parts.size != 3 || parts.any { it.isBlank() }) null
            else BackupPackEntry(parts[0], parts[1], parts[2])
        }
    }
}
