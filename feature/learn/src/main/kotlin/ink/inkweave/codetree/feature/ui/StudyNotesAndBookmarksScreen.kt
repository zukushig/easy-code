// 个人书签与离线学习笔记页面 Compose 实现。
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
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import ink.inkweave.codetree.core.database.TopicBookmarkEntity

@Composable
fun StudyNotesAndBookmarksScreen(
    bookmarks: List<TopicBookmarkEntity>,
    activeTopicId: String?,
    initialNoteMarkdown: String,
    onSelectTopic: (String) -> Unit,
    onRemoveBookmark: (String) -> Unit,
    onSaveNote: (String, String) -> Unit,
    onExportNotesMarkdown: () -> Unit,
    modifier: Modifier = Modifier,
) {
    var noteDraft by remember(activeTopicId, initialNoteMarkdown) {
        mutableStateOf(initialNoteMarkdown)
    }

    Column(
        modifier = modifier.fillMaxSize().padding(20.dp),
        verticalArrangement = Arrangement.spacedBy(12.dp),
    ) {
        Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
            Text("收藏节点与离线笔记（${bookmarks.size}）")
            OutlinedButton(onClick = onExportNotesMarkdown) {
                Text("导出 Markdown")
            }
        }

        LazyColumn(
            modifier = Modifier.weight(1f),
            verticalArrangement = Arrangement.spacedBy(8.dp),
        ) {
            items(bookmarks, key = { it.topicId }) { item ->
                Card(modifier = Modifier.fillMaxWidth(), shape = RoundedCornerShape(14.dp)) {
                    Row(
                        modifier = Modifier.fillMaxWidth().padding(12.dp),
                        horizontalArrangement = Arrangement.SpaceBetween,
                    ) {
                        Column(verticalArrangement = Arrangement.spacedBy(2.dp)) {
                            Text(item.topicId)
                            Text("所属包：${item.packId}")
                        }
                        Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                            OutlinedButton(onClick = { onSelectTopic(item.topicId) }) {
                                Text("笔记")
                            }
                            OutlinedButton(onClick = { onRemoveBookmark(item.topicId) }) {
                                Text("移除")
                            }
                        }
                    }
                }
            }
        }

        if (activeTopicId != null) {
            OutlinedTextField(
                value = noteDraft,
                onValueChange = { noteDraft = it },
                label = { Text("编辑 $activeTopicId 笔记") },
                modifier = Modifier.fillMaxWidth(),
                minLines = 3,
            )
            Button(
                onClick = { onSaveNote(activeTopicId, noteDraft) },
                modifier = Modifier.fillMaxWidth(),
            ) {
                Text("保存离线笔记")
            }
        }
    }
}
