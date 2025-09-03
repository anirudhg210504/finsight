plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    // END: FlutterFire Configuration
    id("org.jetbrains.kotlin.android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.finsight" // ✅ Your package name
    compileSdk = 36                    // ✅ Bump to latest required by url_launcher_android
    ndkVersion = flutter.ndkVersion

    defaultConfig {
        applicationId = "com.example.finsight"

        // ✅ Ensure minSdk is compatible with sms_advanced + permission_handler
        minSdk = flutter.minSdkVersion
        targetSdk = 36                 // ✅ Match compileSdk
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    compileOptions {
        // ✅ Modern Java version (no more Java 8 warnings)
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = "11"
    }

    buildTypes {
        release {
            // TODO: Add your own signing config before publishing
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}
