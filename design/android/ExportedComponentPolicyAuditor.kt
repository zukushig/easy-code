package ink.inkweave.codetree.core.common

data class ComponentExportSpec(
    val componentName: String,
    val componentType: String,
    val exported: Boolean?,
)

object ExportedComponentPolicyAuditor {
    fun isManifestCompliant(
        components: List<ComponentExportSpec>,
        allowedExportedActivities: Set<String>,
        pendingIntentImmutable: Boolean,
        receiverNotExportedFlagSet: Boolean,
    ): Boolean {
        if (!pendingIntentImmutable || !receiverNotExportedFlagSet) return false
        for (c in components) {
            if (c.exported == null) return false
            if (c.exported) {
                if (c.componentType != "activity" || c.componentName !in allowedExportedActivities) {
                    return false
                }
            }
        }
        return true
    }
}
