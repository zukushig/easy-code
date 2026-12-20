package ink.inkweave.codetree.app

import ink.inkweave.codetree.feature.learn.OfflinePackIntegrityVerifier
import ink.inkweave.codetree.feature.learn.PackFileDigestSpec
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class BuildPropertiesAndIntegrityTest {
    @Test
    fun validatesGradlePropertiesAbiEstimatesAndPackDigest() {
        val rendered = GradlePropertiesOptimizer.renderPropertiesFile()
        assertTrue(GradlePropertiesOptimizer.hasRequiredFlags(rendered))

        val estimates = AndroidSplitAbiSizeEstimator.estimateAll(offlinePacksMb = 18.0)
        assertEquals(4, estimates.size)
        assertTrue(estimates.all { it.fitsPlayStoreLimit() })

        val payload = "codetree-v0.99.0".toByteArray()
        val digest = OfflinePackIntegrityVerifier.sha256Hex(payload)
        val spec = PackFileDigestSpec("content/topics.json", digest, payload.size.toLong())
        assertTrue(OfflinePackIntegrityVerifier.verifyFile(spec, payload))
    }
}
