// 通用空状态引导卡片 Compose 组件，保持 48dp 无障碍触控热区。
package ink.inkweave.codetree.core.designsystem

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.defaultMinSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Button
import androidx.compose.material3.Card
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp

@Composable
fun UiEmptyStateCard(
    titleZh: String,
    descriptionZh: String,
    primaryLabelZh: String,
    onPrimaryClick: () -> Unit,
    secondaryLabelZh: String? = null,
    onSecondaryClick: (() -> Unit)? = null,
    modifier: Modifier = Modifier,
) {
    Card(modifier = modifier.fillMaxWidth(), shape = RoundedCornerShape(20.dp)) {
        Column(modifier = Modifier.padding(18.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
            Text(titleZh)
            Text(descriptionZh)
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                Button(
                    onClick = onPrimaryClick,
                    modifier = Modifier.defaultMinSize(minHeight = AccessibilityAndMotionPolicy.MIN_TOUCH_TARGET_DP.dp),
                ) {
                    Text(primaryLabelZh)
                }
                if (secondaryLabelZh != null && onSecondaryClick != null) {
                    OutlinedButton(
                        onClick = onSecondaryClick,
                        modifier = Modifier.defaultMinSize(minHeight = AccessibilityAndMotionPolicy.MIN_TOUCH_TARGET_DP.dp),
                    ) {
                        Text(secondaryLabelZh)
                    }
                }
            }
        }
    }
}
