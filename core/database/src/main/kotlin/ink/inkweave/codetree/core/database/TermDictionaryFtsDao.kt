// Room @Fts4 术语全文检索实体、DAO 与安全查询归一化工具。
package ink.inkweave.codetree.core.database

import androidx.room.ColumnInfo
import androidx.room.Dao
import androidx.room.Entity
import androidx.room.Fts4
import androidx.room.Query
import kotlinx.coroutines.flow.Flow

@Fts4
@Entity(tableName = "terms_fts")
data class TermFtsEntity(
    @ColumnInfo(name = "termId") val termId: String,
    @ColumnInfo(name = "displayName") val displayName: String,
    @ColumnInfo(name = "aliasesText") val aliasesText: String,
    @ColumnInfo(name = "definitionText") val definitionText: String,
)

@Dao
interface TermDictionaryFtsDao {
    @Query(
        "SELECT termId, displayName, aliasesText, definitionText FROM terms_fts " +
            "WHERE terms_fts MATCH :ftsQuery LIMIT :limit OFFSET :offset",
    )
    fun searchTerms(ftsQuery: String, limit: Int = 30, offset: Int = 0): Flow<List<TermFtsRow>>

    @Query("SELECT COUNT(*) FROM terms_fts WHERE terms_fts MATCH :ftsQuery")
    suspend fun countMatches(ftsQuery: String): Int
}

object FtsQuerySanitizer {
    private val unsafeChars = Regex("""["*():^~\-]""")

    fun sanitize(rawInput: String): String {
        val tokens = rawInput
            .trim()
            .replace(unsafeChars, " ")
            .split(Regex("\\s+"))
            .filter { it.isNotEmpty() }
        if (tokens.isEmpty()) return ""
        return tokens.joinToString(" ") { "$it*" }
    }

    fun computeChunkOffset(pageIndex: Int, pageSize: Int): Int {
        require(pageIndex >= 0) { "pageIndex must be non-negative" }
        require(pageSize in 1..200) { "pageSize must be in 1..200" }
        return pageIndex * pageSize
    }
}
