package ink.inkweave.codetree.app

import ink.inkweave.codetree.core.network.CertificateTransparencyLogStore
import ink.inkweave.codetree.feature.ai.KvCacheH2oBudgetManager
import ink.inkweave.codetree.feature.learn.AhoCorasickHotspotTagger

class AhoCorasickAndCtStoreTest {
    fun testAhoCorasickBoundaryAndMultiMatch() {
        val tagger = AhoCorasickHotspotTagger()
        tagger.addPattern("r8", "devtools.android-r8-full-mode")
        tagger.addPattern("sqlite", "databases.sqlite-json-each-tree")
        tagger.addPattern("ai", "ai.mobile-kv-cache-eviction-h2o")
        tagger.compile()

        val hits = tagger.matchPackIds("Main thread uses R8 and SQLite")
        check("devtools.android-r8-full-mode" in hits)
        check("databases.sqlite-json-each-tree" in hits)
        check("ai.mobile-kv-cache-eviction-h2o" !in hits) { "Word boundary failed on 'Main'" }
    }

    fun testCtOperatorDiversity() {
        val pass = CertificateTransparencyLogStore.evaluateSctDiversity(listOf("argon2026h2", "nimbus2026"))
        check(pass.compliant && pass.distinctOperators == 2)
        val fail = CertificateTransparencyLogStore.evaluateSctDiversity(listOf("argon2026h2"))
        check(!fail.compliant)
    }

    fun testKvCacheH2oPreservesSinks() {
        val manager = KvCacheH2oBudgetManager(maxCapacity = 8, sinkCount = 2, recentWindow = 2)
        for (i in 0 until 12) {
            manager.recordToken(tokenIndex = i, attentionScore = if (i == 3) 0.9 else 0.1)
        }
        val active = manager.activeTokenIndices()
        check(active.size == 8 && 0 in active && 1 in active)
    }
}
