package ink.inkweave.codetree.app

object ApkManifestContinuityVerifier {
    fun supportsFoldableAndHardwareKeyboard(manifestXml: String): Boolean {
        return "android:hardwareAccelerated=\"true\"" in manifestXml &&
            "orientation|screenSize|screenLayout|smallestScreenSize|keyboardHidden" in manifestXml
    }
}
