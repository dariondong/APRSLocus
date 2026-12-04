plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

import java.util.Properties
import java.io.FileInputStream

// 读取签名配置（android/key.properties，不提交到 git）
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    namespace = "com.aprslocus.aprslocus"
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        // 普通构建保持正式包名；设置 ORG_GRADLE_PROJECT_beta=true 时
        // 生成可并存的 Beta 包（包名加 .beta，名称加 Beta）。
        val beta = (project.findProperty("beta") as String?)?.toBoolean() == true
        applicationId = if (beta)
            "com.aprslocus.aprslocus.beta"
        else
            "com.aprslocus.aprslocus"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = 24
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = if (beta)
            "${flutter.versionName}-beta"
        else
            flutter.versionName
        manifestPlaceholders["appName"] =
            if (beta) "APRSLocus Beta" else "APRSLocus"
    }

    signingConfigs {
        create("release") {
            if (keystorePropertiesFile.exists()) {
                storeFile = rootProject.file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
            }
        }
    }

    buildTypes {
        release {
            // 使用 release 签名（keystore），保证覆盖安装签名一致
            signingConfig = if (keystorePropertiesFile.exists())
                signingConfigs.getByName("release")
            else
                signingConfigs.getByName("debug")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    // 实时更新（Live Updates）的两个方法在 androidx.core 1.17.0 才加进来：
    // NotificationCompat.Builder#setRequestPromotedOngoing / setShortCriticalText。
    // 平台的 Notification.Builder 上没有（真机诊断里两项都是「没有」）。
    implementation("androidx.core:core-ktx:1.17.0")
}

flutter {
    source = "../.."
}
