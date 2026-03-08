# Reglas ProGuard para SysWorks Talleres
# Aplicadas en release build (isMinifyEnabled = true)

# ─── Flutter y Dart ────────────────────────────────────────────────────────
-keep class io.flutter.** { *; }
-dontwarn io.flutter.**

# ─── Workmanager ──────────────────────────────────────────────────────────
-keep class androidx.work.** { *; }

# ─── SQLite / Drift ────────────────────────────────────────────────────────
-keep class org.sqlite.** { *; }
-keep class io.requery.android.database.** { *; }

# ─── Serialización JSON (si se usa Gson o Jackson internamente) ────────────
-keepattributes Signature
-keepattributes *Annotation*

# ─── OkHttp (usado por Dio internamente) ──────────────────────────────────
-dontwarn okhttp3.**
-dontwarn okio.**
-keep class okhttp3.** { *; }

# ─── Flutter Secure Storage ───────────────────────────────────────────────
-keep class com.it_nomads.fluttersecurestorage.** { *; }
