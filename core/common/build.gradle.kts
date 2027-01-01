plugins {
    alias(libs.plugins.android.library)
    alias(libs.plugins.kotlin.android)
    alias(libs.plugins.kotlin.compose)
    alias(libs.plugins.kotlin.serialization)
}

android {
    namespace = "ink.inkweave.codetree.core.common"
    compileSdk = 35
    defaultConfig {
        minSdk = 26
    }
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    kotlinOptions { jvmTarget = "17" }
}

dependencies {
    implementation(platform(libs.androidx.compose.bom))
    implementation(libs.androidx.compose.ui)
    implementation(libs.androidx.compose.material3)
    implementation(project(":core:model"))
    implementation(libs.kotlinx.serialization.json)
    testImplementation(project(":core:database"))
    testImplementation(project(":feature:terminal"))
    testImplementation(project(":feature:packs"))
    testImplementation(project(":feature:ai"))
    testImplementation(project(":feature:dict"))
    testImplementation(libs.junit4)
}
