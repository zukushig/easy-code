package ink.inkweave.codetree.app

import ink.inkweave.codetree.feature.learn.OfflineReleaseAssetManifest
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class ReleaseBundleAndSigningTest {
    @Test
    fun resolvesApkAndAabTasksAndValidatesSigningAndManifest() {
        val spec = AndroidAppBundleReleaseSpec.defaultSplitConfig
        assertEquals("assembleRelease", spec.resolveGradleTask(AndroidArtifactFormat.APK, isRelease = true))
        assertEquals("bundleRelease", spec.resolveGradleTask(AndroidArtifactFormat.AAB, isRelease = true))
        assertTrue(spec.fitsPlayBundleLimit(18.5))

        val fallback = ReleaseSigningEnvValidator.evaluate(emptyMap())
        assertEquals("debug", fallback.signingConfigName)
        assertFalse(fallback.usesReleaseKeystore)
        assertEquals(4, fallback.missingKeys.size)

        val configured = ReleaseSigningEnvValidator.evaluate(
            mapOf(
                "CODETREE_KEYSTORE_PATH" to "/secure/release.jks",
                "CODETREE_STORE_PASSWORD" to "pw",
                "CODETREE_KEY_ALIAS" to "codetree",
                "CODETREE_KEY_PASSWORD" to "kpw",
            ),
        )
        assertEquals("release", configured.signingConfigName)
        assertTrue(configured.usesReleaseKeystore)

        val manifest = OfflineReleaseAssetManifest(
            applicationId = "ink.inkweave.codetree",
            versionCode = AndroidAppBundleReleaseSpec.RELEASE_VERSION_CODE,
            versionName = AndroidAppBundleReleaseSpec.RELEASE_VERSION_NAME,
            bundledPackCount = 344,
        )
        assertTrue(manifest.isReleaseReady(expectedMinimumPacks = 344))
    }
}
