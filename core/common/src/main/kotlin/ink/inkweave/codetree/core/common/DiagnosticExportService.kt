// 本地离线诊断快照构建器：采集版本/知识包/Schema 状态并自动脱敏密钥与令牌。
package ink.inkweave.codetree.core.common

import kotlinx.serialization.Serializable
import kotlinx.serialization.encodeToString
import kotlinx.serialization.json.Json

@Serializable
data class DiagnosticReport(
    val appVersion: String,
    val roomSchemaVersion: Int,
    val installedPackEtags: Map<String, String>,
    val sanitizedLogs: List<String>,
)

object DiagnosticExportService {
    private val json = Json { prettyPrint = true }
    private val secretPattern = Regex("""(sk-[A-Za-z0-9_\-]{6,}|Bearer\s+[A-Za-z0-9._\-]+)""")

    fun redactSecrets(line: String): String {
        return secretPattern.replace(line, "[REDACTED]")
    }

    fun buildJsonReport(
        appVersion: String,
        roomSchemaVersion: Int,
        installedPackEtags: Map<String, String>,
        rawLogs: List<String>,
    ): String {
        val report = DiagnosticReport(
            appVersion = appVersion,
            roomSchemaVersion = roomSchemaVersion,
            installedPackEtags = installedPackEtags.toSortedMap(),
            sanitizedLogs = rawLogs.map(::redactSecrets),
        )
        return json.encodeToString(report)
    }
}
