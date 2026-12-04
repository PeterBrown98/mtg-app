# ML Kit Text Recognition: il plugin Flutter referenzia anche i riconoscitori per cinese,
# devanagari, giapponese e coreano, che non includiamo (usiamo solo lo script latino).
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**

# ML Kit usa riflessione internamente: senza queste regole R8 rinomina/rimuove classi
# e il riconoscimento fallisce in release (NullPointerException nel MethodChannel).
-keep class com.google.mlkit.** { *; }
-keep class com.google.android.gms.internal.mlkit_vision_text_common.** { *; }
-keep class com.google.android.gms.internal.mlkit_vision_common.** { *; }
-keep class com.google.android.gms.internal.mlkit_common.** { *; }
-keep class com.google_mlkit_text_recognition.** { *; }
-keep class com.google_mlkit_commons.** { *; }
