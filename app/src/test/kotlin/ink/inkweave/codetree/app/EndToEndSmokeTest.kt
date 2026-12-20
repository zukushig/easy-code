// MVP 端到端闭环冒烟测试：节点 → 词典 → 终端 → AI 上下文 → 进度备份恢复。
package ink.inkweave.codetree.app

import ink.inkweave.codetree.core.common.InkWeaveStorageBackup
import ink.inkweave.codetree.core.common.SecretRedactor
import ink.inkweave.codetree.core.model.Topic
import ink.inkweave.codetree.feature.ai.AiContextBuilder
import ink.inkweave.codetree.feature.ai.AiContextSelection
import ink.inkweave.codetree.feature.terminal.TerminalResult
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class EndToEndSmokeTest {

    @Test
    fun completesOfflineLearningLoopAndBackupRoundTrip() {
        val vm = InkWeaveViewModel()
        val topic = Topic("py.fn", "python", "beginner", mapOf("zh-CN" to "函数"), mapOf("zh-CN" to "自动售货机"), emptyList(), emptyList(), emptyList())
        vm.loadPack("core.seed", listOf(topic), emptyList(), emptyList(), emptyList())
        vm.selectTopic("py.fn")
        assertTrue(vm.terminalEngine.execute("help") is TerminalResult.Output)

        val aiPayload = AiContextBuilder.build("怎么理解 return", AiContextSelection(selectedTopics = listOf(topic)))
        assertEquals(1, aiPayload.contextBlocks.size)

        vm.completeExercise("py.fn")
        assertEquals(1, vm.uiState.value.masteredCount)

        val backup = InkWeaveStorageBackup.exportSnapshot(listOf("py.fn"), streakDays = 3)
        val restored = InkWeaveStorageBackup.importSnapshot(backup)
        assertEquals(listOf("py.fn"), restored?.masteredTopicIds)
        assertEquals("sk-t***77", SecretRedactor.mask("sk-test-998877"))
    }
}
