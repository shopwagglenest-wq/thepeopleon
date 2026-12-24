// by-code yuEZ
plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
}

android {
    namespace = "com.thepeopleon.app"
    compileSdk = 36
    defaultConfig {
        applicationId = "com.thepeopleon.app"
        minSdk = 26
        targetSdk = 36
        versionCode = 1
        versionName = "1.0.0"
        buildConfigField("String", "ADRES", "\"https://test.thepeopleon.com/uygulama\"")
    }
    buildFeatures { buildConfig = true }
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    kotlinOptions { jvmTarget = "17" }
    androidResources { localeFilters += listOf("tr", "en", "ru", "de", "pl") }
}

dependencies { implementation("androidx.core:core:1.16.0") }
