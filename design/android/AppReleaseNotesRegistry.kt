// 应用内版本更新说明与里程碑摘要注册表。
package ink.inkweave.codetree.core.common

data class ReleaseNoteEntry(
    val versionName: String,
    val titleZh: String,
    val highlightsZh: List<String>,
)

object AppReleaseNotesRegistry {
    private val entries = listOf(
        ReleaseNoteEntry(
            versionName = "v0.39.0",
            titleZh = "闪卡复习、小地图导航与 62 套知识库",
            highlightsZh = listOf(
                "新增闪卡翻面复习界面与知识云缩略小地图坐标计算",
                "扩充 Terraform IaC、计算几何与 Python 运行时内幕三套知识包",
            ),
        ),
        ReleaseNoteEntry(
            versionName = "v0.38.0",
            titleZh = "LWW 笔记合并与增量包差异同步",
            highlightsZh = listOf(
                "新增离线笔记 LWW 合并适配器与按文件哈希增量同步",
                "新增 gRPC 治理、供应链安全与高级字符串算法知识包",
            ),
        ),
    )

    fun latestFirst(): List<ReleaseNoteEntry> = entries
}
