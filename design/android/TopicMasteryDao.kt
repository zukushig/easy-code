// Room 学习掌握度、下次复习日与经验值持久化实体及 DAO。
package ink.inkweave.codetree.core.database

import androidx.room.Dao
import androidx.room.Entity
import androidx.room.Insert
import androidx.room.OnConflictStrategy
import androidx.room.PrimaryKey
import androidx.room.Query
import androidx.room.Transaction
import kotlinx.coroutines.flow.Flow

@Entity(tableName = "topic_mastery")
data class TopicMasteryEntity(
    @PrimaryKey val topicId: String,
    val mastered: Boolean,
    val nextReviewEpochDay: Long,
    val reviewCount: Int,
    val totalXp: Int,
)

@Dao
interface TopicMasteryDao {
    @Query("SELECT * FROM topic_mastery ORDER BY nextReviewEpochDay ASC")
    fun observeAllMastery(): Flow<List<TopicMasteryEntity>>

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun upsert(entity: TopicMasteryEntity)

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun upsertAll(entities: List<TopicMasteryEntity>)

    @Query("DELETE FROM topic_mastery")
    suspend fun clearAll()

    @Transaction
    suspend fun restoreFromBackup(entities: List<TopicMasteryEntity>) {
        clearAll()
        upsertAll(entities)
    }
}
