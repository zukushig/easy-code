// 代码示例对比卡片 Compose 实现，支持在详情页并排或上下对比两个实现方案。
package ink.inkweave.codetree.feature.ui

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.defaultMinSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Card
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import ink.inkweave.codetree.core.designsystem.AccessibilityAndMotionPolicy
import ink.inkweave.codetree.feature.terminal.CodeSandboxHighlightEngine

@Composable
fun TopicExampleComparisonCard(
    leftTitleZh: String,
    leftCode: String,
    rightTitleZh: String,
    rightCode: String,
    onRunExample: (String) -> Unit,
    modifier: Modifier = Modifier,
) {
    Card(modifier = modifier.fillMaxWidth(), shape = RoundedCornerShape(18.dp)) {
        Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
            listOf(leftTitleZh to leftCode, rightTitleZh to rightCode).forEach { (title, code) ->
                Text(title)
                val numbered = CodeSandboxHighlightEngine.formatWithLineNumbers(code)
                numbered.forEach { (lineNo, spans) ->
                    Text("$lineNo | ${spans.joinToString("") { it.text }}")
                }
                Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.End) {
                    OutlinedButton(
                        onClick = { onRunExample(code) },
                        modifier = Modifier.defaultMinSize(minHeight = AccessibilityAndMotionPolicy.MIN_TOUCH_TARGET_DP.dp),
                    ) {
                        Text("在沙盒中运行")
                    }
                }
            }
        }
    }
}
