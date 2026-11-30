# =====================================================================
# Anvil HR — ProGuard / R8 rules
# Most third-party libs ship their own consumer rules, but plugins that
# rely on reflection need explicit keep rules.
# =====================================================================

# Flutter — always keep
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Jitsi Meet
-keep class org.jitsi.** { *; }
-dontwarn org.jitsi.**

# Geolocator
-keep class com.baseflow.** { *; }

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
