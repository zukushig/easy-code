package ink.inkweave.codetree.feature.terminal

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class IdeGitAndSplitTest {
    @Test
    fun stagesAndCommitsChangedFiles() {
        var state = IdeGitWorkspaceState(
            changes = listOf(
                GitFileChange("main.py", 4, 1, staged = false),
                GitFileChange("test_main.py", 2, 0, staged = false)
            )
        )
        state = IdeGitStagingEngine.toggleStage(state, "main.py")
        assertTrue(state.changes.first { it.path == "main.py" }.staged)
        state = IdeGitStagingEngine.commitStaged(state, "feat: add binary search")
        assertEquals(1, state.commits.size)
        assertEquals(1, state.changes.size)
    }

    @Test
    fun movesTabIntoVerticalSplitPane() {
        val layout = IdeSplitEditorLayoutState(primaryTabs = listOf("main.py", "utils.py"))
            .moveTabToSecondary("utils.py")
        assertEquals(SplitMode.VERTICAL_SPLIT, layout.mode)
        assertEquals(listOf("main.py"), layout.primaryTabs)
        assertEquals(listOf("utils.py"), layout.secondaryTabs)
        assertEquals(1, layout.activePane)
    }
}
