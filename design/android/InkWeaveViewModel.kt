// 统一应用状态容器与单向数据流 ViewModel，对应 ADR-2026-004 与 02-ARCHITECTURE.md。
package ink.inkweave.codetree.app

import ink.inkweave.codetree.core.model.LearningPath
import ink.inkweave.codetree.core.model.Term
import ink.inkweave.codetree.core.model.Topic
import ink.inkweave.codetree.core.model.TopicEdge
import ink.inkweave.codetree.feature.learn.LearningProgressTracker
import ink.inkweave.codetree.feature.terminal.SafeTerminalEngine
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update

data class InkWeaveUiState(
    val activePackId: String = "core.seed",
    val topics: List<Topic> = emptyList(),
    val edges: List<TopicEdge> = emptyList(),
    val terms: List<Term> = emptyList(),
    val paths: List<LearningPath> = emptyList(),
    val selectedTopicId: String? = null,
    val masteredCount: Int = 0,
    val darkTheme: Boolean = false,
    val reduceMotion: Boolean = false,
)

class InkWeaveViewModel(
    private val progressTracker: LearningProgressTracker = LearningProgressTracker(),
    val terminalEngine: SafeTerminalEngine = SafeTerminalEngine(),
) {
    private val _uiState = MutableStateFlow(InkWeaveUiState())
    val uiState: StateFlow<InkWeaveUiState> = _uiState.asStateFlow()

    fun loadPack(
        packId: String,
        topics: List<Topic>,
        edges: List<TopicEdge>,
        terms: List<Term>,
        paths: List<LearningPath>,
    ) {
        _uiState.update {
            it.copy(
                activePackId = packId,
                topics = topics,
                edges = edges,
                terms = terms,
                paths = paths,
                selectedTopicId = topics.firstOrNull()?.id,
            )
        }
    }

    fun selectTopic(topicId: String) {
        progressTracker.markOpened(topicId)
        _uiState.update { it.copy(selectedTopicId = topicId) }
    }

    fun completeExercise(topicId: String) {
        progressTracker.markExercisePassed(topicId)
        _uiState.update { it.copy(masteredCount = progressTracker.masteredCount()) }
    }

    fun setDarkTheme(enabled: Boolean) {
        _uiState.update { it.copy(darkTheme = enabled) }
    }

    fun setReduceMotion(enabled: Boolean) {
        _uiState.update { it.copy(reduceMotion = enabled) }
    }
}
