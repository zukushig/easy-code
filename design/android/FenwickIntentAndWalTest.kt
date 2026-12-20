package ink.inkweave.codetree.app

import ink.inkweave.codetree.core.common.IntentRedirectionSanitizer
import ink.inkweave.codetree.core.data.WalCheckpointCoordinator
import ink.inkweave.codetree.core.data.WalCheckpointMode
import ink.inkweave.codetree.feature.learn.FenwickProgressTracker

class FenwickIntentAndWalTest {
    fun testFenwickRangeQueries() {
        val tracker = FenwickProgressTracker(size = 10)
        tracker.add(2, 3)
        tracker.add(5, 4)
        tracker.add(7, 2)
        check(tracker.prefixSum(5) == 7)
        check(tracker.rangeSum(3, 7) == 6)
    }

    fun testIntentSanitization() {
        val stripped = IntentRedirectionSanitizer.stripUriGrantFlags(0x10000003)
        check((stripped and 0x3) == 0)
        val safe = IntentRedirectionSanitizer.filterAllowlistedExtras(
            mapOf("topicId" to "core.seed", "evilParcel" to 123),
        )
        check(safe == mapOf("topicId" to "core.seed"))
    }

    fun testWalCheckpointModeSelection() {
        val truncate = WalCheckpointCoordinator.decide(walFrames = 1200, isAppIdle = true, hasActiveReaders = false)
        check(truncate.mode == WalCheckpointMode.TRUNCATE)
        val passive = WalCheckpointCoordinator.decide(walFrames = 1200, isAppIdle = false, hasActiveReaders = true)
        check(passive.mode == WalCheckpointMode.PASSIVE)
    }
}
