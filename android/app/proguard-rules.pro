# =====================================================================
# Anvil HR — ProGuard / R8 rules
# Most third-party libs ship their own consumer rules, but plugins that
# rely on reflection need explicit keep rules.
# =====================================================================

# Flutter — always keep
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Flutter references Play Core for deferred components, but we do not
# ship that dependency. Tell R8 these optional classes are expected missing.
-dontwarn com.google.android.play.core.splitcompat.SplitCompatApplication
-dontwarn com.google.android.play.core.splitinstall.SplitInstallException
-dontwarn com.google.android.play.core.splitinstall.SplitInstallManager
-dontwarn com.google.android.play.core.splitinstall.SplitInstallManagerFactory
-dontwarn com.google.android.play.core.splitinstall.SplitInstallRequest$Builder
-dontwarn com.google.android.play.core.splitinstall.SplitInstallRequest
-dontwarn com.google.android.play.core.splitinstall.SplitInstallSessionState
-dontwarn com.google.android.play.core.splitinstall.SplitInstallStateUpdatedListener
-dontwarn com.google.android.play.core.tasks.OnFailureListener
-dontwarn com.google.android.play.core.tasks.OnSuccessListener
-dontwarn com.google.android.play.core.tasks.Task

# Jitsi Meet / Giphy optional annotation
-dontwarn kotlinx.parcelize.Parcelize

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
