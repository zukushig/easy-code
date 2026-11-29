// 间隔重复闪卡翻面复习页面 Compose 实现，支持点击揭晓答案与掌握度自评。
package ink.inkweave.codetree.feature.ui

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.defaultMinSize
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
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import ink.inkweave.codetree.core.designsystem.AccessibilityAndMotionPolicy

data class FlashcardItem(
    val topicId: String,
    val frontPromptZh: String,
    val backSummaryZh: String,
    val backCodeSnippet: String,
)

enum class FlashcardRating {
    AGAIN,
    HARD,
    MASTERED,
}

@Composable
fun TopicFlashcardScreen(
    card: FlashcardItem,
    remainingCount: Int,
    onRate: (String, FlashcardRating) -> Unit,
    modifier: Modifier = Modifier,
) {
    var revealed by remember(card.topicId) { mutableStateOf(false) }

    Column(
        modifier = modifier.fillMaxSize().padding(20.dp),
        verticalArrangement = Arrangement.spacedBy(14.dp),
    ) {
        Text("闪卡复习 · 剩余 $remainingCount 张")

        Card(modifier = Modifier.fillMaxWidth(), shape = RoundedCornerShape(20.dp)) {
            Column(modifier = Modifier.padding(18.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                Text(card.frontPromptZh)
                if (revealed) {
                    Text(card.backSummaryZh)
                    if (card.backCodeSnippet.isNotBlank()) {
                        Text(card.backCodeSnippet)
                    }
                }
            }
        }

        if (!revealed) {
            Button(
                onClick = { revealed = true },
                modifier = Modifier
                    .fillMaxWidth()
                    .defaultMinSize(minHeight = AccessibilityAndMotionPolicy.MIN_TOUCH_TARGET_DP.dp),
            ) {
                Text("点击揭晓解析")
            }
        } else {
            Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                OutlinedButton(
                    onClick = { onRate(card.topicId, FlashcardRating.AGAIN) },
                    modifier = Modifier.weight(1f).defaultMinSize(minHeight = 48.dp),
                ) {
                    Text("生疏")
                }
                OutlinedButton(
                    onClick = { onRate(card.topicId, FlashcardRating.HARD) },
                    modifier = Modifier.weight(1f).defaultMinSize(minHeight = 48.dp),
                ) {
                    Text("模糊")
                }
                Button(
                    onClick = { onRate(card.topicId, FlashcardRating.MASTERED) },
                    modifier = Modifier.weight(1f).defaultMinSize(minHeight = 48.dp),
                ) {
                    Text("掌握")
                }
            }
        }
    }
}
