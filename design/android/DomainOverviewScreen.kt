// 知识领域总览页面 Compose 实现：按技术领域聚合展示知识包数量与掌握度进度条。
package ink.inkweave.codetree.feature.ui

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Card
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import ink.inkweave.codetree.core.designsystem.TopicProgressBarRow

data class DomainHubEntry(
    val domainId: String,
    val titleZh: String,
    val packCount: Int,
    val masteredTopics: Int,
    val totalTopics: Int,
)

@Composable
fun DomainOverviewScreen(
    domains: List<DomainHubEntry>,
    onOpenDomain: (String) -> Unit,
    modifier: Modifier = Modifier,
) {
    Column(
        modifier = modifier.fillMaxSize().padding(20.dp),
        verticalArrangement = Arrangement.spacedBy(12.dp),
    ) {
        Text("知识领域总览（${domains.size} 个领域）")
        LazyColumn(verticalArrangement = Arrangement.spacedBy(10.dp)) {
            items(domains, key = { it.domainId }) { entry ->
                Card(modifier = Modifier.fillMaxWidth(), shape = RoundedCornerShape(16.dp)) {
                    Column(modifier = Modifier.padding(14.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                        TopicProgressBarRow(
                            label = "${entry.titleZh}（${entry.packCount} 套包）",
                            completed = entry.masteredTopics,
                            total = entry.totalTopics,
                        )
                        OutlinedButton(onClick = { onOpenDomain(entry.domainId) }) {
                            Text("浏览领域")
                        }
                    }
                }
            }
        }
    }
}
