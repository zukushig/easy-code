package ink.inkweave.codetree.feature.ai

class PagedKvBlockAllocator(private val totalBlocks: Int) {
    private val freePool = ArrayDeque<Int>((0 until totalBlocks).toList())
    private val refCounts = IntArray(totalBlocks)

    fun availableBlocks(): Int = freePool.size

    fun allocateBlock(): Int {
        check(freePool.isNotEmpty()) { "KV block pool exhausted" }
        val blockId = freePool.removeFirst()
        refCounts[blockId] = 1
        return blockId
    }

    fun retainBlock(blockId: Int) {
        require(blockId in 0 until totalBlocks && refCounts[blockId] > 0) { "Invalid blockId: $blockId" }
        refCounts[blockId] += 1
    }

    fun copyOnWriteIfShared(blockId: Int): Int {
        require(blockId in 0 until totalBlocks && refCounts[blockId] > 0) { "Invalid blockId: $blockId" }
        if (refCounts[blockId] == 1) return blockId
        refCounts[blockId] -= 1
        return allocateBlock()
    }

    fun releaseBlock(blockId: Int) {
        require(blockId in 0 until totalBlocks && refCounts[blockId] > 0) { "Invalid blockId: $blockId" }
        refCounts[blockId] -= 1
        if (refCounts[blockId] == 0) {
            freePool.addLast(blockId)
        }
    }

    fun refCountOf(blockId: Int): Int = refCounts[blockId]
}
