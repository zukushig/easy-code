package ink.inkweave.codetree.app

object Elf16KbPageAlignmentCheck {
    const val REQUIRED_PAGE_ALIGN_BYTES = 16384

    fun isCompliant(segmentAlignments: List<Int>): Boolean {
        return segmentAlignments.all { it >= REQUIRED_PAGE_ALIGN_BYTES && (it % REQUIRED_PAGE_ALIGN_BYTES == 0) }
    }
}
