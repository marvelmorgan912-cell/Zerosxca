# ═══════════════════════════════════════════════════════════
# FLUTTER DEFAULT PROGUARD RULES
# ═══════════════════════════════════════════════════════════
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.embedding.** { *; }
-keep class io.flutter.embedding.engine.** { *; }
-keep class io.flutter.provider.** { *; }
-dontwarn io.flutter.embedding.**

# ═══════════════════════════════════════════════════════════
# FIX R8: ML KIT MISSING CLASSES
# ═══════════════════════════════════════════════════════════
# Menghilangkan error "Missing class com.google.mlkit..."
# karena kita tidak memakai fitur OCR bahasa Asia (Mandarin, Jepang, dll)
-dontwarn com.google.mlkit.**
-dontwarn com.google.android.gms.internal.mlkit_vision_text_common.**

# Keep class utama ML Kit agar tidak dihapus R8
-keep class com.google.mlkit.vision.text.** { *; }
-keep class com.google_mlkit_text_recognition.** { *; }

# ═══════════════════════════════════════════════════════════
# FIX R8: PLUGIN BACKGROUND SERVICE
# ═══════════════════════════════════════════════════════════
-keep class id.flutter.flutter_background_service.** { *; }
-dontwarn id.flutter.flutter_background_service.**

# ═══════════════════════════════════════════════════════════
# GENERAL SAFETY RULES (Biar aman dari crash tak terduga)
# ═══════════════════════════════════════════════════════════
-keepattributes *Annotation*
-keepattributes Signature
-keepattributes InnerClasses
-keep class kotlin.** { *; }
-keep class kotlinx.** { *; }
-dontwarn kotlin.**
-keepclassmembers class **.R$* {
    public static <fields>;
}