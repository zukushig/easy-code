package ink.inkweave.codetree.feature.packs

data class PackSchemaMigrationPlan(
    val compatible: Boolean,
    val steps: List<String>,
    val blockReason: String? = null
)

object OfflinePackMigrationPlan {
    fun plan(
        fromSchemaVersion: Int,
        toSchemaVersion: Int,
        packPluginApiVersion: Int,
        supportedPluginApiVersion: Int = 1
    ): PackSchemaMigrationPlan {
        if (packPluginApiVersion > supportedPluginApiVersion) {
            return PackSchemaMigrationPlan(
                compatible = false,
                steps = emptyList(),
                blockReason = "需要更高版本的客户端插件接口 ($packPluginApiVersion > $supportedPluginApiVersion)"
            )
        }
        if (fromSchemaVersion > toSchemaVersion) {
            return PackSchemaMigrationPlan(
                compatible = false,
                steps = emptyList(),
                blockReason = "不支持从较新数据结构降级 ($fromSchemaVersion -> $toSchemaVersion)"
            )
        }
        val steps = (fromSchemaVersion until toSchemaVersion).map { v ->
            "migrate_v${v}_to_v${v + 1}"
        }
        return PackSchemaMigrationPlan(compatible = true, steps = steps)
    }
}
