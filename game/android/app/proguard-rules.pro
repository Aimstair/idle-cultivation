# Flutter plugins called from Dart through JNI/Pigeon must keep their names.
-keep class io.flutter.plugins.** { *; }
-keep class xyz.luan.audioplayers.** { *; }
-keepclassmembers class * { @androidx.annotation.Keep *; }
-dontwarn kotlinx.coroutines.**
# flutter_local_notifications stores scheduled notifications with Gson: keep its models and Gson's type info.
-keep class com.dexterous.** { *; }
-keepattributes Signature
-keepattributes *Annotation*
-keep class com.google.gson.reflect.TypeToken { *; }
-keep class * extends com.google.gson.reflect.TypeToken
