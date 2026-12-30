import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    // لا إضافة com.google.gms.google-services عمداً: Firebase يُهيَّأ من Dart بخيارات
    // --dart-define (lib/core/push/firebase_env.dart) — لا google-services.json في المستودع.
}

// ─────────────────────────────────────────────────────────────────────────────
// هوية التطبيق — قابلةٌ للضبط من خارج المستودع (docs/OWNER_SETUP.md):
//   خاصية Gradle:  flutter build apk -P lynomia.applicationId=com.example.hub
//                  (أو في ~/.gradle/gradle.properties أو android/local.properties)
//   أو متغير بيئة:  LYNOMIA_ANDROID_APP_ID / LYNOMIA_APP_LINK_HOST (CI)
// نظيرها في Dart: lib/core/config/app_identifiers.dart — ونظيرها الخادمي:
// setting('mobile.dl_android_package') و setting('mobile.dl_android_fingerprints').
// ─────────────────────────────────────────────────────────────────────────────
val localProps = Properties().apply {
    val f = rootProject.file("local.properties")
    if (f.exists()) f.inputStream().use { load(it) }
}

fun identity(prop: String, env: String, default: String): String =
    (project.findProperty(prop) as String?)?.trim()?.takeIf { it.isNotEmpty() }
        ?: localProps.getProperty(prop)?.trim()?.takeIf { it.isNotEmpty() }
        ?: System.getenv(env)?.trim()?.takeIf { it.isNotEmpty() }
        ?: default

// REPLACE_BEFORE_STORE_RELEASE — معرّف الحزمة التطويري (يُمرَّر النهائي كخاصية).
val lynomiaApplicationId = identity(
    "lynomia.applicationId", "LYNOMIA_ANDROID_APP_ID", "dev.lynomia.lynomia_hub_app",
)

// REPLACE_BEFORE_STORE_RELEASE — نطاق الروابط العالمية (App Links). `.invalid` نطاقٌ
// محجوزٌ لا يُحلّ أبداً: البناء الافتراضي لا يدّعي ربطاً بنطاقٍ حقيقي.
val lynomiaAppLinkHost = identity(
    "lynomia.appLinkHost", "LYNOMIA_APP_LINK_HOST", "app-links.lynomia.invalid",
)

// ─────────────────────────────────────────────────────────────────────────────
// توقيع الإصدار: الأسرار من خارج المستودع حصراً (docs/OWNER_SETUP.md §٥)، بالترتيب:
//   ١) ملف خصائص يشير إليه LYNOMIA_KEY_PROPERTIES (أو -P lynomia.keyProperties)
//   ٢) android/key.properties — متجاهَل في git
//   ٣) متغيرات البيئة ANDROID_KEYSTORE_PATH / _PASSWORD وANDROID_KEY_ALIAS / _PASSWORD
// غياب أيٍّ منها يُفشل بناء الإصدار: لا إصدار يُوقَّع بمفتاح debug أبداً.
// ─────────────────────────────────────────────────────────────────────────────
val keyPropsFile = identity("lynomia.keyProperties", "LYNOMIA_KEY_PROPERTIES", "")
    .let { if (it.isEmpty()) rootProject.file("key.properties") else rootProject.file(it) }
val keyProps = Properties().apply {
    if (keyPropsFile.exists()) keyPropsFile.inputStream().use { load(it) }
}

fun signing(prop: String, env: String): String? =
    (keyProps.getProperty(prop) ?: System.getenv(env))?.trim()?.takeIf {
        it.isNotEmpty() && !it.contains("REPLACE_BEFORE_STORE_RELEASE")
    }

val signingValues = mapOf(
    "storeFile" to signing("storeFile", "ANDROID_KEYSTORE_PATH"),
    "storePassword" to signing("storePassword", "ANDROID_KEYSTORE_PASSWORD"),
    "keyAlias" to signing("keyAlias", "ANDROID_KEY_ALIAS"),
    "keyPassword" to signing("keyPassword", "ANDROID_KEY_PASSWORD"),
)
val signingProblems = signingValues.filterValues { it == null }.keys.toMutableList().apply {
    val store = signingValues["storeFile"]
    if (store != null && !rootProject.file(store).exists()) add("storeFile (الملف غير موجود)")
}
val hasReleaseKey = signingProblems.isEmpty()
val packagesRelease = gradle.startParameter.taskNames.any {
    Regex("^(assemble|bundle|install|package|sign).*release", RegexOption.IGNORE_CASE)
        .containsMatchIn(it.substringAfterLast(':'))
}

if (packagesRelease && !hasReleaseKey) {
    throw GradleException(
        "لا مفتاح توقيع للإصدار، ولن يُوقَّع بمفتاح debug. " +
            "Release signing is not configured — missing: ${signingProblems.joinToString()}. " +
            "See docs/OWNER_SETUP.md §5",
    )
}

android {
    // مساحة أسماء الشيفرة (حزمة Kotlin لـMainActivity و R) — ثابتة عمداً ومستقلة عن
    // applicationId: تغيير هوية المتجر لا يتطلب نقل الشيفرة (راجع OWNER_SETUP §٢).
    namespace = "dev.lynomia.lynomia_hub_app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = lynomiaApplicationId
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        // يُحقن في intent-filter الروابط العالمية (AndroidManifest.xml).
        manifestPlaceholders["appLinkHost"] = lynomiaAppLinkHost
    }

    signingConfigs {
        if (hasReleaseKey) {
            create("release") {
                keyAlias = signingValues["keyAlias"]
                keyPassword = signingValues["keyPassword"]
                storeFile = rootProject.file(signingValues["storeFile"]!!)
                storePassword = signingValues["storePassword"]
            }
        }
    }

    buildTypes {
        release {
            // بلا مفتاح ⇒ null: الناتج غير موقَّع لو أفلت من الفشل أعلاه، لا موقَّع بـdebug.
            signingConfig = if (hasReleaseKey) signingConfigs.getByName("release") else null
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
    // سمة LaunchTheme من AppCompat — شرط local_auth على Android 8 وما دونه
    // (FlutterFragmentActivity + Theme.AppCompat).
    implementation("androidx.appcompat:appcompat:1.6.1")
}
