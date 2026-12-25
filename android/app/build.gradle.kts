import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Signing details for the real version. They live outside the project on purpose.
// Created by: dart run tool/create_signing_key.dart
val signingFile = File(System.getProperty("user.home"), ".collector-signing/key.properties")
val signing = Properties().apply {
    if (signingFile.exists()) signingFile.reader().use { load(it) }
}

android {
    namespace = "dev.snz.collector"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Never change this: Android would treat it as a new app with an empty database.
        applicationId = "dev.snz.collector"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        manifestPlaceholders["appLabel"] = "Collector"
        manifestPlaceholders["allowBackup"] = "true"
    }

    signingConfigs {
        if (signingFile.exists()) {
            create("release") {
                storeFile = signingFile.resolveSibling(signing.getProperty("storeFile"))
                storePassword = signing.getProperty("password")
                keyAlias = signing.getProperty("keyAlias")
                keyPassword = signing.getProperty("password")
            }
        }
    }

    buildTypes {
        // Development versions install beside the real one, with their own data.
        for (name in listOf("debug", "profile")) {
            getByName(name) {
                applicationIdSuffix = ".dev"
                manifestPlaceholders["appLabel"] = "Collector Dev"
                manifestPlaceholders["allowBackup"] = "false"
            }
        }
        release {
            signingConfig = signingConfigs.findByName("release")
        }
    }
}

// Without this, a missing key would produce an unsigned app that will not install.
tasks.matching { it.name == "preReleaseBuild" }.configureEach {
    doFirst {
        if (!signingFile.exists()) {
            throw GradleException(
                "No signing key found at $signingFile. " +
                    "Create it once with: dart run tool/create_signing_key.dart"
            )
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
