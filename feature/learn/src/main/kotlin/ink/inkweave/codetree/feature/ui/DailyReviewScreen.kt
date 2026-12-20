// 每日复习队列页面 Compose 实现：展示逾期统计、预计时长与优先复习卡片。
package ink.inkweave.codetree.feature.ui

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Button
import androidx.compose.material3.Card
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import ink.inkweave.codetree.feature.learn.ReviewQueueSummary

@Composable
fun DailyReviewScreen(
    queue: ReviewQueueSummary,
    todayEpochDay: Long,
    onStartReview: (String) -> Unit,
    modifier: Modifier = Modifier,
) {
    Column(
        modifier = modifier.fillMaxSize().padding(20.dp),
        verticalArrangement = Arrangement.spacedBy(12.dp),
    ) {
        Text("今日待复习（${queue.dueTopics.size}）· 逾期 ${queue.overdueCount} 项")
        Text("预计总耗时：${queue.totalEstimatedMinutes} 分钟")

        if (queue.dueTopics.isEmpty()) {
            Card(modifier = Modifier.fillMaxWidth(), shape = RoundedCornerShape(16.dp)) {
                Text("今日复习已全部清零，墨迹为你点赞。", modifier = Modifier.padding(16.dp))
            }
        } else {
            LazyColumn(verticalArrangement = Arrangement.spacedBy(10.dp)) {
                items(queue.dueTopics, key = { it.topicId }) { item ->
                    val overdueDays = (todayEpochDay - item.dueEpochDay).coerceAtLeast(0L)
                    Card(modifier = Modifier.fillMaxWidth(), shape = RoundedCornerShape(16.dp)) {
                        Row(
                            modifier = Modifier.fillMaxWidth().padding(14.dp),
                            horizontalArrangement = Arrangement.SpaceBetween,
                        ) {
                            Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
                                Text(item.topicTitleZh)
                                Text(if (overdueDays > 0L) "已逾期 $overdueDays 天 · ${item.estimatedMinutes} 分钟" else "今日到期 · ${item.estimatedMinutes} 分钟")
                            }
                            Button(onClick = { onStartReview(item.topicId) }) {
                                Text("开始复习")
                            }
                        }
                    }
                }
            }
        }
    }
}
