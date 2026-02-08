@tool
extends EditorPlugin

const NO_CSPROJ_ERROR_TEXT := \
"""To use this plugin, there are some requirements.
1 - You must use the .NET version of the engine.
2 - You must create the solution first.
	Project > Tools > C# > Create C# Solution.
3 - You must have a .csproj file in the project's root. If you did the things above, you should have one.
4 - After everything above is done, disable the plugin and enable it again.
"""


func _enable_plugin() -> void:
	if not _has_csproj():
		OS.alert.call_deferred(NO_CSPROJ_ERROR_TEXT, "Error while activating GadoNet!")
		return
	add_autoload_singleton("GadoNetBridge", ResourceUID.ensure_path("uid://o1q8hmxre7p8"))
	add_autoload_singleton("GadoNet", ResourceUID.ensure_path("uid://dqyvr7i6jdcec"))
	

func _disable_plugin() -> void:
	remove_autoload_singleton("GadoNetBridge")
	remove_autoload_singleton("GadoNet")


func _has_csproj() -> bool:
	for file: String in DirAccess.open(ProjectSettings.globalize_path("res://")).get_files():
		if file.ends_with(".csproj"): return true
	return false
