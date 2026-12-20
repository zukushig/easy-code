package ink.inkweave.codetree.feature.packs

data class SemVer(
    val major: Int,
    val minor: Int,
    val patch: Int
) : Comparable<SemVer> {
    override fun compareTo(other: SemVer): Int =
        compareValuesBy(this, other, SemVer::major, SemVer::minor, SemVer::patch)
}

object PackManifestVersionComparator {
    fun parse(raw: String): SemVer? {
        val clean = raw.trim().removePrefix("v").substringBefore('-')
        val parts = clean.split('.')
        if (parts.size != 3) return null
        val maj = parts[0].toIntOrNull() ?: return null
        val min = parts[1].toIntOrNull() ?: return null
        val pat = parts[2].toIntOrNull() ?: return null
        if (maj < 0 || min < 0 || pat < 0) return null
        return SemVer(maj, min, pat)
    }

    fun isUpgradeAvailable(installedVersion: String, remoteVersion: String): Boolean {
        val inst = parse(installedVersion) ?: return false
        val rem = parse(remoteVersion) ?: return false
        return rem > inst
    }

    fun isAppCompatible(minAppVersion: String, currentAppVersion: String): Boolean {
        val minVer = parse(minAppVersion) ?: return false
        val curVer = parse(currentAppVersion) ?: return false
        return curVer >= minVer
    }
}
