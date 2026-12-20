package ink.inkweave.codetree.app

import ink.inkweave.codetree.core.common.SqliteWalCheckpointAdvisor
import ink.inkweave.codetree.core.common.WalCheckpointMode
import ink.inkweave.codetree.feature.ai.PagedKvBlockAllocator
import ink.inkweave.codetree.feature.learn.HeavyLightPathQuerySolver
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class WalPagedKvAndHldTest {
    @Test
    fun `wal checkpoint advisor picks passive with readers and truncate when idle`() {
        val passive = SqliteWalCheckpointAdvisor.advise(walPages = 2200, activeReaders = 1)
        assertEquals(WalCheckpointMode.PASSIVE, passive.mode)

        val truncate = SqliteWalCheckpointAdvisor.advise(walPages = 2200, activeReaders = 0, freelistPages = 300)
        assertEquals(WalCheckpointMode.TRUNCATE, truncate.mode)
        assertTrue(truncate.shouldRunIncrementalVacuum)
    }

    @Test
    fun `paged kv allocator handles copy-on-write and release cleanly`() {
        val allocator = PagedKvBlockAllocator(totalBlocks = 4)
        val shared = allocator.allocateBlock()
        allocator.retainBlock(shared)
        assertEquals(2, allocator.refCountOf(shared))

        val branched = allocator.copyOnWriteIfShared(shared)
        assertNotEquals(shared, branched)
        assertEquals(1, allocator.refCountOf(shared))
        assertEquals(1, allocator.refCountOf(branched))

        allocator.releaseBlock(shared)
        allocator.releaseBlock(branched)
        assertEquals(4, allocator.availableBlocks())
    }

    @Test
    fun `heavy light decomposition computes exact path sum`() {
        val values = intArrayOf(10, 20, 30, 40, 50)
        val edges = listOf(0 to 1, 0 to 2, 1 to 3, 1 to 4)
        val solver = HeavyLightPathQuerySolver(values, edges, root = 0)
        assertEquals(10 + 20 + 40 + 30, solver.queryPathSum(3, 2))
        assertEquals(40 + 20 + 50, solver.queryPathSum(3, 4))
    }
}
