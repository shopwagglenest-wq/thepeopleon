// by-code yuEZ
plugins {
    id("com.android.application")
    id("dev.flutter.flutter-gradle-plugin")
}

// Yayın anahtarı projenin dışında durur, yeri PEOPLEON_ANAHTAR değişkeniyle verilir
val anahtar = System.getenv("PEOPLEON_ANAHTAR")?.let { file(it) }

android {
    namespace = "com.thepeopleon.app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.thepeopleon.app"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }
    // Telefonların hepsi ARM işlemcilidir, bilgisayar işlemcisi için olan parçalar pakete girmez
    packaging { jniLibs { excludes += listOf("lib/x86_64/**", "lib/x86/**") } }
    androidResources { localeFilters += listOf("tr", "en", "ru", "de", "pl") }

    if (anahtar != null) signingConfigs.create("yayin") {
        val sifre = File(anahtar, "sifre.txt").readText().trim()
        storeFile = File(anahtar, "peopleon.jks")
        storePassword = sifre
        keyAlias = "peopleon"
        keyPassword = sifre
    }
    buildTypes {
        release { signingConfig = signingConfigs.findByName("yayin") ?: signingConfigs.getByName("debug") }
    }
}

kotlin {
    compilerOptions { jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17 }
}

flutter { source = "../.." }
