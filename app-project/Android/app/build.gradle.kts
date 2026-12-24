import java.util.Properties

plugins {
    alias(libs.plugins.kotlin.compose)
    alias(libs.plugins.android.application)
    id("skip-build-plugin")
    id("com.google.gms.google-services") version "4.4.2" apply false
    id("com.google.firebase.crashlytics") version "3.0.8" apply false
}

// Sin este archivo la app compila igual y usa datos de prueba.
if (file("google-services.json").exists()) {
    apply(plugin = "com.google.gms.google-services")
    // Crashlytics necesita su plugin: sin él, la app se cierra apenas abre.
    apply(plugin = "com.google.firebase.crashlytics")
}

skip {
}

// Solo la versión para testers (gradle -Pbeta) lleva el aviso de versión nueva. Google Play no lo permite.
val esBeta = project.hasProperty("beta")

dependencies {
    val avisos = "16.0.0-beta21"
    implementation("com.google.firebase:firebase-appdistribution-api:$avisos")
    if (esBeta) implementation("com.google.firebase:firebase-appdistribution:$avisos")
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.fromTarget(libs.versions.jvm.get().toString())
    }
}

android {
    namespace = group as String
    compileSdk = libs.versions.android.sdk.compile.get().toInt()
    libs.versions.android.sdk.compilePlatform.get().split(".").let { if (it.size > 1 && it[0].toInt() == compileSdk) compileSdkMinor = it[1].toInt() }
    compileOptions {
        sourceCompatibility = JavaVersion.toVersion(libs.versions.jvm.get())
        targetCompatibility = JavaVersion.toVersion(libs.versions.jvm.get())
    }
    packaging {
        jniLibs {
            keepDebugSymbols.add("**/*.so")
            pickFirsts.add("**/*.so")
            // this option would compress JNI .so files and reduce overall size for Skip Fuse apps, but cost more at install time
            //useLegacyPackaging = true
        }
    }

    defaultConfig {
        minSdk = libs.versions.android.sdk.min.get().toInt()
        targetSdk = libs.versions.android.sdk.compile.get().toInt()
        // skip.tools.skip-build-plugin will automatically use Skip.env properties for:
        // applicationId = ANDROID_APPLICATION_ID ?? PRODUCT_BUNDLE_IDENTIFIER
        // versionCode = CURRENT_PROJECT_VERSION
        // versionName = MARKETING_VERSION
        buildConfigField("boolean", "ES_BETA", "$esBeta")
        // La beta va a celulares reales: sin las piezas para emuladores, pesa menos y se baja más rápido.
        if (esBeta) ndk { abiFilters += listOf("arm64-v8a", "armeabi-v7a") }
    }

    buildFeatures {
        buildConfig = true
    }

    // En la beta, el código va comprimido dentro del archivo: la descarga pesa mucho menos.
    if (esBeta) packaging { dex { useLegacyPackaging = true }; jniLibs { useLegacyPackaging = true } }

    lint {
        disable.add("Instantiatable")
        disable.add("MissingPermission")
    }

    dependenciesInfo {
        // Disables dependency metadata when building APKs.
        includeInApk = false
        // Disables dependency metadata when building Android App Bundles.
        includeInBundle = false
    }

    // default signing configuration tries to load from keystore.properties
    // see: https://skip.dev/docs/deployment/#export-signing
    signingConfigs {
        val keystorePropertiesFile = file("keystore.properties")
        create("release") {
            if (keystorePropertiesFile.isFile) {
                val keystoreProperties = Properties()
                keystoreProperties.load(keystorePropertiesFile.inputStream())
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
                storeFile = file(keystoreProperties.getProperty("storeFile"))
                storePassword = keystoreProperties.getProperty("storePassword")
            } else {
                // when there is no keystore.properties file, fall back to signing with debug config
                keyAlias = signingConfigs.getByName("debug").keyAlias
                keyPassword = signingConfigs.getByName("debug").keyPassword
                storeFile = signingConfigs.getByName("debug").storeFile
                storePassword = signingConfigs.getByName("debug").storePassword
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.findByName("release")
            isMinifyEnabled = true
            isShrinkResources = true
            isDebuggable = false // can be set to true for debugging release build, but needs to be false when uploading to store
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
        }
        // La beta para testers: optimizada como la de Play (mucho más fluida que la de desarrollo),
        // pero firmada con la misma llave que las betas anteriores, así se actualiza encima sin desinstalar.
        create("beta") {
            initWith(getByName("release"))
            signingConfig = signingConfigs.getByName("debug")
            matchingFallbacks += listOf("release")
        }
    }
}
