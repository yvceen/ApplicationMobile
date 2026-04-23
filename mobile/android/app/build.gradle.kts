plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

if (file("google-services.json").exists()) {
    apply(plugin = "com.google.gms.google-services")
}

fun signingValue(envKey: String): String? {
    return System.getenv(envKey)
        ?.trim()
        ?.takeIf { it.isNotEmpty() }
}

val releaseStoreFileValue = signingValue("MYEDU_UPLOAD_STORE_FILE")
val releaseStorePassword = signingValue("MYEDU_UPLOAD_STORE_PASSWORD")
val releaseKeyAlias = signingValue("MYEDU_UPLOAD_KEY_ALIAS")
val releaseKeyPassword = signingValue("MYEDU_UPLOAD_KEY_PASSWORD")
val hasReleaseSigning =
    releaseStoreFileValue != null &&
    releaseStorePassword != null &&
    releaseKeyAlias != null &&
    releaseKeyPassword != null
val releaseTasksRequested = gradle.startParameter.taskNames.any { taskName ->
    taskName.contains("Release", ignoreCase = true)
}

android {
    namespace = "com.myedu.schoolapp"
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        applicationId = "com.myedu.schoolapp"
        minSdk = flutter.minSdkVersion
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hasReleaseSigning) {
            create("release") {
                storeFile = rootProject.file(releaseStoreFileValue!!)
                storePassword = releaseStorePassword
                keyAlias = releaseKeyAlias
                keyPassword = releaseKeyPassword
            }
        }
    }

    buildTypes {
        release {
            if (hasReleaseSigning) {
                signingConfig = signingConfigs.getByName("release")
            } else if (releaseTasksRequested) {
                throw GradleException(
                    "Missing Android release signing configuration. " +
                        "Provide the MYEDU_UPLOAD_* environment variables in the local shell or CI environment."
                )
            }
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
}
