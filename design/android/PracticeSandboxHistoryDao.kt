// Room 离线沙盒运行记录实体与自动裁剪历史（保留最近 50 条）DAO。
package ink.inkweave.codetree.core.database

import androidx.room.Dao
import androidx.room.Entity
import androidx.room.Insert
import androidx.room.OnConflictStrategy
import androidx.room.PrimaryKey
import androidx.room.Query
import androidx.room.Transaction
import kotlinx.coroutines.flow.Flow

@Entity(tableName = "sandbox_run_history")
data class SandboxRunHistoryEntity(
    @PrimaryKey val runId: String,
    val exampleId: String,
    val passed: Boolean,
    val stdoutPreview: String,
    val executedAtEpochMillis: Long,
)

@Dao
interface PracticeSandboxHistoryDao {
    @Query("SELECT * FROM sandbox_run_history ORDER BY executedAtEpochMillis DESC LIMIT :limit")
    fun observeRecentRuns(limit: Int = 50): Flow<List<SandboxRunHistoryEntity>>

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun insertRun(entity: SandboxRunHistoryEntity)

    @Query(
        "DELETE FROM sandbox_run_history WHERE runId NOT IN " +
            "(SELECT runId FROM sandbox_run_history ORDER BY executedAtEpochMillis DESC LIMIT :keepCount)",
    )
    suspend fun pruneOlderThan(keepCount: Int = 50)

    @Transaction
    suspend fun recordAndPrune(entity: SandboxRunHistoryEntity, keepCount: Int = 50) {
        insertRun(entity)
        pruneOlderThan(keepCount)
    }
}
