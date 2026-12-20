package ink.inkweave.codetree.app

import ink.inkweave.codetree.core.common.SemanticVersionCodeCodec
import ink.inkweave.codetree.core.data.AndroidBackupExclusionPolicy
import ink.inkweave.codetree.core.data.BackupRuleEntry
import ink.inkweave.codetree.feature.packs.R8KeepRulesVerifier

class VersionCodecAndBackupPolicyTest {
    fun testSemanticVersionCodeEncoding() {
        val code = SemanticVersionCodeCodec.encodeVersionCode("v2.3.1")
        check(code == 20301) { "Expected 20301, got $code" }
        check(code > 203) { "New versionCode must stay monotonically above legacy 203" }
        val decoded = SemanticVersionCodeCodec.decodeVersionCode(code)
        check(decoded.toVersionName() == "2.3.1")
    }

    fun testBackupPolicyExcludesSecretsAndKeepsProgress() {
        val entries = listOf(
            BackupRuleEntry(domain = "sharedpref", path = "keystore_auth_prefs.xml", included = false),
            BackupRuleEntry(domain = "file", path = "secrets/", included = false),
            BackupRuleEntry(domain = "database", path = "learning_progress.db", included = true),
            BackupRuleEntry(domain = "file", path = "hotspot_cache/", included = true),
        )
        val report = AndroidBackupExclusionPolicy.evaluate(entries)
        check(report.valid) { "Backup policy validation failed: $report" }
    }

    fun testR8KeepRulesCheck() {
        val rules = """
            -keep class ink.inkweave.codetree.** { *; }
            -keepattributes *Annotation*,Signature
            -keepclassmembers class * {
                kotlinx.serialization.KSerializer serializer(...);
            }
            -keepnames class **.${'$'}${'$'}serializer
        """.trimIndent()
        val result = R8KeepRulesVerifier.verify(rules)
        check(result.passed) { "Missing R8 rules: ${result.missingKeepTargets}" }
    }
}
