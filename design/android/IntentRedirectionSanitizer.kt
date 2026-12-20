package ink.inkweave.codetree.core.common

object IntentRedirectionSanitizer {
    private const val FLAG_GRANT_READ_URI_PERMISSION = 0x00000001
    private const val FLAG_GRANT_WRITE_URI_PERMISSION = 0x00000002
    private const val FLAG_IMMUTABLE = 0x04000000

    fun stripUriGrantFlags(flags: Int): Int =
        flags and (FLAG_GRANT_READ_URI_PERMISSION or FLAG_GRANT_WRITE_URI_PERMISSION).inv()

    fun filterAllowlistedExtras(
        rawExtras: Map<String, Any?>,
        allowedKeys: Set<String> = setOf("topicId", "packId", "route"),
    ): Map<String, String> =
        rawExtras.entries
            .filter { (key, value) -> key in allowedKeys && value is String && value.isNotBlank() }
            .associate { (key, value) -> key to (value as String) }

    fun ensureImmutablePendingIntentFlags(flags: Int): Int = flags or FLAG_IMMUTABLE
}
