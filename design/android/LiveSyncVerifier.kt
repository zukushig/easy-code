// 知识库实时更新校验与文件级差分工具，可直接移入 core:common 或 feature:packs。
package ink.inkweave.codetree.core.common

import ink.inkweave.codetree.core.model.LiveSyncFeed
import ink.inkweave.codetree.core.model.PackFileEntry
import java.io.InputStream
import java.security.MessageDigest

object LiveSyncVerifier {
    private val safeRelPattern = Regex("^[a-zA-Z0-9._/-]+$")

    fun isSafeRelativePath(path: String): Boolean {
        return path.isNotEmpty() &&
            !path.startsWith("/") &&
            !path.contains("..") &&
            !path.contains("\\") &&
            safeRelPattern.matches(path)
    }

    fun computeDeltaFiles(
        localFiles: List<PackFileEntry>,
        remoteFeed: LiveSyncFeed,
    ): List<PackFileEntry> {
        val localMap = localFiles.associateBy { it.path }
        return remoteFeed.files.filter { remote ->
            isSafeRelativePath(remote.path) && localMap[remote.path]?.sha256 != remote.sha256
        }
    }

    fun verifySha256(stream: InputStream, expectedHex: String): Boolean {
        val digest = MessageDigest.getInstance("SHA-256")
        val buffer = ByteArray(8192)
        var read = stream.read(buffer)
        while (read >= 0) {
            if (read > 0) digest.update(buffer, 0, read)
            read = stream.read(buffer)
        }
        val actual = digest.digest().joinToString("") { "%02x".format(it) }
        return actual.equals(expectedHex, ignoreCase = true)
    }
}
