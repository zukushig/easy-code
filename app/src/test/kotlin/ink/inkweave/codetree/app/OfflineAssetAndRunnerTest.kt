package ink.inkweave.codetree.app

import ink.inkweave.codetree.feature.packs.OfflinePackAssetLoader
import ink.inkweave.codetree.feature.terminal.AndroidIdeCodeRunnerBridge
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class OfflineAssetAndRunnerTest {
    @Test
    fun inspectsOfflineSeedCatalogAndBundledPacks() {
        val summary = OfflinePackAssetLoader.inspectAssetPaths(
            setOf(
                "seed/core.seed/manifest.json",
                "catalog-index.json",
                "packs/devtools.gradle-android-apk/manifest.json"
            )
        )
        assertTrue(summary.hasSeedManifest)
        assertTrue(summary.hasCatalogIndex)
        assertEquals(listOf("devtools.gradle-android-apk"), summary.bundledPackIds)
    }

    @Test
    fun validatesSigningEnvAndNativeRunner() {
        val signing = ApkReleaseSigningEnv("/keys/release.jks", "codetree", true, true)
        assertTrue(signing.isComplete())
        val res = AndroidIdeCodeRunnerBridge.evaluateLocally("print('apk-ready')")
        assertEquals(0, res.exitCode)
        assertEquals("apk-ready", res.stdout)
    }
}
