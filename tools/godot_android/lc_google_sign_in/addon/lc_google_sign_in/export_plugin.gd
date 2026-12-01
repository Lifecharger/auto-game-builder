@tool
extends EditorPlugin

## Ships the LcGoogleSignIn Android plugin (v2 AAR) with every Android export and adds the Credential Manager +
## Google ID dependencies to the gradle build.
##
## Source of the AAR: Auto Game Builder tools/godot_android/lc_google_sign_in
## (rebuild + copy into the games with its build_and_install.py). Runtime singleton: LcGoogleSignIn
## (Engine.has_singleton("LcGoogleSignIn") is false on every other platform).

var _export_plugin: LcGoogleSignInExportPlugin


func _enter_tree() -> void:
	_export_plugin = LcGoogleSignInExportPlugin.new()
	add_export_plugin(_export_plugin)


func _exit_tree() -> void:
	if _export_plugin != null:
		remove_export_plugin(_export_plugin)
		_export_plugin = null


class LcGoogleSignInExportPlugin extends EditorExportPlugin:
	const PLUGIN_NAME := "LcGoogleSignIn"
	const ADDON_DIR := "lc_google_sign_in"
	const DEPENDENCIES := [
		"androidx.credentials:credentials:1.5.0",
		"androidx.credentials:credentials-play-services-auth:1.5.0",
		"com.google.android.libraries.identity.googleid:googleid:1.1.1",
	]

	func _get_name() -> String:
		return PLUGIN_NAME

	func _supports_platform(platform: EditorExportPlatform) -> bool:
		return platform is EditorExportPlatformAndroid

	func _get_android_libraries(_platform: EditorExportPlatform, debug: bool) -> PackedStringArray:
		if debug:
			return PackedStringArray([ADDON_DIR + "/bin/debug/" + PLUGIN_NAME + "-debug.aar"])
		return PackedStringArray([ADDON_DIR + "/bin/release/" + PLUGIN_NAME + "-release.aar"])

	func _get_android_dependencies(_platform: EditorExportPlatform, _debug: bool) -> PackedStringArray:
		return PackedStringArray(DEPENDENCIES)
