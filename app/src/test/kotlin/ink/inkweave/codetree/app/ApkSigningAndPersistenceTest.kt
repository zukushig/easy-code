package ink.inkweave.codetree.app

import ink.inkweave.codetree.feature.terminal.AndroidIdeWorkspacePersistence
import ink.inkweave.codetree.feature.terminal.PersistedIdeWorkspace
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class ApkSigningAndPersistenceTest {
    @Test
    fun resolvesReleaseSigningAndAbiOutputs() {
        assertNull(ApkReleaseSigningConfig.resolveFromEnv(emptyMap()))
        val creds = ApkReleaseSigningConfig.resolveFromEnv(
            mapOf(
                "CODETREE_KEYSTORE_PATH" to "/keys/release.jks",
                "CODETREE_STORE_PASSWORD" to "secret",
                "CODETREE_KEY_ALIAS" to "codetree",
                "CODETREE_KEY_PASSWORD" to "secret"
            )
        )
        assertNotNull(creds)
        assertEquals(4, ApkReleaseSigningConfig.expectedApkNames("0.87.0").size)
    }

    @Test
    fun baselineProfileAndIdePersistenceRoundTrip() {
        val profile = "HSPL/ink/inkweave/codetree/app/MainActivity;->onCreate(Landroid/os/Bundle;)V\n" +
            "HSPL/ink/inkweave/codetree/app/InkWeaveAppShellKt;->InkWeaveAppShell()V\n" +
            "HSPL/ink/inkweave/codetree/feature/ui/DesktopIdeWorkspaceScreenKt;->DesktopIdeWorkspaceScreen()V"
        assertTrue(AndroidBaselineProfileVerifier.missingStartupRules(profile).isEmpty())

        val orig = PersistedIdeWorkspace("utils.py", listOf("main.py", "utils.py"), setOf(3, 8), 16)
        assertEquals(orig, AndroidIdeWorkspacePersistence.decode(AndroidIdeWorkspacePersistence.encode(orig)))
    }
}
