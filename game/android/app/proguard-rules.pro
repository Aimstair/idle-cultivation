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
