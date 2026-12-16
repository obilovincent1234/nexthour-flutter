-keepclassmembers class * {
    @android.webkit.JavascriptInterface <methods>;
}
-keepattributes JavascriptInterface
-keepattributes *Annotation*
-dontwarn com.razorpay.**
-keep class com.razorpay.** {*;}
-optimizations !method/inlining/*
-keepclasseswithmembers class * {
  public void onPayment*(...);
}
-keep class io.flutter.plugin.editing.** { *; }

#In app Purchase
-keep class com.amazon.** {*;}
-keep class com.dooboolab.** { *; }
-keep class com.android.vending.billing.**
-dontwarn com.amazon.**
-keepattributes *Annotation*


# Google Mobile Ads (AdMob)
-keep public class com.google.android.gms.ads.** { public *; }
-dontwarn com.google.android.gms.**

# Facebook Ads SDK
-keep class com.facebook.infer.annotation.** { *; }
-dontwarn com.facebook.infer.annotation.**

# Bouncy Castle Providers
-keep class org.bouncycastle.jce.provider.** { *; }
-dontwarn org.bouncycastle.jce.provider.**

-keep class org.bouncycastle.pqc.jcajce.provider.** { *; }
-dontwarn org.bouncycastle.pqc.jcajce.provider.**

# Kotlin Coroutines internal loader
-keep class kotlinx.coroutines.internal.FastServiceLoader { *; }
-dontwarn kotlinx.coroutines.internal.FastServiceLoader

# libtorrent4j JNI (required — do not strip)
-keep class org.libtorrent4j.swig.libtorrent_jni {*;}
-keep class com.github.se_bastiaan.torrentstream.** {*;}
