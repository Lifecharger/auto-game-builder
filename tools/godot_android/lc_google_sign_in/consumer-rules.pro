# Godot instantiates the plugin from the manifest meta-data and calls @UsedByGodot methods by reflection.
-keep class com.lifecharger.googlesignin.** { *; }
# Credential Manager finds its Play Services provider by reflection.
-if class androidx.credentials.CredentialManager
-keep class androidx.credentials.playservices.** { *; }
