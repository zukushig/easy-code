// 轻量级代码语法词法高亮分词器，支持 Python/Kotlin/SQL/Bash 片段本地零依赖渲染。
package ink.inkweave.codetree.feature.terminal

enum class HighlightKind {
    KEYWORD,
    STRING,
    COMMENT,
    NUMBER,
    PLAIN,
}

data class HighlightSpan(
    val text: String,
    val kind: HighlightKind,
)

object CodeSandboxHighlightEngine {
    private val keywords = setOf(
        "def", "return", "for", "in", "if", "else", "elif", "while", "import", "from",
        "class", "val", "var", "fun", "SELECT", "FROM", "WHERE", "INSERT", "INTO",
        "True", "False", "None", "true", "false", "null", "print",
    )

    fun tokenizeLine(line: String): List<HighlightSpan> {
        val trimmed = line.trimStart()
        if (trimmed.startsWith("#") || trimmed.startsWith("//") || trimmed.startsWith("--")) {
            return listOf(HighlightSpan(line, HighlightKind.COMMENT))
        }
        val spans = mutableListOf<HighlightSpan>()
        val tokenRegex = Regex("""('[^']*'|"[^"]*"|\b\d+(?:\.\d+)?\b|\b[A-Za-z_][A-Za-z0-9_]*\b|\s+|.)""")
        for (m in tokenRegex.findAll(line)) {
            val tok = m.value
            val kind = when {
                (tok.startsWith("'") && tok.endsWith("'")) || (tok.startsWith("\"") && tok.endsWith("\"")) -> HighlightKind.STRING
                tok.firstOrNull()?.isDigit() == true -> HighlightKind.NUMBER
                tok in keywords -> HighlightKind.KEYWORD
                else -> HighlightKind.PLAIN
            }
            spans.add(HighlightSpan(tok, kind))
        }
        return spans
    }

    fun formatWithLineNumbers(code: String): List<Pair<Int, List<HighlightSpan>>> {
        return code.lines().mapIndexed { index, line ->
            (index + 1) to tokenizeLine(line)
        }
    }
}
