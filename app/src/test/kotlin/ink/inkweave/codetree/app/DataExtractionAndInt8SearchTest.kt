package ink.inkweave.codetree.app

import ink.inkweave.codetree.core.data.DataExtractionRulesVerifier
import ink.inkweave.codetree.core.data.IncrementalVacuumScheduler
import ink.inkweave.codetree.feature.learn.Int8EmbeddingCosineSearch
import ink.inkweave.codetree.feature.learn.QuantizedVectorEntry

class DataExtractionAndInt8SearchTest {
    fun testDataExtractionRulesVerification() {
        val xml = """
            <data-extraction-rules>
                <cloud-backup disableIfNoEncryptionCapabilities="true">
                    <exclude domain="sharedpref" path="keystore_auth_prefs.xml" />
                    <include domain="database" path="learning_progress.db" />
                </cloud-backup>
                <device-transfer>
                    <exclude domain="sharedpref" path="keystore_auth_prefs.xml" />
                    <include domain="database" path="learning_progress.db" />
                </device-transfer>
            </data-extraction-rules>
        """.trimIndent()
        val result = DataExtractionRulesVerifier.verify(xml)
        check(result.valid && result.e2eeEnabled) { "DataExtractionRules validation failed: $result" }
    }

    fun testIncrementalVacuumBudget() {
        val skip = IncrementalVacuumScheduler.plan(totalPages = 1000, freelistPages = 100)
        check(!skip.shouldRun && skip.pagesToReclaim == 0)

        val run = IncrementalVacuumScheduler.plan(totalPages = 1000, freelistPages = 300)
        check(run.shouldRun && run.pagesToReclaim == 64)
    }

    fun testInt8CosineTopK() {
        val (q, qScale) = Int8EmbeddingCosineSearch.quantizeSymmetric(floatArrayOf(1.0f, 0.0f, 0.0f))
        val (a, aScale) = Int8EmbeddingCosineSearch.quantizeSymmetric(floatArrayOf(0.95f, 0.05f, 0.0f))
        val (b, bScale) = Int8EmbeddingCosineSearch.quantizeSymmetric(floatArrayOf(0.0f, 1.0f, 0.0f))
        val hits = Int8EmbeddingCosineSearch.topK(
            query = q,
            corpus = listOf(
                QuantizedVectorEntry("b", b, bScale),
                QuantizedVectorEntry("a", a, aScale),
            ),
            k = 1,
        )
        check(hits.single().id == "a" && qScale > 0f)
    }
}
