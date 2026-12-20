// Room 本地数据库实体、FTS 全文检索与迁移骨架，对应 ADR-2026-006。
package ink.inkweave.codetree.core.database

data class TopicEntity(
    val id: String,
    val packId: String,
    val domain: String,
    val difficulty: String,
    val titleJson: String,
    val summaryJson: String,
    val mastered: Boolean = false,
)

data class TermFtsRow(
    val termId: String,
    val displayName: String,
    val aliasesText: String,
    val definitionText: String,
)

object InkWeaveMigrations {
    const val SCHEMA_VERSION = 2

    val MIGRATION_1_2_SQL = listOf(
        "ALTER TABLE topics ADD COLUMN mastered INTEGER NOT NULL DEFAULT 0",
        "CREATE TABLE IF NOT EXISTS pack_snapshots (packId TEXT PRIMARY KEY NOT NULL, version TEXT NOT NULL, etag TEXT NOT NULL)",
    )
}
