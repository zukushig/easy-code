package ink.inkweave.codetree.core.network

data class CtLogEntry(
    val logId: String,
    val operatorName: String,
    val status: String,
)

data class CtPolicyEvaluation(
    val compliant: Boolean,
    val distinctOperators: Int,
)

object CertificateTransparencyLogStore {
    val DEFAULT_BUNDLED_LOGS = listOf(
        CtLogEntry(logId = "argon2026h2", operatorName = "Google", status = "usable"),
        CtLogEntry(logId = "nimbus2026", operatorName = "Cloudflare", status = "usable"),
        CtLogEntry(logId = "yeti2026", operatorName = "DigiCert", status = "usable"),
    )

    fun evaluateSctDiversity(presentedLogIds: List<String>, trustedLogs: List<CtLogEntry> = DEFAULT_BUNDLED_LOGS): CtPolicyEvaluation {
        val usableById = trustedLogs.filter { it.status == "usable" }.associateBy { it.logId }
        val operators = presentedLogIds.mapNotNull { usableById[it]?.operatorName }.toSet()
        return CtPolicyEvaluation(
            compliant = operators.size >= 2,
            distinctOperators = operators.size,
        )
    }
}
