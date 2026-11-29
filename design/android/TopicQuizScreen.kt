// 交互式测验页面 Compose 实现：题干展示、选项卡片、掌握度与复习周期反馈。
package ink.inkweave.codetree.feature.ui

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Button
import androidx.compose.material3.Card
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateMapOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import ink.inkweave.codetree.feature.learn.QuizQuestion
import ink.inkweave.codetree.feature.learn.QuizSubmission
import ink.inkweave.codetree.feature.learn.SpacedRepetitionResult
import ink.inkweave.codetree.feature.learn.TopicQuizEngine

@Composable
fun TopicQuizScreen(
    topicId: String,
    topicTitleZh: String,
    questions: List<QuizQuestion>,
    previousStreakDays: Int,
    onQuizCompleted: (SpacedRepetitionResult) -> Unit,
    modifier: Modifier = Modifier,
) {
    val selectedAnswers = remember(topicId) { mutableStateMapOf<String, Int>() }
    var result by remember(topicId) { mutableStateOf<SpacedRepetitionResult?>(null) }

    Column(
        modifier = modifier.fillMaxSize().padding(20.dp),
        verticalArrangement = Arrangement.spacedBy(12.dp),
    ) {
        Text("随堂测验：$topicTitleZh（${questions.size} 题）")

        questions.forEachIndexed { idx, q ->
            Card(modifier = Modifier.fillMaxWidth(), shape = RoundedCornerShape(16.dp)) {
                Column(modifier = Modifier.padding(14.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    Text("${idx + 1}. ${q.promptZh}")
                    q.choices.forEachIndexed { choiceIdx, label ->
                        val isSelected = selectedAnswers[q.id] == choiceIdx
                        OutlinedButton(
                            onClick = { selectedAnswers[q.id] = choiceIdx },
                            modifier = Modifier.fillMaxWidth(),
                        ) {
                            Text(if (isSelected) "● $label" else "○ $label")
                        }
                    }
                }
            }
        }

        Button(
            onClick = {
                val submissions = questions.map { q ->
                    QuizSubmission(
                        questionId = q.id,
                        selectedIndex = selectedAnswers[q.id] ?: -1,
                        elapsedMillis = 1500L,
                    )
                }
                val evaluated = TopicQuizEngine.evaluate(
                    topicId = topicId,
                    questions = questions,
                    submissions = submissions,
                    previousStreakDays = previousStreakDays,
                )
                result = evaluated
                onQuizCompleted(evaluated)
            },
            enabled = questions.isNotEmpty() && selectedAnswers.size == questions.size,
            modifier = Modifier.fillMaxWidth(),
        ) {
            Text("提交测验")
        }

        result?.let { r ->
            Card(modifier = Modifier.fillMaxWidth(), shape = RoundedCornerShape(16.dp)) {
                Row(
                    modifier = Modifier.fillMaxWidth().padding(14.dp),
                    horizontalArrangement = Arrangement.SpaceBetween,
                ) {
                    Text(if (r.mastered) "已掌握 · +${r.xpEarned} XP" else "待巩固 · +${r.xpEarned} XP")
                    Text("下次复习：${r.nextReviewDays} 天后")
                }
            }
        }
    }
}
