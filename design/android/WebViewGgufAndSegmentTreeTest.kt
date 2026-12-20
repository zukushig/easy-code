package ink.inkweave.codetree.app

import ink.inkweave.codetree.core.network.WebViewSecurityPolicy
import ink.inkweave.codetree.core.network.WebViewSecurityPolicyEnforcer
import ink.inkweave.codetree.feature.ai.GgufHeaderMetadataReader
import ink.inkweave.codetree.feature.learn.SegmentTreeMasteryRangeIndex

class WebViewGgufAndSegmentTreeTest {
    fun testWebViewPolicyCompliance() {
        val compliant = WebViewSecurityPolicy(
            allowFileAccess = false,
            allowContentAccess = false,
            mixedContentMode = "NEVER_ALLOW",
            safeBrowsingEnabled = true,
            allowedOrigins = listOf("https://inkweave.ink"),
        )
        check(WebViewSecurityPolicyEnforcer.isCompliant(compliant))
        check(!WebViewSecurityPolicyEnforcer.isCompliant(compliant.copy(allowFileAccess = true)))
    }

    fun testGgufHeaderParsing() {
        val bytes = byteArrayOf('G'.code.toByte(), 'G'.code.toByte(), 'U'.code.toByte(), 'F'.code.toByte(), 3, 0, 0, 0)
        val summary = GgufHeaderMetadataReader.parseHeaderPrefix(bytes, rawDataOffset = 100L)
        check(summary.validMagic && summary.formatVersion == 3 && summary.aligned32ByteOffset == 128L)
    }

    fun testSegmentTreeLazyRangeSum() {
        val seg = SegmentTreeMasteryRangeIndex(n = 8)
        seg.rangeAdd(1, 4, 5)
        seg.rangeAdd(2, 6, 2)
        check(seg.rangeSum(1, 4) == 26)
        check(seg.rangeSum(0, 7) == 30)
    }
}
