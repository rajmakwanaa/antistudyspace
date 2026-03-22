# Flutter Wrapper
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.**  { *; }
-keep class io.flutter.plugins.**  { *; }

# Firebase
-keep class com.google.firebase.** { *; }
-keep class com.google.android.gms.** { *; }
-dontwarn com.google.firebase.**
-dontwarn com.google.android.gms.**

# Play Core (Fixes missing class warnings during release build)
-dontwarn com.google.android.play.core.**
-keep class com.google.android.play.core.** { *; }

# Riverpod & State
-keep class org.riverpod.** { *; }

# Prevent native app blocker from being obfuscated out
-keep class com.example.antistudyspace.AppBlockerAccessibilityService { *; }
