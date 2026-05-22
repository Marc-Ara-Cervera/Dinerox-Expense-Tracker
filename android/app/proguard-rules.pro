# Keep generic signatures of TypeToken and its subclasses for Gson deserialization
-keep,allowobfuscation,allowshrinking class com.google.gson.reflect.TypeToken
-keep,allowobfuscation,allowshrinking class * extends com.google.gson.reflect.TypeToken

# Keep Gson attributes
-keepattributes Signature
-keepattributes InnerClasses
-keepattributes *Annotation*

# Keep flutter_local_notifications plugin classes intact
-keep class com.dexterous.flutterlocalnotifications.** { *; }
