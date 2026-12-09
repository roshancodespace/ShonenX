-dontwarn com.google.android.play.core.**
-dontwarn com.google.firebase.**
-dontwarn com.google.android.gms.**

-keepattributes Signature, *Annotation*, EnclosingMethod, InnerClasses, RuntimeVisibleAnnotations, AnnotationDefault

# MainActivity and Flutter embedding entrypoints (kept via AndroidManifest / Flutter consumer rules)
-keep class com.roshancodespace.shonenx.MainActivity { *; }

# Fix WorkManager / RoomDatabase reflection crash under R8
-keep class androidx.startup.** { *; }
-keep class androidx.work.** { *; }
-keep class androidx.room.** { *; }
-keep class * extends androidx.room.RoomDatabase { *; }

# JNI / Native bridges without consumer ProGuard rules
-keepclasseswithmembernames,includedescriptorclasses class * {
    native <methods>;
}
-keep,includedescriptorclasses class org.rustls.platformverifier.** { *; }
-keep class com.flutter_rust_bridge.** { *; }
-keep class soko.ekibun.flutter_qjs.** { *; }

# Gson (used by flutter_local_notifications for scheduled notification serialization)
-keep class com.google.gson.reflect.TypeToken
-keep class * extends com.google.gson.reflect.TypeToken
-keepclassmembers class * {
    @com.google.gson.annotations.SerializedName <fields>;
}
-keep class com.dexterous.flutterlocalnotifications.models.** { *; }
