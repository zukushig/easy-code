package ink.inkweave.codetree.core.common

data class NativeLibSegmentSpec(
    val libraryName: String,
    val abi: String,
    val pageAlignmentBytes: Long,
) {
    fun is16KbAligned(): Boolean = pageAlignmentBytes >= 16_384L && pageAlignmentBytes % 16_384L == 0L
}

object Elf16KbAlignmentChecker {
    const val REQUIRED_PAGE_SIZE_BYTES: Long = 16_384L

    fun findNonCompliantLibraries(segments: List<NativeLibSegmentSpec>): List<String> =
        segments.filterNot { it.is16KbAligned() }.map { "${it.abi}/${it.libraryName}" }

    fun verifyGradlePackagingFlags(appBuildGradleText: String): Boolean =
        "useLegacyPackaging = false" in appBuildGradleText
}
