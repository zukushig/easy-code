package ink.inkweave.codetree.feature.terminal

data class GitFileChange(
    val path: String,
    val addedLines: Int,
    val removedLines: Int,
    val staged: Boolean = false
)

data class GitCommitRecord(
    val shortHash: String,
    val message: String,
    val filesCount: Int
)

data class IdeGitWorkspaceState(
    val branch: String = "main",
    val changes: List<GitFileChange> = emptyList(),
    val commits: List<GitCommitRecord> = emptyList()
)

object IdeGitStagingEngine {
    fun toggleStage(state: IdeGitWorkspaceState, path: String): IdeGitWorkspaceState {
        val next = state.changes.map { if (it.path == path) it.copy(staged = !it.staged) else it }
        return state.copy(changes = next)
    }

    fun commitStaged(state: IdeGitWorkspaceState, message: String): IdeGitWorkspaceState {
        val trimmed = message.trim()
        val stagedFiles = state.changes.filter { it.staged }
        if (trimmed.isEmpty() || stagedFiles.isEmpty()) return state
        val hash = ((state.commits.size + 1) * 2654435761L).toString(16).take(7)
        val record = GitCommitRecord(shortHash = hash, message = trimmed, filesCount = stagedFiles.size)
        return state.copy(
            changes = state.changes.filterNot { it.staged },
            commits = listOf(record) + state.commits
        )
    }
}
