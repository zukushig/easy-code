package ink.inkweave.codetree.feature.learn

enum class StudyAudioPlaybackState {
    IDLE,
    BUFFERING,
    PLAYING,
    PAUSED
}

data class StudyAudioSession(
    val topicId: String,
    val state: StudyAudioPlaybackState = StudyAudioPlaybackState.IDLE,
    val positionMs: Long = 0L,
    val speed: Float = 1.0f
) {
    fun withSpeed(requested: Float): StudyAudioSession {
        return copy(speed = requested.coerceIn(0.75f, 2.0f))
    }
}
