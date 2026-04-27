# Google Play Services
-keep class com.google.android.gms.** { *; }
-dontwarn com.google.android.gms.**

# Smart Auth Plugin
-keep class fman.ge.smart_auth.** { *; }
-dontwarn fman.ge.smart_auth.**

# Credentials API
-keep class com.google.android.gms.auth.api.credentials.** { *; }
-dontwarn com.google.android.gms.auth.api.credentials.**