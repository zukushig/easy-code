// OpenAiSseClient 安全策略与 AppNavigator 路由栈单元测试。
package ink.inkweave.codetree.app

import ink.inkweave.codetree.core.common.InMemorySecretVault
import ink.inkweave.codetree.feature.ai.OpenAiSseClient
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class AndroidAppBuildTest {

    @Test
    fun sseClientRejectsPlaintextHttpEndpoint() {
        val client = OpenAiSseClient(InMemorySecretVault())
        assertFalse(client.validateEndpoint("http://api.example.invalid/v1/chat"))
        assertTrue(client.validateEndpoint("https://api.example.invalid/v1/chat"))
    }

    @Test
    fun navigatorDeduplicatesAndPopsBackCleanly() {
        val nav = AppNavigator(AppRoute.LearnCloud)
        nav.navigate(AppRoute.TopicDetail("py.fn"))
        nav.navigate(AppRoute.TopicDetail("py.fn"))
        assertTrue(nav.popBack())
        assertEquals(AppRoute.LearnCloud, nav.current())
        assertFalse(nav.popBack())
    }
}
