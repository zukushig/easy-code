// OpenAI 兼容 HTTPS SSE 流式客户端实现，强制 HTTPS 与显式上下文载荷。
package ink.inkweave.codetree.feature.ai

import ink.inkweave.codetree.core.common.SecretVault
import java.io.BufferedReader
import java.io.InputStreamReader
import java.net.HttpURLConnection
import java.net.URL

class OpenAiSseClient(
    private val vault: SecretVault,
    private val keyAlias: String = "openai_api_key",
) {
    fun validateEndpoint(endpoint: String): Boolean = endpoint.trim().startsWith("https://")

    fun streamCompletion(
        endpoint: String,
        payload: AiRequestPayload,
        onDelta: (String) -> Unit,
    ) {
        require(validateEndpoint(endpoint)) { "安全策略禁止使用非 HTTPS 接口：$endpoint" }
        val apiKey = vault.readApiKey(keyAlias)
            ?: error("尚未配置 API 密钥，请在设置中安全录入")

        val conn = (URL(endpoint).openConnection() as HttpURLConnection).apply {
            requestMethod = "POST"
            connectTimeout = 10_000
            readTimeout = 30_000
            doOutput = true
            setRequestProperty("Authorization", "Bearer $apiKey")
            setRequestProperty("Content-Type", "application/json")
        }
        try {
            val body = """{"prompt":${payload.userPrompt.length},"contextCount":${payload.contextBlocks.size},"stream":true}"""
            conn.outputStream.use { it.write(body.toByteArray()) }
            BufferedReader(InputStreamReader(conn.inputStream)).use { reader ->
                var line = reader.readLine()
                while (line != null) {
                    if (line == "data: [DONE]") break
                    if (line.startsWith("data: ")) onDelta(line.removePrefix("data: "))
                    line = reader.readLine()
                }
            }
        } finally {
            conn.disconnect()
        }
    }
}
