// 学习路径路线图页面 Compose 实现：展示前置解锁状态、剩余学时与下一步推荐节点。
package ink.inkweave.codetree.feature.ui

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Button
import androidx.compose.material3.Card
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import ink.inkweave.codetree.core.model.LearningPath
import ink.inkweave.codetree.core.model.Topic
import ink.inkweave.codetree.feature.learn.PathStepState
import ink.inkweave.codetree.feature.learn.PlannedPathSummary

@Composable
fun LearningPathScreen(
    path: LearningPath,
    summary: PlannedPathSummary,
    topicsById: Map<String, Topic>,
    onOpenTopic: (String) -> Unit,
    modifier: Modifier = Modifier,
) {
    Column(
        modifier = modifier.fillMaxSize().padding(20.dp),
        verticalArrangement = Arrangement.spacedBy(12.dp),
    ) {
        Text(path.title.zhCn)
        Text("${path.summary.zhCn} · 预计剩余 ${summary.remainingMinutes} 分钟")

        summary.nextRecommendedTopicId?.let { nextId ->
            val nextTitle = topicsById[nextId]?.title?.zhCn ?: nextId
            Button(
                onClick = { onOpenTopic(nextId) },
                modifier = Modifier.fillMaxWidth(),
            ) {
                Text("继续下一节：$nextTitle")
            }
        }

        LazyColumn(verticalArrangement = Arrangement.spacedBy(10.dp)) {
            itemsIndexed(path.topicIds) { index, tid ->
                val state = summary.stepStates[tid] ?: PathStepState.LOCKED
                val title = topicsById[tid]?.title?.zhCn ?: tid
                val badge = when (state) {
                    PathStepState.COMPLETED -> "已完成"
                    PathStepState.UNLOCKED -> "已解锁"
                    PathStepState.LOCKED -> "待前置解锁"
                }
                Card(modifier = Modifier.fillMaxWidth(), shape = RoundedCornerShape(16.dp)) {
                    Row(
                        modifier = Modifier.fillMaxWidth().padding(14.dp),
                        horizontalArrangement = Arrangement.SpaceBetween,
                    ) {
                        Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
                            Text("${index + 1}. $title")
                            Text("状态：$badge")
                        }
                        OutlinedButton(
                            onClick = { onOpenTopic(tid) },
                            enabled = state != PathStepState.LOCKED,
                        ) {
                            Text(if (state == PathStepState.COMPLETED) "复习" else "进入")
                        }
                    }
                }
            }
        }
    }
}
