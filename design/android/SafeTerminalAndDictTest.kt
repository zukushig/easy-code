// 安全终端、词典检索与 AI 上下文最小化单元测试骨架。
package ink.inkweave.codetree.core.common

import ink.inkweave.codetree.core.model.Term
import ink.inkweave.codetree.core.model.TermAlias
import ink.inkweave.codetree.core.model.Topic
import ink.inkweave.codetree.feature.ai.AiContextBuilder
import ink.inkweave.codetree.feature.ai.AiContextSelection
import ink.inkweave.codetree.feature.dict.DictionarySearchEngine
import ink.inkweave.codetree.feature.terminal.SafeTerminalEngine
import ink.inkweave.codetree.feature.terminal.TerminalResult
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class SafeTerminalAndDictTest {

    @Test
    fun terminalRejectsDisallowedCommandsAndTraversal() {
        val engine = SafeTerminalEngine(mapOf("demo.py" to "print(1)"))
        assertTrue(engine.execute("rm -rf /") is TerminalResult.Rejected)
        assertTrue(engine.execute("cat ../secret") is TerminalResult.Rejected)
        val ok = engine.execute("cat demo.py")
        assertTrue(ok is TerminalResult.Output && ok.stdout == "print(1)")
    }

    @Test
    fun dictionaryRanksExactAndAliasMatchesHighest() {
        val terms = listOf(
            Term("t1", "concept", "closure", listOf(TermAlias("闭包", "zh-CN", "alias")), mapOf("zh-CN" to "自由变量"), emptyList(), emptyList(), emptyList(), "aiDraft"),
            Term("t2", "concept", "scope", listOf(TermAlias("作用域", "zh-CN", "alias")), mapOf("zh-CN" to "与闭包有关"), emptyList(), emptyList(), emptyList(), "aiDraft"),
        )
        val hits = DictionarySearchEngine.search("闭包", terms)
        assertEquals("t1", hits.first().term.id)
    }

    @Test
    fun aiContextBuilderIncludesOnlyExplicitlySelectedItems() {
        val topic = Topic("t.a", "python", "beginner", mapOf("zh-CN" to "函数"), mapOf("zh-CN" to "自动售货机"), emptyList(), emptyList(), emptyList())
        val payload = AiContextBuilder.build("解释一下", AiContextSelection(selectedTopics = listOf(topic)))
        assertEquals(1, payload.contextBlocks.size)
        assertTrue(payload.contextBlocks.first().contains("t.a"))
    }
}
