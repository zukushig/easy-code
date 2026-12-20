// KnowledgeCloudLayout 单元测试骨架，验证布局确定性、环路安全与 +N 聚合预算。
package ink.inkweave.codetree.feature.learn

import ink.inkweave.codetree.core.model.TopicEdge
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class KnowledgeCloudLayoutTest {

    @Test
    fun producesDeterministicCoordinatesAcrossRepeatedCalls() {
        val edges = listOf(
            TopicEdge("prerequisite", "a", "b"),
            TopicEdge("related", "b", "c"),
            TopicEdge("related", "c", "a"),
        )
        val first = KnowledgeCloudLayout.compute("a", edges, 1000f)
        val second = KnowledgeCloudLayout.compute("a", edges, 1000f)
        assertEquals(first, second)
        assertEquals(3, first.size)
    }

    @Test
    fun aggregatesOverflowWhenPrimaryNeighborsExceedLimit() {
        val edges = (1..8).map { TopicEdge("related", "root", "n$it") }
        val result = KnowledgeCloudLayout.compute("root", edges, 1000f)
        val agg = result.firstOrNull { it.isAggregate }
        assertTrue(agg != null && agg.aggregateCount == 2)
    }
}
