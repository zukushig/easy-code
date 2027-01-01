package ink.inkweave.codetree.feature.terminal

enum class DiagnosticSeverity {
    ERROR,
    WARNING,
    INFO
}

data class IdeDiagnosticItem(
    val file: String,
    val line: Int,
    val severity: DiagnosticSeverity,
    val code: String,
    val message: String,
    val fixable: Boolean = false
)

object IdeDiagnosticsLinter {
    fun analyze(file: String, source: String): List<IdeDiagnosticItem> {
        val out = mutableListOf<IdeDiagnosticItem>()
        source.lines().forEachIndexed { idx, raw ->
            val lineNo = idx + 1
            if ("== None" in raw || "!= None" in raw) {
                out.add(IdeDiagnosticItem(file, lineNo, DiagnosticSeverity.WARNING, "E711", "Use 'is None' instead of '== None'", fixable = true))
            }
            if (raw.endsWith(" ")) {
                out.add(IdeDiagnosticItem(file, lineNo, DiagnosticSeverity.INFO, "W291", "Trailing whitespace", fixable = true))
            }
            if (raw.trimStart().startsWith("def ") && !raw.trimEnd().endsWith(":")) {
                out.add(IdeDiagnosticItem(file, lineNo, DiagnosticSeverity.ERROR, "E999", "Expected ':' at end of def signature", fixable = false))
            }
        }
        return out
    }

    fun quickFix(source: String): String {
        return source.lines().joinToString("\n") { line ->
            line.replace("== None", "is None")
                .replace("!= None", "is not None")
                .trimEnd()
        }
    }
}
