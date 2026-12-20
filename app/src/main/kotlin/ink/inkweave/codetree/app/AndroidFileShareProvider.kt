package ink.inkweave.codetree.app

object AndroidFileShareProvider {
    fun buildExportContentUri(applicationId: String, relativeFileName: String): String? {
        val clean = relativeFileName.trim()
        if (clean.isEmpty() || "/" in clean || ".." in clean) return null
        return "content://$applicationId.fileprovider/ide_exports/$clean"
    }
}
