package ink.inkweave.codetree.feature.terminal

object HardwareKeyboardShortcutDispatcher {
    fun dispatch(ctrl: Boolean, shift: Boolean, keyName: String): String? {
        val k = keyName.trim().uppercase()
        return when {
            ctrl && shift && k == "P" -> "workbench.command_palette"
            ctrl && !shift && k == "S" -> "file.save"
            ctrl && !shift && k == "F" -> "search.find_in_workspace"
            !ctrl && !shift && k == "F5" -> "debug.continue"
            !ctrl && !shift && k == "F10" -> "debug.step_over"
            else -> null
        }
    }
}
