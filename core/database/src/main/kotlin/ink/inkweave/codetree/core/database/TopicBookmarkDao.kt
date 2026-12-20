// Room 本地书签与个人学习笔记实体及 DAO，支持离线收藏与备注持久化。
package ink.inkweave.codetree.core.database

import androidx.room.Dao
import androidx.room.Entity
import androidx.room.Insert
import androidx.room.OnConflictStrategy
import androidx.room.PrimaryKey
import androidx.room.Query
import kotlinx.coroutines.flow.Flow

@Entity(tableName = "topic_bookmarks")
data class TopicBookmarkEntity(
    @PrimaryKey val topicId: String,
    val packId: String,
    val bookmarkedAtEpochMillis: Long,
)

@Entity(tableName = "topic_notes")
data class TopicNoteEntity(
    @PrimaryKey val topicId: String,
    val markdownBody: String,
    val updatedAtEpochMillis: Long,
)

@Dao
interface TopicBookmarkDao {
    @Query("SELECT * FROM topic_bookmarks ORDER BY bookmarkedAtEpochMillis DESC")
    fun observeBookmarks(): Flow<List<TopicBookmarkEntity>>

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun upsertBookmark(entity: TopicBookmarkEntity)

    @Query("DELETE FROM topic_bookmarks WHERE topicId = :topicId")
    suspend fun removeBookmark(topicId: String)

    @Query("SELECT * FROM topic_notes WHERE topicId = :topicId LIMIT 1")
    fun observeNote(topicId: String): Flow<TopicNoteEntity?>

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun upsertNote(note: TopicNoteEntity)
}
