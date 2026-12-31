plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Set by .github/workflows/beta-apk.yml. Local builds leave both unset.
val isBeta = System.getenv("WANDELO_BETA") == "true"
val betaKeystore: String? = System.getenv("WANDELO_BETA_KEYSTORE")?.takeIf { it.isNotBlank() }

android {
    namespace = "com.wandelo.wandelo"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.wandelo.wandelo"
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

        // Betas install next to the real app instead of replacing it.
        if (isBeta) applicationIdSuffix = ".beta"
        manifestPlaceholders["appLabel"] = if (isBeta) "Wandelo Beta" else "Wandelo"
    }

    signingConfigs {
        if (betaKeystore != null) {
            create("beta") {
                // The keystore file is the secret; its password is not.
                storeFile = file(betaKeystore)
                storePassword = "wandelo-beta"
                keyAlias = "beta"
                keyPassword = "wandelo-beta"
            }
        }
    }

    buildTypes {
        release {
            // TODO: Add the Play Store upload key before the first store release.
            // Until then everything but betas uses the local debug key.
            signingConfig = signingConfigs.getByName(if (betaKeystore != null) "beta" else "debug")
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
