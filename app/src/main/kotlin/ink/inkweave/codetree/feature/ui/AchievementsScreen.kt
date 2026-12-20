// 墨迹成就与单色徽章墙 Compose 页面实现，对应 app-achievements-light.svg。
package ink.inkweave.codetree.feature.ui

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Card
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp

@Composable
fun AchievementsScreen(
    streakDays: Int,
    masteredCount: Int,
    sandboxAcCount: Int,
    modifier: Modifier = Modifier,
) {
    Column(
        modifier = modifier.fillMaxSize().padding(16.dp),
        verticalArrangement = Arrangement.spacedBy(16.dp),
    ) {
        Text(text = "墨迹成就", style = MaterialTheme.typography.headlineMedium)
        Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(12.dp)) {
            StatCard("连续天数", "$streakDays", Modifier.weight(1f))
            StatCard("已学节点", "$masteredCount", Modifier.weight(1f))
            StatCard("沙箱 AC", "$sandboxAcCount", Modifier.weight(1f))
        }
        val badges = listOf(
            "初识墨迹" to (streakDays >= 1),
            "沙箱首胜" to (sandboxAcCount >= 1),
            "云图漫步者" to (masteredCount >= 3),
            "离线学者" to (masteredCount >= 6),
        )
        badges.forEach { (name, unlocked) ->
            Card(shape = RoundedCornerShape(20.dp), modifier = Modifier.fillMaxWidth()) {
                Row(modifier = Modifier.padding(16.dp), horizontalArrangement = Arrangement.SpaceBetween) {
                    Text(text = name)
                    Text(text = if (unlocked) "✓ 已解锁" else "未解锁")
                }
            }
        }
    }
}

@Composable
private fun StatCard(label: String, value: String, modifier: Modifier = Modifier) {
    Card(shape = RoundedCornerShape(20.dp), modifier = modifier) {
        Column(modifier = Modifier.padding(14.dp)) {
            Text(text = value, style = MaterialTheme.typography.headlineSmall)
            Text(text = label, style = MaterialTheme.typography.bodySmall)
        }
    }
}
