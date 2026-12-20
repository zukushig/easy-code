pluginManagement {
    repositories {
        google(); mavenCentral(); gradlePluginPortal()
    }
}
dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories {
        google(); mavenCentral()
    }
}
rootProject.name = "InkWeave"
include(":app")
include(":core:common")
include(":core:database")
include(":core:designsystem")
include(":core:model")
include(":feature:ai")
include(":feature:dict")
include(":feature:learn")
include(":feature:packs")
include(":feature:terminal")
