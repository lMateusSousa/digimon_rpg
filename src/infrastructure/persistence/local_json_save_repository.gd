class_name LocalJsonSaveRepository
extends SaveRepository

var base_directory: String


func _init(configured_base_directory: String = "user://saves") -> void:
	base_directory = configured_base_directory.trim_suffix("/")


func save(snapshot: SaveSnapshot) -> Error:
	if snapshot == null or not snapshot.is_valid():
		return ERR_INVALID_PARAMETER
	var directory_error := _ensure_directory()
	if directory_error != OK:
		return directory_error
	var final_path := _slot_path(snapshot.slot_id)
	var temporary_path := final_path + ".tmp"
	var file := FileAccess.open(temporary_path, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(JSON.stringify(snapshot.to_dict(), "  ", false))
	file.flush()
	file.close()

	if FileAccess.file_exists(final_path):
		var remove_error := DirAccess.remove_absolute(final_path)
		if remove_error != OK:
			DirAccess.remove_absolute(temporary_path)
			return remove_error
	var rename_error := DirAccess.rename_absolute(temporary_path, final_path)
	if rename_error != OK:
		DirAccess.remove_absolute(temporary_path)
	return rename_error


func load_slot(slot_id: StringName) -> SaveLoadResult:
	var probe := SaveSnapshot.new()
	probe.slot_id = slot_id
	if not probe.is_valid():
		return SaveLoadResult.failure(ERR_INVALID_PARAMETER)
	var path := _slot_path(slot_id)
	if not FileAccess.file_exists(path):
		return SaveLoadResult.failure(ERR_FILE_NOT_FOUND)
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return SaveLoadResult.failure(FileAccess.get_open_error())
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if parsed is not Dictionary:
		return SaveLoadResult.failure(ERR_PARSE_ERROR)
	var snapshot := SaveSnapshot.from_dict(parsed)
	if not snapshot.is_valid() or snapshot.slot_id != slot_id:
		return SaveLoadResult.failure(ERR_INVALID_DATA)
	return SaveLoadResult.success(snapshot)


func list_slots() -> Array[StringName]:
	var slots: Array[StringName] = []
	if not DirAccess.dir_exists_absolute(base_directory):
		return slots
	for file_name in DirAccess.get_files_at(base_directory):
		if file_name.ends_with(".json"):
			slots.append(StringName(file_name.trim_suffix(".json")))
	slots.sort()
	return slots


func delete_slot(slot_id: StringName) -> Error:
	var probe := SaveSnapshot.new()
	probe.slot_id = slot_id
	if not probe.is_valid():
		return ERR_INVALID_PARAMETER
	var path := _slot_path(slot_id)
	if not FileAccess.file_exists(path):
		return ERR_FILE_NOT_FOUND
	return DirAccess.remove_absolute(path)


func _ensure_directory() -> Error:
	if DirAccess.dir_exists_absolute(base_directory):
		return OK
	return DirAccess.make_dir_recursive_absolute(base_directory)


func _slot_path(slot_id: StringName) -> String:
	return "%s/%s.json" % [base_directory, String(slot_id)]

