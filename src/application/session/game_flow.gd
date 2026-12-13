extends Node

var _return_scene_path := ""
var _return_position := Vector2.ZERO
var _has_pending_spawn := false


func enter_battle(
	battle_scene_path: String,
	return_scene_path: String,
	return_position: Vector2
) -> Error:
	if battle_scene_path.is_empty() or return_scene_path.is_empty():
		return ERR_INVALID_PARAMETER
	_return_scene_path = return_scene_path
	_return_position = return_position
	_has_pending_spawn = false
	return get_tree().change_scene_to_file(battle_scene_path)


func return_from_battle() -> Error:
	if _return_scene_path.is_empty():
		return ERR_DOES_NOT_EXIST
	_has_pending_spawn = true
	return get_tree().change_scene_to_file(_return_scene_path)


func travel_to_scene(scene_path: String, spawn_position: Vector2) -> Error:
	if scene_path.is_empty():
		return ERR_INVALID_PARAMETER
	_return_position = spawn_position
	_has_pending_spawn = true
	return get_tree().change_scene_to_file(scene_path)


func consume_spawn(default_position: Vector2) -> Vector2:
	if not _has_pending_spawn:
		return default_position
	_has_pending_spawn = false
	return _return_position


func return_scene_path() -> String:
	return _return_scene_path


func return_position() -> Vector2:
	return _return_position


func apply_session_transition(transition: Dictionary) -> Error:
	var mode := StringName(str(transition.get("mode", "")))
	var destination := str(transition.get("destination_scene", ""))
	if not _safe_presentation_scene(destination):
		return ERR_INVALID_PARAMETER
	if mode == &"battle_return":
		return travel_to_scene(
			destination,
			_vector_from_array(transition.get("spawn_position"))
		)
	if mode == &"battle":
		var return_scene := str(transition.get("return_scene_path", ""))
		if not _safe_presentation_scene(return_scene):
			return ERR_INVALID_PARAMETER
		return enter_battle(
			destination,
			return_scene,
			_vector_from_array(transition.get("return_position"))
		)
	if mode == &"travel":
		return travel_to_scene(
			destination,
			_vector_from_array(transition.get("spawn_position"))
		)
	if mode == &"scene":
		return get_tree().change_scene_to_file(destination)
	return ERR_INVALID_PARAMETER


func _safe_presentation_scene(scene_path: String) -> bool:
	return (
		scene_path.begins_with("res://src/presentation/")
		and scene_path.ends_with(".tscn")
		and ResourceLoader.exists(scene_path)
	)


func _vector_from_array(value: Variant) -> Vector2:
	if value is Array and value.size() == 2:
		return Vector2(float(value[0]), float(value[1]))
	return Vector2.ZERO
