# Keep Flutter entry points and prevent stripping essential classes
-keep class io.flutter.** { *; }
-keep class com.google.firebase.** { *; }
-dontwarn io.flutter.**
-dontwarn com.google.firebase.**

# Keep generated plugin registrant
-keep class io.flutter.plugins.GeneratedPluginRegistrant { *; }

# Keep classes with reflection usage if any (adjust as needed)
# -keepclassmembers class ** {
#     @androidx.annotation.Keep *;
# }

# Optimize but be safe
-optimizations !class/unboxing/**
-dontoptimize
-dontpreverify
