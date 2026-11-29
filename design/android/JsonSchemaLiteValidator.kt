// 轻量级离线 JSON 契约预检器，在入库 Room 前验证必需字段与结构完整性。
package ink.inkweave.codetree.core.common

import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonArray
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.jsonObject

data class SchemaCheckIssue(
    val field: String,
    val message: String,
)

object JsonSchemaLiteValidator {
    fun validateManifestJson(rawJson: String): List<SchemaCheckIssue> {
        val root = runCatching { Json.parseToJsonElement(rawJson).jsonObject }.getOrNull()
            ?: return listOf(SchemaCheckIssue("root", "Invalid JSON object"))

        val issues = mutableListOf<SchemaCheckIssue>()
        for (req in listOf("schemaVersion", "packId", "version", "entry", "files")) {
            if (req !in root) {
                issues.add(SchemaCheckIssue(req, "Missing required manifest field: $req"))
            }
        }
        val filesEl = root["files"]
        if (filesEl != null && (filesEl !is JsonArray || filesEl.isEmpty())) {
            issues.add(SchemaCheckIssue("files", "Manifest files must be a non-empty array"))
        }
        val titleEl = root["title"]
        if (titleEl != null && titleEl !is JsonObject) {
            issues.add(SchemaCheckIssue("title", "Manifest title must be a localized object"))
        }
        return issues
    }
}
