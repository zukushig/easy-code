// 交互式测验评分与间隔重复（Spaced Repetition）掌握度计算引擎。
package ink.inkweave.codetree.feature.learn

data class QuizQuestion(
    val id: String,
    val topicId: String,
    val promptZh: String,
    val choices: List<String>,
    val correctIndex: Int,
)

data class QuizSubmission(
    val questionId: String,
    val selectedIndex: Int,
    val elapsedMillis: Long,
)

data class SpacedRepetitionResult(
    val topicId: String,
    val accuracyFraction: Float,
    val mastered: Boolean,
    val nextReviewDays: Int,
    val xpEarned: Int,
)

object TopicQuizEngine {
    fun evaluate(
        topicId: String,
        questions: List<QuizQuestion>,
        submissions: List<QuizSubmission>,
        previousStreakDays: Int,
    ): SpacedRepetitionResult {
        require(questions.isNotEmpty()) { "questions must not be empty" }
        val submissionMap = submissions.associateBy { it.questionId }
        val correctCount = questions.count { q ->
            submissionMap[q.id]?.selectedIndex == q.correctIndex
        }
        val accuracy = correctCount.toFloat() / questions.size.toFloat()
        val mastered = accuracy >= 0.8f
        val nextReviewDays = when {
            accuracy >= 0.95f -> 7 + (previousStreakDays.coerceAtMost(7))
            mastered -> 3
            accuracy >= 0.5f -> 1
            else -> 0
        }
        val xpEarned = correctCount * 20 + if (mastered) 15 else 0
        return SpacedRepetitionResult(
            topicId = topicId,
            accuracyFraction = accuracy,
            mastered = mastered,
            nextReviewDays = nextReviewDays,
            xpEarned = xpEarned,
        )
    }
}
