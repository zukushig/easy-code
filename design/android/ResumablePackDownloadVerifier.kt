package ink.inkweave.codetree.feature.packs

object ResumablePackDownloadVerifier {
    fun buildRangeHeader(downloadedBytes: Long): String {
        val safeOffset = downloadedBytes.coerceAtLeast(0L)
        return "bytes=$safeOffset-"
    }

    fun isDownloadComplete(downloadedBytes: Long, expectedTotalBytes: Long): Boolean {
        return expectedTotalBytes > 0L && downloadedBytes == expectedTotalBytes
    }
}
