package ink.inkweave.codetree.core.common

data class SemanticVersion(
    val major: Int,
    val minor: Int,
    val patch: Int,
) : Comparable<SemanticVersion> {
    init {
        require(major >= 0 && minor in 0..99 && patch in 0..99) {
            "SemanticVersion components out of Android versionCode bounds: $major.$minor.$patch"
        }
    }

    fun toVersionCode(): Int = major * 10_000 + minor * 100 + patch

    fun toVersionName(): String = "$major.$minor.$patch"

    override fun compareTo(other: SemanticVersion): Int =
        compareValuesBy(this, other, SemanticVersion::major, SemanticVersion::minor, SemanticVersion::patch)
}

object SemanticVersionCodeCodec {
    private val SEMVER_REGEX = Regex("""^v?(\d+)\.(\d+)\.(\d+)(?:[-+].*)?$""")

    fun parse(versionName: String): SemanticVersion {
        val match = SEMVER_REGEX.matchEntire(versionName.trim())
            ?: throw IllegalArgumentException("Invalid semantic version: $versionName")
        return SemanticVersion(
            major = match.groupValues[1].toInt(),
            minor = match.groupValues[2].toInt(),
            patch = match.groupValues[3].toInt(),
        )
    }

    fun encodeVersionCode(versionName: String): Int = parse(versionName).toVersionCode()

    fun decodeVersionCode(versionCode: Int): SemanticVersion {
        require(versionCode >= 10_000) {
            "Legacy or invalid 5-digit versionCode (<10000): $versionCode"
        }
        val major = versionCode / 10_000
        val minor = (versionCode % 10_000) / 100
        val patch = versionCode % 100
        return SemanticVersion(major, minor, patch)
    }
}
