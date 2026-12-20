// Room 随堂测验作答历史实体与正确率统计 DAO。
package ink.inkweave.codetree.core.database

import androidx.room.Dao
import androidx.room.Entity
import androidx.room.Insert
import androidx.room.OnConflictStrategy
import androidx.room.PrimaryKey
import androidx.room.Query
import kotlinx.coroutines.flow.Flow

@Entity(tableName = "quiz_attempts")
data class QuizAttemptEntity(
    @PrimaryKey val attemptId: String,
    val topicId: String,
    val accuracyFraction: Float,
    val xpEarned: Int,
    val attemptedAtEpochMillis: Long,
)

@Dao
interface TopicQuizHistoryDao {
    @Query("SELECT * FROM quiz_attempts WHERE topicId = :topicId ORDER BY attemptedAtEpochMillis DESC")
    fun observeAttemptsForTopic(topicId: String): Flow<List<QuizAttemptEntity>>

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun insertAttempt(attempt: QuizAttemptEntity)

    @Query("SELECT COUNT(*) FROM quiz_attempts WHERE topicId = :topicId")
    suspend fun countAttempts(topicId: String): Int

    @Query("SELECT AVG(accuracyFraction) FROM quiz_attempts WHERE topicId = :topicId")
    suspend fun averageAccuracy(topicId: String): Float?
}
