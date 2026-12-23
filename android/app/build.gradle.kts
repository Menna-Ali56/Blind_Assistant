import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins
    id("dev.flutter.flutter-gradle-plugin")
}

// The key details live in android/key.properties which git ignores
val keyFile = rootProject.file("key.properties")
val keyDetails = Properties().apply {
    if (keyFile.exists()) keyFile.inputStream().use { load(it) }
}
val hasReleaseKey = keyFile.exists()

// A store bundle carries the models in an install time asset pack
// An APK has no asset packs so it keeps the models inside
val isStoreBundle = gradle.startParameter.taskNames.any { it.contains("bundle", ignoreCase = true) }

android {
    namespace = "com.example.blind_app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Specify your own unique Application ID before release
        applicationId = "com.example.blind_app"
        // Update the values below to match your application needs
        // See flutter review gradle config documentation for details
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hasReleaseKey) {
            create("release") {
                storeFile = rootProject.file(keyDetails.getProperty("storeFile"))
                storePassword = keyDetails.getProperty("storePassword")
                keyAlias = keyDetails.getProperty("keyAlias")
                keyPassword = keyDetails.getProperty("keyPassword")
            }
        }
    }

    if (isStoreBundle) {
        assetPacks += ":model_pack"
        sourceSets.getByName("main").assets.setSrcDirs(emptyList<String>())
    }

    buildTypes {
        debug {
            manifestPlaceholders["cleartext"] = "true"
        }
        getByName("profile") {
            manifestPlaceholders["cleartext"] = "true"
        }
        release {
            manifestPlaceholders["cleartext"] = "false"
            // Without a key the release file stays unsigned and cannot be installed
            if (hasReleaseKey) signingConfig = signingConfigs.getByName("release")
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    implementation("com.google.ai.edge.litert:litert:1.4.1")
    testImplementation("junit:junit:4.13.2")
}

flutter {
    source = "../.."
}

if (isStoreBundle) {
    tasks.configureEach {
        if (name.contains("AssetPack") || name.contains("Bundle")) {
            dependsOn(":model_pack:stageModels")
        }
    }
}
