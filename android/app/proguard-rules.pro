# Flutter wrapper / embedding (Flutter Gradle plugin also supplies rules).
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Google ML Kit text recognition (bundled model + reflection used by plugin).
-keep class com.google.mlkit.** { *; }
-keep class com.google.android.gms.internal.mlkit_vision_text_common.** { *; }

# ML Kit text recognition plugin references optional script recognizers
# (Chinese/Devanagari/Japanese/Korean). NoteCalc uses Latin only; the unused
# classes are not packaged and must be ignored by R8.
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**

# Play Core split-install classes referenced by Flutter deferred components.
# NoteCalc does not use deferred components; keep stubs to satisfy R8.
-dontwarn com.google.android.play.core.**

# Keep annotation attributes used by reflection/serialization.
-keepattributes *Annotation*,Signature,InnerClasses,EnclosingMethod
