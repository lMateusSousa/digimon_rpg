class_name LocalCoopProfileRepository
extends RefCounted

const SCHEMA_VERSION := 1

var base_directory: String


func _init(configured_base_directory: String = "user://coop_profiles") -> void:
	base_directory = configured_base_directory.trim_suffix("/")


func save_guest_profile(bundle: CoopPersistenceBundle) -> Error:
	if (
		bundle == null
		or bundle.owner_player_id.is_empty()
		or bundle.is_host_bundle()
		or not _safe_id(String(bundle.owner_player_id))
	):
		return ERR_INVALID_PARAMETER
	var directory_error := _ensure_directory()
	if directory_error != OK:
		return directory_error
	var final_path := _profile_path(bundle.owner_player_id)
	var temporary_path := final_path + ".tmp"
	var file := FileAccess.open(temporary_path, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	var data := bundle.to_dict()
	data["schema_version"] = SCHEMA_VERSION
	file.store_string(JSON.stringify(data, "  ", false))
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


func load_guest_profile(owner_player_id: StringName) -> CoopProfileLoadResult:
	if owner_player_id.is_empty() or not _safe_id(String(owner_player_id)):
		return CoopProfileLoadResult.failure(ERR_INVALID_PARAMETER)
	var path := _profile_path(owner_player_id)
	if not FileAccess.file_exists(path):
		return CoopProfileLoadResult.failure(ERR_FILE_NOT_FOUND)
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return CoopProfileLoadResult.failure(FileAccess.get_open_error())
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if parsed is not Dictionary or int(parsed.get("schema_version", 0)) != SCHEMA_VERSION:
		return CoopProfileLoadResult.failure(ERR_INVALID_DATA)
	if StringName(str(parsed.get("owner_player_id", ""))) != owner_player_id:
		return CoopProfileLoadResult.failure(ERR_INVALID_DATA)
	var bundle := CoopPersistenceBundle.new()
	bundle.owner_player_id = owner_player_id
	bundle.partner_state = _dictionary(parsed.get("partner_state"))
	bundle.inventory_state = _dictionary(parsed.get("inventory_state"))
	return CoopProfileLoadResult.success(bundle)


func delete_guest_profile(owner_player_id: StringName) -> Error:
	if owner_player_id.is_empty() or not _safe_id(String(owner_player_id)):
		return ERR_INVALID_PARAMETER
	var path := _profile_path(owner_player_id)
	if not FileAccess.file_exists(path):
		return ERR_FILE_NOT_FOUND
	return DirAccess.remove_absolute(path)


func _ensure_directory() -> Error:
	if DirAccess.dir_exists_absolute(base_directory):
		return OK
	return DirAccess.make_dir_recursive_absolute(base_directory)


func _profile_path(owner_player_id: StringName) -> String:
	return "%s/%s.json" % [base_directory, String(owner_player_id)]


func _safe_id(value: String) -> bool:
	if value.is_empty():
		return false
	for character in value:
		if not (
			character >= "a" and character <= "z"
			or character >= "0" and character <= "9"
			or character == "_"
		):
			return false
	return true


func _dictionary(value: Variant) -> Dictionary:
	return value.duplicate(true) if value is Dictionary else {}
