// 安全终端与中英词典双页面 Compose 完整实现，对齐宣纸/玄墨重设计规范。
package ink.inkweave.codetree.feature.ui

import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.FilterChip
import androidx.compose.material3.FilterChipDefaults
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedCard
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import ink.inkweave.codetree.core.model.Term
import ink.inkweave.codetree.feature.dict.DictionarySearchEngine
import ink.inkweave.codetree.feature.terminal.SafeTerminalEngine
import ink.inkweave.codetree.feature.terminal.TerminalResult

@Composable
fun SafeTerminalScreen(
    engine: SafeTerminalEngine,
    modifier: Modifier = Modifier,
) {
    var command by remember { mutableStateOf("help") }
    var lastCommand by remember { mutableStateOf("help") }
    var output by remember { mutableStateOf("沙箱就绪：允许 help / ls / cat / run / clear") }
    var exitCode by remember { mutableIntStateOf(0) }
    val presets = remember { listOf("help", "ls", "cat core.seed", "run sample", "clear") }
    val terminalBg = Color(0xFF141416)
    val terminalBorder = Color(0xFF2B2B30)
    val terminalText = Color(0xFFF2F2F4)
    val terminalMuted = Color(0xFF9C9CA3)
    val terminalOk = Color(0xFF4ADE80)
    val terminalErr = Color(0xFFF87171)
    val terminalAccent = Color(0xFF60A5FA)

    fun runCommand(raw: String) {
        val trimmed = raw.trim()
        if (trimmed.isEmpty()) return
        lastCommand = trimmed
        when (val res = engine.execute(trimmed)) {
            is TerminalResult.Output -> {
                output = res.stdout.ifEmpty { "(已清屏)" }
                exitCode = 0
            }
            is TerminalResult.Rejected -> {
                output = "✕ ${res.reason}"
                exitCode = 1
            }
        }
    }

    Column(
        modifier = modifier
            .fillMaxSize()
            .verticalScroll(rememberScrollState())
            .padding(horizontal = 20.dp, vertical = 16.dp),
        verticalArrangement = Arrangement.spacedBy(14.dp),
    ) {
        Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
            Text(
                text = "安全终端",
                style = MaterialTheme.typography.headlineMedium,
                color = MaterialTheme.colorScheme.onBackground,
            )
            Text(
                text = "离线白名单沙箱 · 禁止网络与外部文件系统写入",
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
            )
        }

        Row(
            modifier = Modifier.horizontalScroll(rememberScrollState()),
            horizontalArrangement = Arrangement.spacedBy(8.dp),
        ) {
            presets.forEach { preset ->
                FilterChip(
                    selected = command.trim() == preset,
                    onClick = {
                        command = preset
                        runCommand(preset)
                    },
                    label = {
                        Text(
                            text = preset,
                            style = MaterialTheme.typography.labelMedium,
                            fontFamily = FontFamily.Monospace,
                        )
                    },
                    shape = RoundedCornerShape(999.dp),
                    colors = FilterChipDefaults.filterChipColors(
                        selectedContainerColor = MaterialTheme.colorScheme.primary,
                        selectedLabelColor = MaterialTheme.colorScheme.onPrimary,
                    ),
                )
            }
        }

        Surface(
            shape = RoundedCornerShape(20.dp),
            color = terminalBg,
            border = BorderStroke(1.dp, terminalBorder),
            modifier = Modifier.fillMaxWidth(),
        ) {
            Column(
                modifier = Modifier.padding(16.dp),
                verticalArrangement = Arrangement.spacedBy(10.dp),
            ) {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Text(
                        text = "$ $lastCommand",
                        style = MaterialTheme.typography.bodyMedium,
                        fontFamily = FontFamily.Monospace,
                        fontWeight = FontWeight.Medium,
                        color = terminalAccent,
                    )
                    Text(
                        text = if (exitCode == 0) "exit 0" else "exit $exitCode",
                        style = MaterialTheme.typography.labelSmall,
                        fontFamily = FontFamily.Monospace,
                        color = if (exitCode == 0) terminalOk else terminalErr,
                    )
                }
                HorizontalDivider(color = terminalBorder)
                Text(
                    text = output,
                    style = MaterialTheme.typography.bodyMedium,
                    fontFamily = FontFamily.Monospace,
                    color = terminalText,
                )
                Text(
                    text = "沙箱环境：sandbox://app-private",
                    style = MaterialTheme.typography.labelSmall,
                    color = terminalMuted,
                )
            }
        }

        OutlinedTextField(
            value = command,
            onValueChange = { command = it },
            label = { Text("输入白名单命令") },
            singleLine = true,
            shape = RoundedCornerShape(16.dp),
            modifier = Modifier.fillMaxWidth(),
        )

        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.spacedBy(10.dp),
        ) {
            Button(
                onClick = { runCommand(command) },
                shape = RoundedCornerShape(999.dp),
                colors = ButtonDefaults.buttonColors(
                    containerColor = MaterialTheme.colorScheme.primary,
                    contentColor = MaterialTheme.colorScheme.onPrimary,
                ),
                modifier = Modifier.weight(1f),
            ) {
                Text("运行沙箱命令")
            }
            OutlinedButton(
                onClick = {
                    command = "clear"
                    runCommand("clear")
                },
                shape = RoundedCornerShape(999.dp),
                border = BorderStroke(1.dp, MaterialTheme.colorScheme.outlineVariant),
            ) {
                Text("清屏")
            }
        }
        Spacer(modifier = Modifier.height(12.dp))
    }
}

