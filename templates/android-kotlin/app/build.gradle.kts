plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
}

// Credenciais de assinatura vêm só do ambiente; nunca de um arquivo versionado.
val keystore: String? = System.getenv("LZ_KEYSTORE")

android {
    namespace = "dev.lzlabs.template"
    compileSdk = 36
    buildToolsVersion = "36.0.0"

    defaultConfig {
        applicationId = "dev.lzlabs.template"
        minSdk = 24
        targetSdk = 36
        versionCode = 1 // só pode subir depois do primeiro envio à Play Store
        versionName = "0.1.0"
    }

    signingConfigs {
        if (keystore != null) create("release") {
            storeFile = file(keystore)
            storePassword = System.getenv("LZ_KEYSTORE_PASSWORD")
            keyAlias = System.getenv("LZ_KEY_ALIAS")
            keyPassword = System.getenv("LZ_KEY_PASSWORD")
        }
    }

    buildTypes {
        release {
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"))
            signingConfig = signingConfigs.findByName("release")
        }
    }
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    lint { warningsAsErrors = false; abortOnError = true }
}

kotlin { compilerOptions { jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17) } }

dependencies {
    testImplementation("junit:junit:4.13.2")
}
