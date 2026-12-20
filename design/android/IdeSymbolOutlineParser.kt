package ink.inkweave.codetree.feature.terminal

data class IdeOutlineSymbol(
    val kind: String,
    val name: String,
    val lineNumber: Int
)

object IdeSymbolOutlineParser {
    private val pyDefRegex = Regex("^\\s*(def|class)\\s+([A-Za-z_][A-Za-z0-9_]*)")
    private val ktDefRegex = Regex("^\\s*(?:public\\s+|private\\s+|internal\\s+)?(fun|class|object|interface)\\s+([A-Za-z_][A-Za-z0-9_]*)")

    fun parse(code: String): List<IdeOutlineSymbol> {
        val symbols = ArrayList<IdeOutlineSymbol>()
        code.lines().forEachIndexed { idx, line ->
            val py = pyDefRegex.find(line)
            if (py != null) {
                symbols.add(IdeOutlineSymbol(py.groupValues[1], py.groupValues[2], idx + 1))
                return@forEachIndexed
            }
            val kt = ktDefRegex.find(line)
            if (kt != null) {
                symbols.add(IdeOutlineSymbol(kt.groupValues[1], kt.groupValues[2], idx + 1))
            }
        }
        return symbols
    }
}
