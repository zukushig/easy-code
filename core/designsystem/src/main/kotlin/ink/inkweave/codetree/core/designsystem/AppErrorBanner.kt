// 通用状态横幅组件（离线提示 / 同步告警 / 错题重试），保证 48dp 无障碍触控热区。
package ink.inkweave.codetree.core.designsystem

import androidx.compose.foundation.layout.Arrangement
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

enum class BannerSeverity {
    INFO_OFFLINE,
    WARNING_METERED,
    ERROR_SYNC,
}

@Composable
fun AppErrorBanner(
    severity: BannerSeverity,
    message: String,
    actionLabel: String? = null,
    onAction: (() -> Unit)? = null,
    modifier: Modifier = Modifier,
) {
    val prefix = when (severity) {
        BannerSeverity.INFO_OFFLINE -> "[离线]"
        BannerSeverity.WARNING_METERED -> "[流量提示]"
        BannerSeverity.ERROR_SYNC -> "[同步异常]"
    }
    Card(
        modifier = modifier.fillMaxWidth(),
        shape = RoundedCornerShape(14.dp),
    ) {
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .defaultMinSize(minHeight = AccessibilityAndMotionPolicy.MIN_TOUCH_TARGET_DP.dp)
                .padding(horizontal = 14.dp, vertical = 10.dp),
            horizontalArrangement = Arrangement.SpaceBetween,
        ) {
            Text("$prefix $message", modifier = Modifier.weight(1f))
            if (actionLabel != null && onAction != null) {
                OutlinedButton(
                    onClick = onAction,
                    modifier = Modifier.defaultMinSize(minHeight = AccessibilityAndMotionPolicy.MIN_TOUCH_TARGET_DP.dp),
                ) {
                    Text(actionLabel)
                }
            }
        }
    }
}
