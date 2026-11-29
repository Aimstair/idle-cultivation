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
# WorkManager (pulled in by Firebase / AdMob) builds its Room database by reflection (WorkDatabase_Impl).
# Without these R8 strips the constructor and every release build crashes at launch (found 2026-11-29).
-keep class * extends androidx.room.RoomDatabase { <init>(); }
-keep class androidx.work.impl.** { *; }
-keep class androidx.work.** { *; }
-dontwarn androidx.work.**
# Plugins called through JNI (shared_preferences 2.5+ via package:jni) look methods up by their JVM
# signature, which includes kotlin.coroutines.Continuation for suspend funs. R8 renamed it (to "i10"),
# so every SharedPreferences call failed in release with NoSuchMethodError (found 2026-11-29).
-keep class kotlin.coroutines.Continuation { *; }
-keep class kotlin.jvm.functions.** { *; }
-keep class com.github.dart_lang.jni.** { *; }
# package:jni also loads Kotlin runtime classes by name (CoroutineSingletons, Result, ...): keep the whole
# Kotlin stdlib and coroutines rather than chase them one by one.
-keep class kotlin.** { *; }
-keep class kotlinx.coroutines.** { *; }
