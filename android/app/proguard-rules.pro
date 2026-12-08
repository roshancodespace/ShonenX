-dontwarn com.google.android.play.core.**
-dontwarn com.google.firebase.**
-dontwarn com.google.android.gms.**

-keepattributes Signature, *Annotation*, EnclosingMethod, InnerClasses, RuntimeVisibleAnnotations, AnnotationDefault

-keep class com.roshancodespace.shonenx.** { *; }
-keep class io.flutter.embedding.** { *; }
-keep class io.flutter.plugins.** { *; }

# JNI / Native bridges without consumer ProGuard rules
-keepclasseswithmembernames,includedescriptorclasses class * {
    native <methods>;
}
-keep,includedescriptorclasses class org.rustls.platformverifier.** { *; }
-keep class com.flutter_rust_bridge.** { *; }
-keep class soko.ekibun.flutter_qjs.** { *; }

# Extension runtime host (DexClassLoader delegates to base.apk's classloader)
-keep class dev.shonenx.extension_framework.** { *; }
-keep class kotlin.** { *; }
-keep class kotlinx.** { *; }

# Gson
-keep class com.google.gson.** { *; }
-keep class com.google.gson.reflect.TypeToken
-keep class * extends com.google.gson.reflect.TypeToken
-keepclassmembers class * {
    @com.google.gson.annotations.SerializedName <fields>;
}
