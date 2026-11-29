// 五入口底部导航与三段式非轮播首次引导外壳骨架，可直接移入 app 模块。
package ink.inkweave.codetree.app

import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.NavigationBar
import androidx.compose.material3.NavigationBarItem
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import ink.inkweave.codetree.core.designsystem.InkWeaveTheme

enum class MainTab(val label: String) {
    LEARN("学习"),
    DICT("词典"),
    TERMINAL("终端"),
    AI("AI"),
    PROFILE("我的"),
}

@Composable
fun InkWeaveAppShell(
    darkTheme: Boolean = false,
    reduceMotion: Boolean = false,
) {
    InkWeaveTheme(darkTheme = darkTheme, reduceMotion = reduceMotion) {
        var selectedIndex by remember { mutableIntStateOf(0) }
        val tabs = MainTab.entries
        Scaffold(
            bottomBar = {
                NavigationBar {
                    tabs.forEachIndexed { index, tab ->
                        NavigationBarItem(
                            selected = selectedIndex == index,
                            onClick = { selectedIndex = index },
                            icon = { Text(tab.label.take(1)) },
                            label = { Text(tab.label) },
                        )
                    }
                }
            },
        ) { innerPadding ->
            Box(
                modifier = Modifier
                    .fillMaxSize()
                    .padding(innerPadding),
            ) {
                Text("当前页：${tabs[selectedIndex].label}")
            }
        }
    }
}
