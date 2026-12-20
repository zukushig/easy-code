package ink.inkweave.codetree.app

import ink.inkweave.codetree.core.common.KeystoreBackend
import ink.inkweave.codetree.core.common.StrongBoxKeyPolicy
import ink.inkweave.codetree.core.common.StrongBoxKeyPolicyResolver
import ink.inkweave.codetree.feature.ai.TokenHealingPrefixMasker
import ink.inkweave.codetree.feature.learn.ManacherPalindromeScanner
import org.junit.Assert.assertEquals
import org.junit.Test

class StrongBoxTokenHealingAndManacherTest {
    @Test
    fun strongBoxResolverFallsBackToTeeWhenAbsent() {
        val policy = StrongBoxKeyPolicy(
            preferStrongBoxBacked = true,
            allowTeeFallback = true,
            requireUserAuthBiometricStrong = true,
            invalidateOnNewEnrollment = true,
            minRsaKeyBits = 2048,
        )
        assertEquals(
            KeystoreBackend.TEE,
            StrongBoxKeyPolicyResolver.resolveBackend(policy, hasStrongBox = false, hasTee = true, requestedRsaBits = 2048),
        )
        assertEquals(
            KeystoreBackend.REJECTED,
            StrongBoxKeyPolicyResolver.resolveBackend(policy, hasStrongBox = true, hasTee = true, requestedRsaBits = 1024),
        )
    }

    @Test
    fun tokenHealingMaskerFiltersMatchingPrefixIds() {
        val vocab = listOf("sqlite_wal", "sqlite_upsert", "json_extract")
        assertEquals(listOf(0, 1), TokenHealingPrefixMasker.allowedTokenIds(vocab, "sqlite_"))
    }

    @Test
    fun manacherFindsExactLongestPalindrome() {
        assertEquals("bab", ManacherPalindromeScanner.longestPalindrome("babad"))
        assertEquals("bb", ManacherPalindromeScanner.longestPalindrome("cbbd"))
    }
}
