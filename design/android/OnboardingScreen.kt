// 首次启动三段式非轮播引导页 Compose 实现，对应 docs/09-VISUAL-DESIGN.md 第 7 节。
package ink.inkweave.codetree.app

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.defaultMinSize
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.Button
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp

private val OnboardingSteps = listOf(
    "认识墨猫「墨迹」" to "极简离线编程工作区，专注概念、双语语法与动手练习。",
    "展开知识云图" to "按前置、相关与应用关系分层展开，始终保留清晰位置感。",
    "安全沙箱实操" to "在隔离终端运行示例、向可控 AI 提问并记录掌握进度。",
)

@Composable
fun OnboardingScreen(
    onFinish: () -> Unit,
    modifier: Modifier = Modifier,
) {
    var step by remember { mutableIntStateOf(0) }
    val (title, desc) = OnboardingSteps[step]

    Column(
        modifier = modifier.fillMaxSize().padding(24.dp),
        verticalArrangement = Arrangement.SpaceBetween,
    ) {
        Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.End) {
            TextButton(onClick = onFinish, modifier = Modifier.defaultMinSize(minHeight = 48.dp)) {
                Text("跳过")
            }
        }
        Column(verticalArrangement = Arrangement.spacedBy(12.dp)) {
            Text(text = title, style = MaterialTheme.typography.headlineLarge)
            Text(text = desc, style = MaterialTheme.typography.bodyLarge)
            Text(text = "步骤 ${step + 1} / ${OnboardingSteps.size}")
        }
        Button(
            onClick = { if (step < OnboardingSteps.lastIndex) step++ else onFinish() },
            modifier = Modifier.fillMaxWidth().defaultMinSize(minHeight = 48.dp),
        ) {
            Text(if (step < OnboardingSteps.lastIndex) "下一步" else "开始学习")
        }
    }
}
