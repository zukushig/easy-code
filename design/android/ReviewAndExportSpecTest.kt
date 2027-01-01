package ink.inkweave.codetree.app

import ink.inkweave.codetree.feature.learn.StudyExportRecord
import ink.inkweave.codetree.feature.learn.StudyProgressCsvExporter
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class ReviewAndExportSpecTest {
    @Test
    fun enforcesReviewQuotaAndSplashTimeout() {
        assertTrue(PlayInAppReviewGate.shouldPrompt(completedTopics = 10, daysSinceLastPrompt = 45, inActiveIdeSession = false))
        assertFalse(PlayInAppReviewGate.shouldPrompt(completedTopics = 10, daysSinceLastPrompt = 45, inActiveIdeSession = true))
        assertFalse(AndroidSplashPreDrawSpec.keepOnScreen(seedLoaded = false, elapsedMs = 1300L))
    }

    @Test
    fun escapesCsvTitlesCorrectly() {
        val csv = StudyProgressCsvExporter.toCsv(
            listOf(StudyExportRecord("kcoro.scope", "Kotlin, Coroutines", 100, 15))
        )
        assertTrue("\"Kotlin, Coroutines\"" in csv)
    }
}