@Composable
fun DictionaryScreen(
    terms: List<Term>,
    onNavigateTopic: (String) -> Unit,
    modifier: Modifier = Modifier,
) {
    var query by remember { mutableStateOf("") }
    val hits = remember(query, terms) { DictionarySearchEngine.search(query, terms) }

    Column(
        modifier = modifier
            .fillMaxSize()
            .padding(horizontal = 20.dp, vertical = 16.dp),
        verticalArrangement = Arrangement.spacedBy(12.dp),
    ) {
        Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
            Text(
                text = "词典",
                style = MaterialTheme.typography.headlineMedium,
                color = MaterialTheme.colorScheme.onBackground,
            )
            Text(
                text = "中英术语 · 别名与模糊检索（共 ${terms.size} 条）",
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
            )
        }

        OutlinedTextField(
            value = query,
            onValueChange = { query = it },
            label = { Text("搜索中英术语或别名") },
            singleLine = true,
            shape = RoundedCornerShape(16.dp),
            trailingIcon = {
                if (query.isNotEmpty()) {
                    TextButton(onClick = { query = "" }) {
                        Text("清除")
                    }
                }
            },
            modifier = Modifier.fillMaxWidth(),
        )

        if (hits.isEmpty()) {
            OutlinedCard(
                shape = RoundedCornerShape(20.dp),
                border = BorderStroke(1.dp, MaterialTheme.colorScheme.outlineVariant),
                modifier = Modifier.fillMaxWidth(),
            ) {
                Box(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(24.dp),
                    contentAlignment = Alignment.Center,
                ) {
                    Text(
                        text = if (terms.isEmpty()) "当前知识包尚未载入术语数据" else "未找到与「$query」匹配的术语",
                        style = MaterialTheme.typography.bodyMedium,
                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                    )
                }
            }
        } else {
            LazyColumn(
                modifier = Modifier.weight(1f),
                verticalArrangement = Arrangement.spacedBy(10.dp),
            ) {
                items(hits, key = { it.term.id }) { hit ->
                    OutlinedCard(
                        onClick = { hit.term.topicIds.firstOrNull()?.let(onNavigateTopic) },
                        shape = RoundedCornerShape(20.dp),
                        border = BorderStroke(1.dp, MaterialTheme.colorScheme.outlineVariant),
                        modifier = Modifier.fillMaxWidth(),
                    ) {
                        Column(
                            modifier = Modifier.padding(16.dp),
                            verticalArrangement = Arrangement.spacedBy(8.dp),
                        ) {
                            Text(
                                text = hit.term.displayName,
                                style = MaterialTheme.typography.titleMedium,
                                color = MaterialTheme.colorScheme.onSurface,
                            )
                            Text(
                                text = hit.term.localizedDefinitions["zh-CN"].orEmpty(),
                                style = MaterialTheme.typography.bodyMedium,
                                color = MaterialTheme.colorScheme.onSurfaceVariant,
                            )
                            if (hit.term.topicIds.isNotEmpty()) {
                                HorizontalDivider(color = MaterialTheme.colorScheme.outlineVariant)
                                Row(
                                    modifier = Modifier.horizontalScroll(rememberScrollState()),
                                    horizontalArrangement = Arrangement.spacedBy(8.dp),
                                    verticalAlignment = Alignment.CenterVertically,
                                ) {
                                    hit.term.topicIds.take(3).forEach { topicId ->
                                        Surface(
                                            shape = RoundedCornerShape(999.dp),
                                            color = MaterialTheme.colorScheme.secondaryContainer,
                                        ) {
                                            Text(
                                                text = "节点 · $topicId",
                                                style = MaterialTheme.typography.labelSmall,
                                                color = MaterialTheme.colorScheme.onSecondaryContainer,
                                                modifier = Modifier
                                                    .background(Color.Transparent)
                                                    .padding(horizontal = 10.dp, vertical = 5.dp),
                                            )
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
                item { Spacer(modifier = Modifier.height(12.dp)) }
            }
        }
    }
}
