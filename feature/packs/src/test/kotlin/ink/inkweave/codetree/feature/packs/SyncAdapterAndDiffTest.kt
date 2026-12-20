// LWW 笔记合并、增量包差异计算与墨猫状态映射单元测试。
package ink.inkweave.codetree.feature.packs

import ink.inkweave.codetree.core.common.TopicBookmarkSyncAdapter
import ink.inkweave.codetree.core.common.VersionedNoteRecord
import ink.inkweave.codetree.core.designsystem.InkyMascotMoodMapper
import ink.inkweave.codetree.core.designsystem.InkyMood
import org.junit.Assert.assertEquals
import org.junit.Test

class SyncAdapterAndDiffTest {
    @Test
    fun `lww sync adapter keeps newer timestamps and omits tombstones`() {
        val local = listOf(
            VersionedNoteRecord("t1", "old", 100L),
            VersionedNoteRecord("t2", "keep", 200L),
        )
        val incoming = listOf(
            VersionedNoteRecord("t1", "newer", 150L),
            VersionedNoteRecord("t2", "deleted", 250L, deleted = true),
        )
        val merged = TopicBookmarkSyncAdapter.mergeLww(local, incoming)
        assertEquals(1, merged.size)
        assertEquals("t1", merged[0].topicId)
        assertEquals("newer", merged[0].markdownBody)
    }

    @Test
    fun `pack diff calculator downloads only changed files`() {
        val local = listOf(
            ManifestFileRef("content/topics.json", "sha-same", 1000L),
            ManifestFileRef("content/legacy.json", "sha-old", 200L),
        )
        val remote = listOf(
            ManifestFileRef("content/topics.json", "sha-same", 1000L),
            ManifestFileRef("content/examples.json", "sha-new", 500L),
        )
        val plan = OfflinePackDiffCalculator.computeDelta(local, remote)
        assertEquals(listOf("content/examples.json"), plan.filesToDownload.map { it.path })
        assertEquals(listOf("content/topics.json"), plan.unchangedFiles)
        assertEquals(listOf("content/legacy.json"), plan.filesToDelete)
        assertEquals(500L, plan.downloadBytes)
    }

    @Test
    fun `inky mood mapper prioritizes sync error and quiz celebration`() {
        val err = InkyMascotMoodMapper.mapState(isOffline = true, hasSyncError = true, quizJustPassed = true, streakDays = 5)
        assertEquals(InkyMood.ALERT_ERROR, err.mood)

        val streak = InkyMascotMoodMapper.mapState(isOffline = false, hasSyncError = false, quizJustPassed = false, streakDays = 4)
        assertEquals(InkyMood.PROUD_STREAK, streak.mood)
    }
}
