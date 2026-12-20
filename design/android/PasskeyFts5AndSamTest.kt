package ink.inkweave.codetree.app

import ink.inkweave.codetree.core.common.SuffixAutomatonMatcher
import ink.inkweave.codetree.core.data.Fts5Bm25QueryBuilder
import ink.inkweave.codetree.core.network.PasskeyRpConfig
import ink.inkweave.codetree.core.network.PasskeyRpConfigValidator

class PasskeyFts5AndSamTest {
    fun testPasskeyRpConfigValidation() {
        val valid = PasskeyRpConfig(
            rpId = "inkweave.ink",
            packageName = "ink.inkweave.codetree",
            userVerification = "required",
            allowedCredentials = listOf("public-key"),
        )
        check(PasskeyRpConfigValidator.validate(valid))
        check(!PasskeyRpConfigValidator.validate(valid.copy(rpId = "https://inkweave.ink")))
    }

    fun testFts5Bm25SqlAndPrefix() {
        val match = Fts5Bm25QueryBuilder.buildPrefixMatch("kot r8")
        check(match == "kot* r8*")
        val sql = Fts5Bm25QueryBuilder.buildWeightedSelectSql(limit = 15)
        check(sql.contains("bm25(fts_topics, 10.0, 3.0, 1.0)") && sql.contains("ORDER BY rank ASC"))
    }

    fun testSuffixAutomatonDistinctSubstrings() {
        val sam = SuffixAutomatonMatcher("ababa")
        check(sam.countDistinctSubstrings() == 9L)
        check(sam.containsSubstring("bab") && !sam.containsSubstring("abaab"))
    }
}
