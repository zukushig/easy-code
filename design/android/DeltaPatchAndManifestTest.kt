package ink.inkweave.codetree.app

import ink.inkweave.codetree.core.designsystem.AndroidHapticFeedbackSpec
import ink.inkweave.codetree.core.designsystem.IdeHapticEvent
import ink.inkweave.codetree.feature.packs.IncrementalPackDeltaApplier
import ink.inkweave.codetree.feature.packs.PackDeltaPatch
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class DeltaPatchAndManifestTest {
    @Test
    fun appliesIncrementalPackDelta() {
        val base = mapOf("t1" to "v1", "t2" to "v1")
        val updated = IncrementalPackDeltaApplier.apply(
            base,
            PackDeltaPatch("core.seed", upserts = mapOf("t2" to "v2", "t3" to "v1"), deletes = setOf("t1"))
        )
        assertFalse("t1" in updated)
        assertEquals("v2", updated["t2"])
        assertEquals("v1", updated["t3"])
    }

    @Test
    fun formatsBuildManifestAndHaptics() {
        val label = ApkBuildManifestReader.summarize(ApkBuildMetadata("ink.inkweave.codetree", 96, "0.96.0", 320))
        assertTrue("320 packs" in label)
        assertEquals("CONFIRM", AndroidHapticFeedbackSpec.constantName(IdeHapticEvent.QUIZ_PASSED))
    }
}
