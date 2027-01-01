plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val uploadStore = providers.environmentVariable("KB_MUI_UPLOAD_STORE").orNull
    ?.takeIf { it.isNotBlank() }?.let { file(it) }
val uploadAlias = providers.environmentVariable("KB_MUI_UPLOAD_ALIAS").orNull
val storeSecret = providers.environmentVariable("KB_MUI_STORE_PASSWORD").orNull
val keySecret = providers.environmentVariable("KB_MUI_KEY_PASSWORD").orNull
val uploadConfigured = uploadStore?.isFile == true && !uploadAlias.isNullOrBlank() &&
    !storeSecret.isNullOrEmpty() && !keySecret.isNullOrEmpty()

// Release artifacts must never fall back to debug signing or an unsigned build.
val verifyUploadSigning = tasks.register("verifyUploadSigning") {
    val configured = uploadConfigured
    doLast {
        if (!configured) {
            throw GradleException(
                "Release signing requires the upload keystore and tool/build_release.py."
            )
        }
    }
}
tasks.matching { it.name == "preReleaseBuild" }.configureEach {
    dependsOn(verifyUploadSigning)
}

android {
    namespace = "io.github.manne65_hd.kanboardmodernui"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "io.github.manne65_hd.kanboardmodernui"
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
    }

    signingConfigs {
        create("release") {
            storeType = "JKS"
            storeFile = uploadStore
            storePassword = storeSecret
            keyAlias = uploadAlias
            keyPassword = keySecret
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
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
