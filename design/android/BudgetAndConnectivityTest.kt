// AI 提示词预算脱敏与网络计费感知同步策略单元测试。
package ink.inkweave.codetree.feature.ai

import ink.inkweave.codetree.core.common.ConnectionKind
import ink.inkweave.codetree.core.common.NetworkConnectivityMonitor
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class BudgetAndConnectivityTest {
    @Test
    fun `prompt budget manager redacts secrets and truncates oversized snippets`() {
        val longCode = "x = 1\n".repeat(100)
        val res = AiPromptBudgetManager.buildBoundedPrompt(
            userQuestion = "Explain with key sk-secret123456",
            topicSummary = "Summary",
            codeSnippet = longCode,
            maxChars = 200,
        )
        assertTrue(res.wasTruncated)
        assertFalse(res.sanitizedPrompt.contains("sk-secret123456"))
        assertTrue(res.sanitizedPrompt.length <= 200)
    }

    @Test
    fun `connectivity monitor defers large downloads on metered cellular when wifi-only enabled`() {
        val offline = NetworkConnectivityMonitor.evaluateSyncPolicy(ConnectionKind.OFFLINE, true, 1024L)
        assertFalse(offline.allowBackgroundFeedCheck)
        assertFalse(offline.allowLargePackDownload)

        val meteredLarge = NetworkConnectivityMonitor.evaluateSyncPolicy(ConnectionKind.METERED_CELLULAR, true, 2_000_000L)
        assertTrue(meteredLarge.allowBackgroundFeedCheck)
        assertFalse(meteredLarge.allowLargePackDownload)

        val wifiLarge = NetworkConnectivityMonitor.evaluateSyncPolicy(ConnectionKind.UNMETERED_WIFI, true, 2_000_000L)
        assertTrue(wifiLarge.allowLargePackDownload)
    }
}
