package ink.inkweave.codetree.app

import ink.inkweave.codetree.core.common.BundledAssetChecksumEntry
import ink.inkweave.codetree.core.common.OfflineAssetChecksumVerifier
import ink.inkweave.codetree.feature.learn.OfflineReviewCadencePlanner
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class AssetChecksumAndStartupTest {
    @Test
    fun verifiesOfflineAssetsStartupGateAndReviewCadence() {
        val payload = "codetree-v1.1.0-catalog".toByteArray()
        val entry = BundledAssetChecksumEntry(
            path = "catalog-index.json",
            sha256 = OfflineAssetChecksumVerifier.sha256Hex(payload),
            sizeBytes = payload.size.toLong(),
        )
        val initializer = AndroidAppStartupInitializer { path ->
            if (path == "catalog-index.json") payload else null
        }
        val okBoot = initializer.initializeOfflineFirst(listOf(entry), networkAvailable = false)
        assertTrue(okBoot.ready)
        assertTrue(okBoot.failedAssetPaths.isEmpty())
        assertFalse(okBoot.scheduleBackgroundSync)

        val badEntry = entry.copy(sizeBytes = payload.size.toLong() + 1)
        val failBoot = initializer.initializeOfflineFirst(listOf(badEntry), networkAvailable = true)
        assertFalse(failBoot.ready)
        assertEquals(listOf("catalog-index.json"), failBoot.failedAssetPaths)

        val plan = OfflineReviewCadencePlanner.planNextSession(
            lastReviewedDayByTopic = mapOf("ccmp.strong-skipping-mode" to 100L, "camx.yuv420-row-stride" to 105L),
            todayEpochDay = 106L,
            intervalDays = 3L,
            completedToday = 3,
        )
        assertEquals(listOf("ccmp.strong-skipping-mode"), plan.dueTopicIds)
        assertTrue(plan.dailyGoalMet)
    }
}
