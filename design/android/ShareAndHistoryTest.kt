// 节点分享卡片脱敏格式化与沙盒运行历史实体单元测试。
package ink.inkweave.codetree.core.common

import ink.inkweave.codetree.core.database.SandboxRunHistoryEntity
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class ShareAndHistoryTest {
    @Test
    fun `share card formatter builds deep link and redacts accidental secrets`() {
        val card = TopicShareCardFormatter.format(
            topicId = "py.list",
            titleZh = "列表推导式",
            summaryZh = "使用 key sk-secret987654 的错误示例已被脱敏",
        )
        assertEquals("inkweave://topic/py.list", card.deepLinkUri)
        assertFalse(card.shareText.contains("sk-secret987654"))
        assertTrue(card.shareText.contains("【玄猫格致 · InkWeave】列表推导式"))
    }

    @Test
    fun `sandbox run history entity captures pass status and timestamp`() {
        val run = SandboxRunHistoryEntity("run-1", "ex.py.list.demo", true, "[0, 1, 4]", 1700000123L)
        assertTrue(run.passed)
        assertEquals("ex.py.list.demo", run.exampleId)
    }
}
