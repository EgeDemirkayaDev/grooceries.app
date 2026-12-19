plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Kurye uygulaması müşteri uygulamasıyla aynı telefona kurulabilsin diye
// ayrı kimlik ve ad alır. Hangisinin derlendiğini -t seçeneği belirler.
val kuryeUygulamasi =
    (project.findProperty("target") as String?)?.endsWith("main_kurye.dart") == true

android {
    namespace = "com.example.grooceries"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.example.grooceries"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        if (kuryeUygulamasi) applicationIdSuffix = ".kurye"
        manifestPlaceholders["uygulamaAdi"] =
            if (kuryeUygulamasi) "Grooceries Kurye" else "Grooceries"
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}
