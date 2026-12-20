package ink.inkweave.codetree.app

object AndroidSplashPreDrawSpec {
    fun keepOnScreen(seedLoaded: Boolean, elapsedMs: Long, maxHoldMs: Long = 1200L): Boolean {
        return !seedLoaded && elapsedMs < maxHoldMs
    }
}
