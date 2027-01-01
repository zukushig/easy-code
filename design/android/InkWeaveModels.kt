// 与 content/schemas/*.schema.json 对齐的 Kotlin 领域模型骨架，可直接移入 core:model。
package ink.inkweave.codetree.core.model

data class Topic(
    val id: String,
    val domain: String,
    val difficulty: String,
    val title: Map<String, String>,
    val summary: Map<String, String>,
    val objectives: List<Map<String, String>>,
    val termIds: List<String>,
    val exampleIds: List<String>,
    val exerciseIds: List<String> = emptyList(),
    val estimatedMinutes: Int = 10,
)

data class TopicEdge(
    val type: String,
    val source: String,
    val target: String,
)

data class TermAlias(
    val text: String,
    val locale: String,
    val matchType: String,
)

data class Term(
    val id: String,
    val termType: String,
    val displayName: String,
    val aliases: List<TermAlias>,
    val localizedDefinitions: Map<String, String>,
    val exampleIds: List<String>,
    val relatedTermIds: List<String>,
    val topicIds: List<String>,
    val reviewStatus: String,
)

data class SyntaxExample(
    val id: String,
    val topicId: String,
    val language: String,
    val purpose: String,
    val title: Map<String, String>,
    val code: String,
    val explanation: Map<String, String>,
    val expectedOutput: String,
    val reviewStatus: String,
    val verificationStatus: String,
)

data class LearningPath(
    val id: String,
    val difficulty: String,
    val title: Map<String, String>,
    val summary: Map<String, String>,
    val topicIds: List<String>,
    val estimatedMinutes: Int = 30,
)

data class PackFileEntry(
    val path: String,
    val sha256: String,
    val sizeBytes: Long,
)

data class LiveSyncFeed(
    val feedVersion: Int,
    val packId: String,
    val channel: String,
    val latestVersion: String,
    val publishedAt: String,
    val pollIntervalSeconds: Int,
    val etag: String,
    val minAppVersion: String,
    val deltaSupported: Boolean,
    val rollbackSnapshotRequired: Boolean,
    val files: List<PackFileEntry>,
    val changelog: List<String> = emptyList(),
)

enum class Difficulty { BEGINNER, INTERMEDIATE, ADVANCED }

enum class EdgeType { PREREQUISITE, RECOMMENDED, RELATED }

/** 知识节点之间的有向关系边（供学习路径规划、云图子树提取与推荐使用）。 */
data class KnowledgeEdge(
    val type: EdgeType,
    val source: String,
    val target: String,
)

/** 构造本地化文本映射，供核心模型 title/summary/localizedDefinitions 使用。 */
fun LocalizedText(zhCn: String, en: String = ""): Map<String, String> =
    mapOf("zh-CN" to zhCn, "en" to en)

val Map<String, String>.zhCn: String
    get() = this["zh-CN"] ?: this["zhCn"] ?: values.firstOrNull().orEmpty()

val Map<String, String>.en: String
    get() = this["en"] ?: values.firstOrNull().orEmpty()

/** 更新发布通道（由 feature.packs 与用户偏好共享）。 */
enum class ReleaseChannel { STABLE, BETA, OFFLINE_ARCHIVE }
