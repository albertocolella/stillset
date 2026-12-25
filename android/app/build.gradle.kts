plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "app.stillset.stillset"
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    // Release builds skip lint: its parser crashes on a plugin's Java
    // sources (in_app_purchase_android in the Pro build). `flutter analyze`
    // and the tests are the checks that matter here.
    lint {
        checkReleaseBuilds = false
    }

    compileOptions {
        // Needed by flutter_local_notifications for scheduled notifications.
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "app.stillset"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        // Health Connect needs Android 8.
        minSdk = 26
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // Test builds from CI are signed with a fixed key kept in the repository
    // secrets, so a newer APK installs over an older one. Without it (local
    // builds, forks) the debug key is used.
    val testKeystore = System.getenv("STILLSET_KEYSTORE_PATH")
    // Bundles for Google Play (play.yml) are signed with the upload key;
    // Google then signs the app itself with its own key.
    val uploadKeystore = System.getenv("STILLSET_UPLOAD_KEYSTORE_PATH")
    signingConfigs {
        if (testKeystore != null) {
            create("test") {
                storeFile = file(testKeystore)
                storePassword = System.getenv("STILLSET_KEYSTORE_PASSWORD")
                keyAlias = "stillset-test"
                keyPassword = System.getenv("STILLSET_KEYSTORE_PASSWORD")
            }
        }
        if (uploadKeystore != null) {
            create("upload") {
                storeFile = file(uploadKeystore)
                storePassword = System.getenv("STILLSET_UPLOAD_KEYSTORE_PASSWORD")
                keyAlias = "stillset-upload"
                keyPassword = System.getenv("STILLSET_UPLOAD_KEYSTORE_PASSWORD")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName(
                when {
                    uploadKeystore != null -> "upload"
                    testKeystore != null -> "test"
                    else -> "debug"
                }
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

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
