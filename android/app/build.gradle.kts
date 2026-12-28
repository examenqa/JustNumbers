import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Optional local secrets; never fall back to Android's debug signing identity.
val releaseProperties = Properties()
val releasePropertiesFile = rootProject.file("key.properties")
if (releasePropertiesFile.exists()) {
    releasePropertiesFile.inputStream().use { releaseProperties.load(it) }
}
fun signingValue(name: String, environmentName: String): String? =
    System.getenv(environmentName)?.takeIf { it.isNotBlank() }
        ?: releaseProperties.getProperty(name)?.takeIf { it.isNotBlank() }
val releaseStore = signingValue("storeFile", "JUSTNUMBERS_KEYSTORE_PATH")
val releaseStorePassword = signingValue("storePassword", "JUSTNUMBERS_KEYSTORE_PASSWORD")
val releaseAlias = signingValue("keyAlias", "JUSTNUMBERS_KEY_ALIAS")
val releaseKeyPassword = signingValue("keyPassword", "JUSTNUMBERS_KEY_PASSWORD")
val signingReady = listOf(releaseStore, releaseStorePassword, releaseAlias, releaseKeyPassword)
    .all { it != null }

gradle.taskGraph.whenReady {
    if (allTasks.any { it.project == project && it.name.contains("release", ignoreCase = true) }) {
        check(signingReady) {
            "Release signing is not configured. Supply android/key.properties or the " +
                "JUSTNUMBERS_KEYSTORE_PATH, JUSTNUMBERS_KEYSTORE_PASSWORD, " +
                "JUSTNUMBERS_KEY_ALIAS and JUSTNUMBERS_KEY_PASSWORD environment variables. " +
                "Use --debug for local testing. No debug-signed release will be produced."
        }
        check(rootProject.file(releaseStore!!).isFile) { "Release keystore was not found." }
        check(!releaseAlias.equals("androiddebugkey", ignoreCase = true) &&
            !rootProject.file(releaseStore).name.equals("debug.keystore", ignoreCase = true)) {
            "The Android debug signing identity cannot be used for a release."
        }
    }
}

android {
    namespace = "app.justnumbers.justnumbers"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // Required by scheduled notifications.
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "app.justnumbers.justnumbers"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            if (signingReady) {
                storeFile = rootProject.file(releaseStore!!)
                storePassword = releaseStorePassword
                keyAlias = releaseAlias
                keyPassword = releaseKeyPassword
            }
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

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}

flutter {
    source = "../.."
}
