// 应用入口 MainActivity：连接 ViewModel、内置 core.seed 加载与 InkWeaveAppShell。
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
            )
        }
    }
}
