// Room DAO 与 @Transaction 原子替换接口，对应 ADR-2026-006。
package ink.inkweave.codetree.core.database

import androidx.room.Dao
import androidx.room.Insert
import androidx.room.OnConflictStrategy
import androidx.room.Query
import androidx.room.Transaction
import kotlinx.coroutines.flow.Flow

@Dao
interface TopicDao {
    @Query("SELECT * FROM topics WHERE packId = :packId")
    fun observeByPack(packId: String): Flow<List<TopicEntity>>

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun insertAll(topics: List<TopicEntity>)

    @Query("DELETE FROM topics WHERE packId = :packId")
    suspend fun deleteByPack(packId: String)

    @Transaction
    suspend fun replacePackAtomically(packId: String, topics: List<TopicEntity>) {
        deleteByPack(packId)
        insertAll(topics)
    }
}
