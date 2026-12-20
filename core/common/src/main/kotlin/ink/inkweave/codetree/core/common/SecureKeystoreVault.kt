// Android Keystore 密钥隔离封装与日志脱敏工具，对应 docs/07-SECURITY-RELEASE.md。
package ink.inkweave.codetree.core.common

interface SecretVault {
    fun saveApiKey(alias: String, rawKey: String)
    fun readApiKey(alias: String): String?
    fun deleteApiKey(alias: String)
}

object SecretRedactor {
    fun mask(rawKey: String): String {
        val trimmed = rawKey.trim()
        if (trimmed.length <= 6) return "***"
        return "${trimmed.take(4)}***${trimmed.takeLast(2)}"
    }
}

class InMemorySecretVault : SecretVault {
    private val store = LinkedHashMap<String, String>()
    override fun saveApiKey(alias: String, rawKey: String) { store[alias] = rawKey }
    override fun readApiKey(alias: String): String? = store[alias]
    override fun deleteApiKey(alias: String) { store.remove(alias) }
}
