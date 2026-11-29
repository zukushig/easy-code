// 统一导航路由契约与页面跳转表，连接五大核心 Tab 与详情子页。
package ink.inkweave.codetree.app

sealed interface AppRoute {
    data object Onboarding : AppRoute
    data object LearnCloud : AppRoute
    data class TopicDetail(val topicId: String) : AppRoute
    data object Dictionary : AppRoute
    data object Terminal : AppRoute
    data object AiAssistant : AppRoute
    data object PacksAndSync : AppRoute
    data object Achievements : AppRoute
}

class AppNavigator(initial: AppRoute = AppRoute.LearnCloud) {
    private val backStack = ArrayDeque<AppRoute>().apply { addLast(initial) }

    fun current(): AppRoute = backStack.last()

    fun navigate(route: AppRoute) {
        if (backStack.lastOrNull() != route) backStack.addLast(route)
    }

    fun popBack(): Boolean {
        if (backStack.size <= 1) return false
        backStack.removeLast()
        return true
    }
}
