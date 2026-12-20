// 应用入口 MainActivity：连接 ViewModel、主题切换回调与 InkWeaveAppShell。
package ink.inkweave.codetree.app

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue

class MainActivity : ComponentActivity() {
    private val viewModel by lazy { InkWeaveViewModel() }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContent {
            val state by viewModel.uiState.collectAsState()
            InkWeaveAppShell(
                darkTheme = state.darkTheme,
                reduceMotion = state.reduceMotion,
                activePackTitle = state.activePackId,
                masteredCount = state.masteredCount,
                totalTopicsInPack = state.topics.size,
                totalTermsInPack = state.terms.size,
                onToggleDarkTheme = viewModel::setDarkTheme,
                onToggleReduceMotion = viewModel::setReduceMotion,
            )
        }
    }
}
