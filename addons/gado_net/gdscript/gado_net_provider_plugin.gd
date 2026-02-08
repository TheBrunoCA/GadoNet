@tool
@abstract
class_name GadoNetProviderPlugin
extends EditorPlugin


@abstract func enable_plugin() -> void


@abstract func disable_plugin() -> void


@abstract func _get_nuget_packages() -> Array[Dictionary]


func _install_packages() -> bool:
	for package: Dictionary[String, String] in _get_nuget_packages():
		if not package.has("name"):
			push_error("The nuget package dict must have a 'name' key")
			return false

		var args := ["add", "package"]
		args.append(package["name"])
		if package.has("version"): args.append("--%s" % package["version"])
		var output := []
		var error_code := OS.execute("dotnet", args, output, true, false)
		if error_code != OK:
			push_error(output)
			return false
	return true


func _build_solution() -> bool:
	var args := ["build"]
	var output := []
	var error_code := OS.execute("dotnet", args, output, true, false)
	if error_code != OK:
		push_error(output)
		return false
	return true


func _enable_plugin() -> void:
	var is_gadonet_enabled := _get_gadonet_enabled()
	if not is_gadonet_enabled:
		OS.alert("""
This plugin requires GadoNet.
Ensure it's installed and enabled, then, disable and reenable this plugin.""")
		return

	if not _install_packages(): return
	if not _build_solution(): return
	enable_plugin()


func _disable_plugin() -> void:
	disable_plugin()


func _get_gadonet_enabled() -> bool:
	var enabled_plugins: Array = ProjectSettings.get_setting("editor_plugins/enabled")
	for plugin: String in enabled_plugins:
		var config := ConfigFile.new()
		config.load(plugin)
		if config.get_value("plugin", "name") == "GadoNet": return true
	return false
