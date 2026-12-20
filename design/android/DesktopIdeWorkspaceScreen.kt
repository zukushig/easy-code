package ink.inkweave.codetree.feature.ui

import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Button
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.VerticalDivider
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import ink.inkweave.codetree.feature.terminal.CodeSandboxHighlightEngine
import ink.inkweave.codetree.feature.terminal.IdeEditorBufferEngine
import ink.inkweave.codetree.feature.terminal.IdeTabBuffer

enum class IdeBottomTab { OUTPUT, TERMINAL, PROBLEMS, DIFF }

@Composable
fun DesktopIdeWorkspaceScreen(
    initialFiles: List<IdeTabBuffer>,
    expectedOutput: String,
    actualOutput: String,
    onRunCode: (String, String) -> Unit,
    modifier: Modifier = Modifier
) {
    val engine = remember(initialFiles) { IdeEditorBufferEngine(initialFiles) }
    var activePath by remember { mutableStateOf(engine.activeTab()?.path.orEmpty()) }
    var editorText by remember { mutableStateOf(engine.activeTab()?.content.orEmpty()) }
    var showExplorer by remember { mutableStateOf(true) }
    var bottomTab by remember { mutableStateOf(IdeBottomTab.OUTPUT) }
    val cursor = remember(editorText) { IdeEditorBufferEngine.computeCursorPosition(editorText, editorText.length) }
    val lineNumbers = remember(editorText) { CodeSandboxHighlightEngine.formatWithLineNumbers(editorText).map { it.first } }

    Column(modifier = modifier.fillMaxSize()) {
        // 顶部 PC IDE 工具栏
        Row(
            modifier = Modifier.fillMaxWidth().padding(horizontal = 12.dp, vertical = 6.dp),
            horizontalArrangement = Arrangement.SpaceBetween
        ) {
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                TextButton(onClick = { showExplorer = !showExplorer }) {
                    Text(if (showExplorer) "隐藏文件树" else "显示文件树")
                }
                Text(text = "工作区 / $activePath", style = MaterialTheme.typography.titleSmall)
            }
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                TextButton(onClick = {
                    engine.undo()?.let { editorText = it.content }
                }) { Text("撤销") }
                TextButton(onClick = {
                    engine.redo()?.let { editorText = it.content }
                }) { Text("重做") }
                Button(onClick = { onRunCode(activePath, editorText) }) {
                    Text("▶ 运行 (Ctrl+Enter)")
                }
            }
        }
        HorizontalDivider()

        // 主体三栏：左侧文件树 + 中央多标签编辑区
        Row(modifier = Modifier.weight(1f).fillMaxWidth()) {
            if (showExplorer) {
                Column(
                    modifier = Modifier.width(180.dp).fillMaxHeight().padding(8.dp),
                    verticalArrangement = Arrangement.spacedBy(4.dp)
                ) {
                    Text("EXPLORER", style = MaterialTheme.typography.labelSmall)
                    initialFiles.forEach { file ->
                        val selected = file.path == activePath
                        Surface(
                            tonalElevation = if (selected) 3.dp else 0.dp,
                            modifier = Modifier.fillMaxWidth().clickable {
                                engine.openOrSelectTab(file.path)?.let {
                                    activePath = it.path
                                    editorText = it.content
                                }
                            }
                        ) {
                            Text(
                                text = if (selected) "▸ ${file.path}" else "  ${file.path}",
                                modifier = Modifier.padding(horizontal = 8.dp, vertical = 6.dp)
                            )
                        }
                    }
                }
                VerticalDivider()
            }

            Column(modifier = Modifier.weight(1f).fillMaxHeight()) {
                // 多文件标签页栏
                Row(
                    modifier = Modifier.fillMaxWidth().padding(horizontal = 8.dp, vertical = 4.dp),
                    horizontalArrangement = Arrangement.spacedBy(6.dp)
                ) {
                    initialFiles.forEach { file ->
                        val selected = file.path == activePath
                        TextButton(onClick = {
                            engine.openOrSelectTab(file.path)?.let {
                                activePath = it.path
                                editorText = it.content
                            }
                        }) {
                            Text(if (selected) "[${file.path}]" else file.path)
                        }
                    }
                }
                HorizontalDivider()

                // 快捷符号栏
                IdeQuickSymbolToolbar(
                    onInsertSnippet = { snippet ->
                        val updated = editorText + snippet
                        editorText = updated
                        engine.updateActiveContent(updated)
                    },
                    onRunCode = { onRunCode(activePath, editorText) }
                )

                // 带行号槽的编辑器区域
                Row(modifier = Modifier.weight(1f).fillMaxWidth().padding(8.dp)) {
                    Column(
                        modifier = Modifier.width(36.dp).verticalScroll(rememberScrollState()),
                        verticalArrangement = Arrangement.spacedBy(2.dp)
                    ) {
                        lineNumbers.forEach { ln ->
                            Text(text = ln.toString(), style = MaterialTheme.typography.bodySmall)
                        }
                    }
                    OutlinedTextField(
                        value = editorText,
                        onValueChange = {
                            editorText = it
                            engine.updateActiveContent(it)
                        },
                        modifier = Modifier.weight(1f).fillMaxHeight()
                    )
                }
            }
        }
        HorizontalDivider()

        // 底部集成多面板 (Output / Terminal / Problems / Diff)
        Column(modifier = Modifier.fillMaxWidth().padding(8.dp)) {
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                IdeBottomTab.entries.forEach { tab ->
                    TextButton(onClick = { bottomTab = tab }) {
                        Text(if (bottomTab == tab) "● ${tab.name}" else tab.name)
                    }
                }
            }
            val panelBody = when (bottomTab) {
                IdeBottomTab.OUTPUT -> actualOutput.ifBlank { "等待运行..." }
                IdeBottomTab.TERMINAL -> "$ python3 $activePath\n$actualOutput"
                IdeBottomTab.PROBLEMS -> if (editorText.contains("TODO")) "Warning: 存在待办 TODO 标记" else "0 Errors, 0 Warnings"
                IdeBottomTab.DIFF -> "预期输出: $expectedOutput\n实际输出: $actualOutput"
            }
            Text(text = panelBody, modifier = Modifier.padding(8.dp))
        }
        HorizontalDivider()

        // 底部 PC IDE 状态栏
        Row(
            modifier = Modifier.fillMaxWidth().padding(horizontal = 12.dp, vertical = 4.dp),
            horizontalArrangement = Arrangement.SpaceBetween
        ) {
            Text("Ln ${cursor.line}, Col ${cursor.column} · Spaces: 4 · UTF-8", style = MaterialTheme.typography.labelSmall)
            Text("Sandbox Safe · ${engine.activeTab()?.language ?: "python"}", style = MaterialTheme.typography.labelSmall)
        }
    }
}
