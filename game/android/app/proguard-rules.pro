# Flutter plugins called from Dart through JNI/Pigeon must keep their names.
-keep class io.flutter.plugins.** { *; }
-keep class xyz.luan.audioplayers.** { *; }
-keepclassmembers class * { @androidx.annotation.Keep *; }
-dontwarn kotlinx.coroutines.**
