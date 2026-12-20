package ink.inkweave.codetree.core.common

object AndroidCrashRedactor {
    private val bearerRegex = Regex("Bearer\\s+[A-Za-z0-9._-]+")
    private val emailRegex = Regex("[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}")

    fun redact(stackTrace: String): String {
        return stackTrace
            .replace(bearerRegex, "Bearer [REDACTED]")
            .replace(emailRegex, "[EMAIL_REDACTED]")
    }
}
