package ink.inkweave.codetree.app

import ink.inkweave.codetree.feature.learn.StudyAudioPlaybackState
import ink.inkweave.codetree.feature.learn.StudyAudioSession
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class AudioAndWidgetSpecTest {
    @Test
    fun clampsAudioSpeedAndFormatsWidgetStreak() {
        val audio = StudyAudioSession("kcoro.structured-scope", StudyAudioPlaybackState.PLAYING)
            .withSpeed(2.5f)
        assertEquals(2.0f, audio.speed, 0.001f)

        val widget = StudyGlanceWidgetState(14, "KSP 增量编译", "codetree://topic/ksp.isolating-incremental")
        assertTrue("14" in widget.streakBadgeText())
    }

    @Test
    fun verifiesDataExtractionExclusionXml() {
        val xml = "<data-extraction-rules><cloud-backup><exclude domain=\"database\" path=\"secret_vault.db\" /></cloud-backup></data-extraction-rules>"
        assertTrue(DataExtractionPolicyVerifier.excludesSensitiveVault(xml))
    }
}
