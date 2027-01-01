package ink.inkweave.codetree.app

object GradleMirrorRepositoryConfig {
    val officialRepos = listOf("google()", "mavenCentral()")
    val cnMirrorRepos = listOf(
        "maven { url = uri(\"https://maven.aliyun.com/repository/google\") }",
        "maven { url = uri(\"https://maven.aliyun.com/repository/public\") }"
    )

    fun resolveRepositories(useCnMirrors: Boolean): List<String> {
        return if (useCnMirrors) cnMirrorRepos + officialRepos else officialRepos
    }
}
