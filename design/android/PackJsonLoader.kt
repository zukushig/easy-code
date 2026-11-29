// 从内置 assets/seed 或本地沙箱目录加载并反序列化知识包 JSON 文件。
package ink.inkweave.codetree.core.common

import ink.inkweave.codetree.core.model.LearningPath
import ink.inkweave.codetree.core.model.SyntaxExample
import ink.inkweave.codetree.core.model.Term
import ink.inkweave.codetree.core.model.Topic
import ink.inkweave.codetree.core.model.TopicEdge
import java.io.File
import kotlinx.serialization.json.Json

data class LoadedKnowledgePack(
    val packId: String,
    val topics: List<Topic>,
    val edges: List<TopicEdge>,
    val terms: List<Term>,
    val examples: List<SyntaxExample>,
    val paths: List<LearningPath>,
)

object PackJsonLoader {
    private val json = Json { ignoreUnknownKeys = true }

    fun loadFromDirectory(packDir: File, packId: String): LoadedKnowledgePack {
        val contentDir = File(packDir, "content")
        val topics = json.decodeFromString<List<Topic>>(File(contentDir, "topics.json").readText())
        val edges = json.decodeFromString<List<TopicEdge>>(File(contentDir, "edges.json").readText())
        val terms = json.decodeFromString<List<Term>>(File(contentDir, "terms.json").readText())
        val examples = json.decodeFromString<List<SyntaxExample>>(File(contentDir, "examples.json").readText())
        val pathsFile = File(contentDir, "paths.json")
        val paths = if (pathsFile.isFile) {
            json.decodeFromString<List<LearningPath>>(pathsFile.readText())
        } else {
            emptyList()
        }
        return LoadedKnowledgePack(packId, topics, edges, terms, examples, paths)
    }
}
