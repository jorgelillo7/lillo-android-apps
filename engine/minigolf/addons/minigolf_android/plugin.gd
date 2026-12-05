@tool
extends EditorPlugin
## Registers the export plugin that puts the game's link in the Android manifest.

var _export: EditorExportPlugin


func _enter_tree() -> void:
	_export = preload("res://addons/minigolf_android/android_export.gd").new()
	add_export_plugin(_export)


func _exit_tree() -> void:
	remove_export_plugin(_export)
	_export = null
