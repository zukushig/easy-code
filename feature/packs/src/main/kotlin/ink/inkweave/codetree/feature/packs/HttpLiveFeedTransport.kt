// 基于 HttpURLConnection 的 LiveFeedTransport 真实 HTTPS + ETag 304 实现。
package ink.inkweave.codetree.feature.packs

import ink.inkweave.codetree.core.model.LiveSyncFeed
import java.io.InputStream
import java.net.HttpURLConnection
import java.net.URL
import kotlinx.serialization.json.Json

class HttpLiveFeedTransport(
    private val baseUrl: String,
    private val onCommit: suspend (String, LiveSyncFeed, Map<String, ByteArray>) -> Unit,
) : LiveFeedTransport {
    private val json = Json { ignoreUnknownKeys = true }

    fun validateBaseUrl(): Boolean = baseUrl.trim().startsWith("https://")

    override suspend fun fetchFeedIfChanged(etag: String?): LiveSyncFeed? {
        require(validateBaseUrl()) { "实时更新源必须使用 HTTPS：$baseUrl" }
        val conn = (URL("$baseUrl/live-feed.json").openConnection() as HttpURLConnection).apply {
            requestMethod = "GET"
            connectTimeout = 8_000
            readTimeout = 15_000
            if (!etag.isNullOrBlank()) setRequestProperty("If-None-Match", "\"$etag\"")
        }
        return try {
            if (conn.responseCode == HttpURLConnection.HTTP_NOT_MODIFIED) return null
            val text = conn.inputStream.bufferedReader().use { it.readText() }
            json.decodeFromString<LiveSyncFeed>(text)
        } finally {
            conn.disconnect()
        }
    }

    override suspend fun openFileStream(packId: String, path: String): InputStream {
        require(validateBaseUrl())
        return URL("$baseUrl/$path").openStream()
    }

    override suspend fun commitAtomically(
        packId: String,
        feed: LiveSyncFeed,
        stagedFiles: Map<String, ByteArray>,
    ) {
        onCommit(packId, feed, stagedFiles)
    }
}
