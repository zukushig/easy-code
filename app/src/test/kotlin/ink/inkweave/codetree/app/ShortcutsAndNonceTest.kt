package ink.inkweave.codetree.app

import ink.inkweave.codetree.core.common.PlayIntegrityNonceGenerator
import ink.inkweave.codetree.feature.learn.HnswVectorIndexStub

class ShortcutsAndNonceTest {
    fun testShortcutsXmlValidation() {
        val xml = """
            <shortcuts xmlns:android="http://schemas.android.com/apk/res/android">
                <shortcut android:shortcutId="open_hotspots">
                    <intent android:data="codetree://hotspots" />
                </shortcut>
                <shortcut android:shortcutId="open_packs">
                    <intent android:data="codetree://packs" />
                </shortcut>
                <shortcut android:shortcutId="open_terminal">
                    <intent android:data="codetree://terminal" />
                </shortcut>
            </shortcuts>
        """.trimIndent()
        check(AppShortcutsRegistry.validateXml(xml)) { "Shortcuts XML missing required entries" }
    }

    fun testPlayIntegrityNonceFormat() {
        val nonce = PlayIntegrityNonceGenerator.generate("sync_pack:v2.3.3")
        check(PlayIntegrityNonceGenerator.isValidFormat(nonce)) { "Invalid Play Integrity nonce: $nonce" }
    }

    fun testHnswVectorSearchTopK() {
        val index = HnswVectorIndexStub(maxNeighbors = 8)
        index.insert("pack.a", floatArrayOf(1f, 0f, 0f), maxLayer = 1)
        index.insert("pack.b", floatArrayOf(0f, 1f, 0f), maxLayer = 0)
        val hits = index.searchTopK(floatArrayOf(0.9f, 0.1f, 0f), efSearch = 4, k = 1)
        check(hits.single().first == "pack.a")
    }
}
