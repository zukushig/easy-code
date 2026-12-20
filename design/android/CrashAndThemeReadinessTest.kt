package ink.inkweave.codetree.app

import ink.inkweave.codetree.core.common.AndroidCrashRedactor
import ink.inkweave.codetree.core.designsystem.DynamicMaterialYouThemeSpec
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class CrashAndThemeReadinessTest {
    @Test
    fun redactsSecretsFromCrashLogs() {
        val raw = "IllegalStateException token=Bearer sk-secret-123 user=dev@example.com"
        val clean = AndroidCrashRedactor.redact(raw)
        assertFalse("sk-secret-123" in clean)
        assertFalse("dev@example.com" in clean)
        assertTrue("[REDACTED]" in clean)
    }

    @Test
    fun checksDynamicColorAnd16KbAlignment() {
        assertTrue(DynamicMaterialYouThemeSpec.resolve(34, darkTheme = true, userPrefersDynamic = true).useDynamicColor)
        assertFalse(DynamicMaterialYouThemeSpec.resolve(29, darkTheme = true, userPrefersDynamic = true).useDynamicColor)
        assertTrue(Elf16KbPageAlignmentCheck.isCompliant(listOf(16384, 65536)))
        assertFalse(Elf16KbPageAlignmentCheck.isCompliant(listOf(4096)))
    }
}
