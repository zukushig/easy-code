package ink.inkweave.codetree.feature.terminal

enum class BackNavigationAction {
    POP_IMMEDIATELY,
    PROMPT_SAVE_DIRTY_BUFFER
}

object PredictiveBackHandlerSpec {
    fun evaluateBackPress(dirtyFiles: Set<String>): BackNavigationAction {
        return if (dirtyFiles.isEmpty()) {
            BackNavigationAction.POP_IMMEDIATELY
        } else {
            BackNavigationAction.PROMPT_SAVE_DIRTY_BUFFER
        }
    }
}
