# =====================================================================
# Anvil HR — ProGuard / R8 rules
# Most third-party libs ship their own consumer rules, but plugins that
# rely on reflection need explicit keep rules.
# =====================================================================

# Flutter — always keep
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class com.anvil.hr.** { *; }

# Play Core is loaded by reflection. R8 strips it in the release APK
# (the build GitHub Actions produces) and the process dies on launch.
-keep class com.google.android.play.core.** { *; }
-dontwarn com.google.android.play.core.**

# Firebase Messaging
-keep class com.google.firebase.** { *; }
-dontwarn com.google.firebase.**

# Jitsi Meet
-keep class org.jitsi.** { *; }
-dontwarn org.jitsi.**

# google_maps_flutter
-keep class com.google.android.gms.maps.** { *; }
-dontwarn com.google.android.gms.maps.**

# Geolocator / background service
-keep class com.baseflow.** { *; }
-keep class id.flutter.flutter_background_service.** { *; }

# flutter_local_notifications
-keep class com.dexterous.flutterlocalnotifications.** { *; }

# kotlin / coroutines
-keepclassmembers class kotlinx.coroutines.** { *; }
-dontwarn kotlinx.coroutines.**

# Strip Kotlin debug info but keep line numbers for crash reports
-keepattributes SourceFile,LineNumberTable
-renamesourcefileattribute SourceFile

# JSON model classes (json_serializable / dart_mappable)
-keepclassmembers class * {
    @com.google.gson.annotations.SerializedName <fields>;
}

# Suppress noisy warnings
-dontwarn javax.annotation.**
-dontwarn org.bouncycastle.**
-dontwarn org.conscrypt.**
-dontwarn org.openjsse.**
