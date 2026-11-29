// 中英词典模糊检索与别名加权排序引擎，对应 feature:dict。
package ink.inkweave.codetree.feature.dict

import ink.inkweave.codetree.core.model.Term

data class TermSearchHit(
    val term: Term,
    val score: Int,
    val matchedBy: String,
)

object DictionarySearchEngine {
    fun search(query: String, terms: List<Term>, locale: String = "zh-CN"): List<TermSearchHit> {
        val q = query.trim().lowercase()
        if (q.isEmpty()) return terms.map { TermSearchHit(it, 1, "all") }

        return terms.mapNotNull { term ->
            val name = term.displayName.lowercase()
            val aliasHit = term.aliases.firstOrNull { it.text.lowercase().contains(q) }
            val def = term.localizedDefinitions[locale]?.lowercase().orEmpty()
            val enDef = term.localizedDefinitions["en"]?.lowercase().orEmpty()

            when {
                name == q -> TermSearchHit(term, 100, "exact")
                term.aliases.any { it.text.lowercase() == q } -> TermSearchHit(term, 95, "alias-exact")
                name.startsWith(q) -> TermSearchHit(term, 80, "prefix")
                aliasHit != null -> TermSearchHit(term, 70, "alias")
                name.contains(q) -> TermSearchHit(term, 60, "substring")
                def.contains(q) || enDef.contains(q) -> TermSearchHit(term, 40, "definition")
                else -> null
            }
        }.sortedWith(compareByDescending<TermSearchHit> { it.score }.thenBy { it.term.displayName })
    }
}
