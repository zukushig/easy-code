// 用户偏好设置序列化与边界夹紧器（主题、动效、仅 Wi-Fi 下载与每日 XP 目标）。
package ink.inkweave.codetree.core.common

import ink.inkweave.codetree.feature.packs.ReleaseChannel
import kotlinx.serialization.Serializable
import kotlinx.serialization.encodeToString
import kotlinx.serialization.json.Json

@Serializable
data class UserPreferences(
    val darkTheme: Boolean = false,
    val reduceMotion: Boolean = false,
    val wifiOnlyLargeDownloads: Boolean = true,
    val dailyXpGoal: Int = 50,
    val releaseChannel: ReleaseChannel = ReleaseChannel.STABLE,
)

object UserPreferenceStore {
    private val json = Json { prettyPrint = true; ignoreUnknownKeys = true }

    fun normalize(raw: UserPreferences): UserPreferences {
        return raw.copy(dailyXpGoal = raw.dailyXpGoal.coerceIn(10, 500))
    }

    fun encode(prefs: UserPreferences): String = json.encodeToString(normalize(prefs))

    fun decodeOrDefault(rawJson: String): UserPreferences {
        return runCatching {
            normalize(json.decodeFromString<UserPreferences>(rawJson))
        }.getOrElse { UserPreferences() }
    }
}
