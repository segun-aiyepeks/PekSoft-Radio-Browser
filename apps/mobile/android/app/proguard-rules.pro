# Keep RoomDatabase subclasses and their generated *_Impl no-arg constructors (used by WorkManager / AdMob)
-keep class * extends androidx.room.RoomDatabase {
    public <init>();
    *;
}
-dontwarn androidx.room.paging.**

# Keep AndroidX Startup initializers and WorkManager workers instantiated via reflection
-keep class * implements androidx.startup.Initializer {
    public <init>();
}
-keep class * extends androidx.work.ListenableWorker {
    public <init>(android.content.Context, androidx.work.WorkerParameters);
}

# Keep MainActivity and audio_service components
-keep class com.peksoft.peksoft_radio.MainActivity { *; }
-keep class com.ryanheise.audioservice.** { *; }

# Keep Kotlin / JNI reflection types used by path_provider_android (package:jni / jni_flutter)
-keep class kotlin.Unit { *; }
-keep class kotlin.Result { *; }
-keep class kotlin.Result$Failure { *; }
-keep class kotlin.coroutines.Continuation { *; }
-keep class kotlin.coroutines.intrinsics.CoroutineSingletons { *; }
-keep class kotlin.coroutines.intrinsics.IntrinsicsKt { *; }

# Keep Google Mobile Ads / UMP / Firebase plugins
-keep class io.flutter.plugins.googlemobileads.** { *; }
-keep class io.flutter.plugins.firebase.** { *; }

# Keep AndroidX Credential Manager & Google Identity (loaded via reflection by google_sign_in 7.x)
-keep class androidx.credentials.** { *; }
-keep class androidx.credentials.playservices.** { *; }
-keep class com.google.android.libraries.identity.googleid.** { *; }
-keep class io.flutter.plugins.googlesignin.** { *; }
-keepattributes Signature
-keepattributes *Annotation*
