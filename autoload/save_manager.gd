extends Node

const SAVE_PATH := "user://savegame.json"

signal save_written
signal save_loaded


func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


func autosave() -> void:
	if GameState.has_campaign:
		save_game()


func save_game() -> bool:
	if not GameState.has_campaign:
		return false
	var payload := {
		"version": 1,
		"saved_at": Time.get_datetime_string_from_system(true, true),
		"state": GameState.to_dict(),
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Could not write save: %s" % FileAccess.get_open_error())
		return false
	file.store_string(JSON.stringify(payload, "\t"))
	save_written.emit()
	return true


func load_game() -> bool:
	if not has_save():
		return false
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return false
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return false
	var data: Dictionary = parsed
	var state: Variant = data.get("state", {})
	if typeof(state) != TYPE_DICTIONARY:
		return false
	GameState.from_dict(state)
	save_loaded.emit()
	return GameState.has_campaign


func delete_save() -> void:
	if has_save():
		DirAccess.remove_absolute(SAVE_PATH)
