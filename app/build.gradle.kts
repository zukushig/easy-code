plugins {
    alias(libs.plugins.android.application)
    alias(libs.plugins.kotlin.android)
    alias(libs.plugins.kotlin.compose)
}

android {
    namespace = "ink.inkweave.codetree.app"
    compileSdk = 35
    defaultConfig {
        minSdk = 26
        applicationId = "ink.inkweave.codetree"
        targetSdk = 35
        versionCode = 20324
        versionName = "2.3.24"
        // AGP 8.7.2 不支持 androidResources.localeFilters（AGP 8.9+ 才有），
        // 用 defaultConfig.resourceConfigurations 声明保留的 locale 资源。
        resourceConfigurations += listOf("zh-rCN", "en")
    }
    signingConfigs {
        create("release") {
            val ksPath = System.getenv("CODETREE_KEYSTORE_PATH")
            if (!ksPath.isNullOrBlank()) {
                storeFile = file(ksPath)
                storePassword = System.getenv("CODETREE_STORE_PASSWORD")
                keyAlias = System.getenv("CODETREE_KEY_ALIAS")
                keyPassword = System.getenv("CODETREE_KEY_PASSWORD")
            }
        }
    }
    bundle {
        language { enableSplit = true }
        density { enableSplit = true }
        abi { enableSplit = true }
    }
    splits {
        abi {
            isEnable = true
            reset()
            include("arm64-v8a", "armeabi-v7a", "x86_64")
            isUniversalApk = true
        }
    }
    packaging { jniLibs { useLegacyPackaging = false } }
    buildTypes {
        release {
            signingConfig = signingConfigs.getByName(if (System.getenv("CODETREE_KEYSTORE_PATH").isNullOrBlank()) "debug" else "release")
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
        }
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
    implementation(libs.androidx.activity.compose)
    implementation(libs.androidx.core.ktx)
    implementation(libs.androidx.core.splashscreen)
    implementation(project(":core:designsystem"))
    implementation(project(":feature:learn"))
    implementation(project(":feature:dict"))
    implementation(project(":feature:terminal"))
    implementation(project(":feature:ai"))
    implementation(project(":feature:packs"))
    testImplementation(libs.junit4)
}
