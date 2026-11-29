// 用户偏好边界夹紧序列化与知识包目录内存缓存单元测试。
package ink.inkweave.codetree.core.common

import ink.inkweave.codetree.feature.packs.CatalogPackSummary
import ink.inkweave.codetree.feature.packs.OfflinePackCatalogCache
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class PreferenceAndCatalogCacheTest {
    @Test
    fun `user preference store clamps daily xp goal and falls back safely`() {
        val encoded = UserPreferenceStore.encode(UserPreferences(darkTheme = true, dailyXpGoal = 9999))
        val decoded = UserPreferenceStore.decodeOrDefault(encoded)
        assertTrue(decoded.darkTheme)
        assertEquals(500, decoded.dailyXpGoal)

        val fallback = UserPreferenceStore.decodeOrDefault("{corrupted")
        assertEquals(50, fallback.dailyXpGoal)
    }

    @Test
    fun `catalog cache indexes by id and domain atomically`() {
        val cache = OfflinePackCatalogCache()
        cache.replaceAll(
            listOf(
                CatalogPackSummary("core.seed", "核心", "Core", "python", 16, 40000L, true),
                CatalogPackSummary("python.internals", "内幕", "Internals", "python", 6, 18000L, false),
            ),
        )
        assertEquals(22, cache.totalTopics())
        assertEquals(2, cache.listByDomain("python").size)
        assertEquals("核心", cache.findById("core.seed")?.titleZh)
    }
}
