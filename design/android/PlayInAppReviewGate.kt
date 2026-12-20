package ink.inkweave.codetree.app

object PlayInAppReviewGate {
    fun shouldPrompt(
        completedTopics: Int,
        daysSinceLastPrompt: Int,
        inActiveIdeSession: Boolean
    ): Boolean {
        return !inActiveIdeSession && completedTopics >= 7 && daysSinceLastPrompt >= 30
    }
}
