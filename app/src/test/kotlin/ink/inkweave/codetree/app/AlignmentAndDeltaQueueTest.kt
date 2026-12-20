package ink.inkweave.codetree.app

import ink.inkweave.codetree.core.common.Elf16KbAlignmentChecker
import ink.inkweave.codetree.core.common.NativeLibSegmentSpec
import ink.inkweave.codetree.feature.packs.OfflinePackDeltaQueue
import ink.inkweave.codetree.feature.packs.PendingPackDelta
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class AlignmentAndDeltaQueueTest {
    @Test
    fun validates16KbAlignmentBuildProfileAndDeltaBudget() {
        val libs = listOf(
            NativeLibSegmentSpec("libsqlite3x.so", "arm64-v8a", 16_384L),
            NativeLibSegmentSpec("liblegacy.so", "x86_64", 4_096L),
        )
        assertEquals(listOf("x86_64/liblegacy.so"), Elf16KbAlignmentChecker.findNonCompliantLibraries(libs))
        assertTrue(Elf16KbAlignmentChecker.verifyGradlePackagingFlags("packaging { jniLibs { useLegacyPackaging = false } }"))

        val report = BuildProfileReport(
            applicationId = "ink.inkweave.codetree",
            versionCode = 201,
            versionName = "2.1.0",
            minSdk = 26,
            targetSdk = 35,
            abiTargets = listOf("arm64-v8a", "armeabi-v7a", "x86_64"),
            pageSize16KbAligned = true,
            bundledPackCount = 356,
        )
        assertTrue(report.isStoreReleaseCompliant())

        val schedule = OfflinePackDeltaQueue.scheduleWithinBudget(
            pending = listOf(
                PendingPackDelta("p1", 600L, priority = 10),
                PendingPackDelta("p2", 500L, priority = 5),
                PendingPackDelta("p3", 300L, priority = 8),
            ),
            availableBudgetBytes = 950L,
        )
        assertEquals(listOf("p1", "p3"), schedule.accepted.map { it.packId })
        assertEquals(listOf("p2"), schedule.deferred.map { it.packId })
        assertEquals(900L, schedule.totalScheduledBytes)
    }
}
